// Headless smoke test for the on-device engine.
//
// Runs the same Dart code the app uses (FFI binding, isolate handoff, chat
// template, stop filter) against a real GGUF file, without Flutter. Used by CI
// on Linux and by hand while developing:
//
//   dart tool/engine_smoke.dart /path/to/model.gguf
//
// Environment:
//   SOFEY_ENGINE_LIB  path to libsofeyllama.so (default /tmp/build-linux/...)
//
// ignore_for_file: avoid_relative_lib_imports
import 'dart:io';

import '../lib/services/llm/chat_template.dart';
import '../lib/services/llm/llama_ffi.dart';
import '../lib/services/llm/llm_service.dart';

/// Top-level on purpose: this is what the app hands to the inference isolate.
LlamaBinding smokeBindingFactory() => SofeyLlamaBinding(
      libraryPath: Platform.environment['SOFEY_ENGINE_LIB'],
    );

String _rawPrompt({
  required String system,
  required List<String> memories,
  required String userMessage,
}) =>
    userMessage;

const ChatTemplate rawTemplate = ChatTemplate(
  id: 'raw',
  stopStrings: ['<|endoftext|>', '<|im_end|>'],
  render: _rawPrompt,
);

Future<void> main(List<String> args) async {
  final modelPath = args.isNotEmpty
      ? args.first
      : (Platform.environment['SOFEY_TEST_MODEL'] ?? '');
  if (modelPath.isEmpty || !File(modelPath).existsSync()) {
    stderr.writeln('usage: dart tool/engine_smoke.dart <model.gguf>');
    exit(2);
  }
  final sizeMb = (File(modelPath).lengthSync() / (1024 * 1024)).round();
  stdout.writeln('model: $modelPath (${sizeMb}MB)');

  // --- 1. Direct binding: load, generate, stream tokens ---------------------
  final binding = SofeyLlamaBinding(
    libraryPath: Platform.environment['SOFEY_ENGINE_LIB'],
  );
  final sw = Stopwatch()..start();
  final handle = binding.load(modelPath, 512, 2, 0);
  stdout.writeln('loaded in ${sw.elapsedMilliseconds}ms, ctx=${handle.contextSize}');

  final out = StringBuffer();
  var firstTokenAt = 0;
  sw.reset();
  handle.generate(
    'Once upon a time, there was a little',
    32,
    onToken: (token) {
      if (firstTokenAt == 0) firstTokenAt = sw.elapsedMilliseconds;
      out.write(token);
    },
  );
  final total = sw.elapsedMilliseconds;
  handle.dispose();
  stdout.writeln('direct: "${out.toString().trim()}"');
  stdout.writeln(
    'direct: first token ${firstTokenAt}ms, $total ms total, ${out.length} chars',
  );
  if (out.toString().trim().isEmpty) {
    stderr.writeln('FAIL: direct generation produced no text');
    exit(1);
  }

  // --- 2. LlmService: isolate handoff + streaming + stop filter + dispose ---
  final service = LlmService(smokeBindingFactory);
  await service.load(modelPath, ctx: 512, threads: 2);
  stdout.writeln('service: loaded, ctx=${service.contextSize}');

  final streamed = StringBuffer();
  final chunks = <String>[];
  await for (final chunk in service.reply(
    system: 'You are a helper.',
    userMessage: 'Once upon a time, there was a little',
    maxTokens: 24,
    template: rawTemplate,
  )) {
    chunks.add(chunk);
    streamed.write(chunk);
  }
  stdout.writeln('service: ${chunks.length} chunks: "${streamed.toString().trim()}"');
  if (chunks.isEmpty) {
    stderr.writeln('FAIL: service stream produced no chunks');
    exit(1);
  }

  // --- 3. Cancel: a long reply must stop when the caller cancels -----------
  final cancelSw = Stopwatch()..start();
  final subscription = service
      .reply(
        system: 'You are a helper.',
        userMessage: 'Once upon a time, there was a little',
        maxTokens: 400,
        template: rawTemplate,
      )
      .listen((_) {
    service.stop();
  });
  await Future<void>.delayed(const Duration(seconds: 2));
  await subscription.cancel();
  stdout.writeln('cancel: returned after ${cancelSw.elapsedMilliseconds}ms');
  if (cancelSw.elapsedMilliseconds > 20000) {
    stderr.writeln('FAIL: cancel did not stop generation');
    exit(1);
  }

  // --- 4. The model that ships in the app: Qwen2.5 + ChatML + Arabic --------
  final chatModel = Platform.environment['SOFEY_CHAT_MODEL'] ?? '';
  if (chatModel.isNotEmpty) {
    final chat = LlmService(smokeBindingFactory);
    final chatSw = Stopwatch()..start();
    await chat.load(chatModel, ctx: 2048, threads: 4);
    stdout.writeln('chat: loaded in ${chatSw.elapsedMilliseconds}ms');
    final reply = StringBuffer();
    var chunks = 0;
    await for (final chunk in chat.reply(
      system: 'إنتي صوفي، بنت مصرية من القاهرة. اتكلمي مصري عامي دايماً. '
          'الفصحى ممنوعة: ممنوع "كيف يمكنني مساعدتك" أو "أنا بخير، شكراً". '
          'ردي بجملة أو جملتين. ممنوع تردي بكلمة واحدة أو مجاملة بس زي '
          '"أحسنت" أو "تمام".',
      userMessage: 'إزيك يا صوفي، قوليلي جملة واحدة تسويني الصبح',
      maxTokens: 48,
      template: chatmlTemplate,
    )) {
      reply.write(chunk);
      chunks++;
    }
    final text = reply.toString().trim();
    stdout.writeln('chat: $chunks chunks in ${chatSw.elapsedMilliseconds}ms: "$text"');
    await chat.dispose();
    if (text.isEmpty) {
      stderr.writeln('FAIL: chat model produced no text');
      exit(1);
    }
    if (text.contains('<|im_start|>') || text.contains('<|im_end|>')) {
      stderr.writeln('FAIL: stop marker leaked into the reply');
      exit(1);
    }
    if (isDegenerateReply(text)) {
      stderr.writeln('FAIL: reply was a bare acknowledgement, not an answer');
      exit(1);
    }
  }

  await service.dispose();
  stdout.writeln('OK: engine slice verified');
}
