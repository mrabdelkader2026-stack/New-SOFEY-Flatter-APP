import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/services/llm/llm_service.dart';

/// Fake native binding. Top-level factory because the real one is sent to the
/// inference isolate and a closure cannot cross isolates.
class _FakeHandle implements LlamaHandle {
  @override
  int get address => 0x1000;

  @override
  int get contextSize => 512;

  @override
  void generate(
    String prompt,
    int maxTokens, {
    required void Function(String token) onToken,
    double temperature = 0.8,
    int topK = 40,
    double topP = 0.92,
    double repeatPenalty = 1.15,
  }) {
    // Report what the worker actually received, without emitting any string
    // that looks like a stop marker.
    onToken('tpl=${prompt.contains('<|im_start|>user')}');
    onToken('|sys=${prompt.contains('SYS')}');
    onToken('|msg=${prompt.contains('مرحبا')}');
  }

  @override
  void cancel() {}

  @override
  void dispose() {}
}

class _FakeBinding implements LlamaBinding {
  @override
  LlamaHandle load(String path, int ctx, int threads, int gpuLayers) {
    if (path.contains('missing')) {
      throw StateError('model file not found or unreadable');
    }
    return _FakeHandle();
  }

  @override
  void cancelAt(int handleAddress) {}
}

LlamaBinding fakeBindingFactory() => _FakeBinding();

void main() {
  test('includes system prompt, recalled memories, and user message', () {
    final prompt = buildGemmaPrompt(
      system: 'إنتي صوفي، بتتكلمي مصري طبيعي.',
      memories: const [
        'بيشرب قهوة سادة الصبح',
        'شغال مطور في القاهرة',
      ],
      userMessage: 'طويل يا صوفي، مش قادر أركز خالص',
    );

    expect(prompt, startsWith('<start_of_turn>user\n'));
    expect(prompt, contains('إنتي صوفي، بتتكلمي مصري طبيعي.'));
    expect(prompt, contains('Things you remember:'));
    expect(prompt, contains('- بيشرب قهوة سادة الصبح'));
    expect(prompt, contains('- شغال مطور في القاهرة'));
    expect(prompt, contains('طويل يا صوفي، مش قادر أركز خالص'));
    expect(prompt, endsWith('<end_of_turn>\n<start_of_turn>model\n'));
  });

  test('omits memory header when memory list is empty', () {
    final prompt = buildGemmaPrompt(
      system: 'System rules',
      memories: const [],
      userMessage: 'Remind me at 10:00 صباحاً',
    );

    expect(prompt, isNot(contains('Things you remember:')));
    expect(prompt, contains('Remind me at 10:00 صباحاً'));
  });

  test('shouldPlayAvatarVideo falls back to Orb below 1400 MB free RAM', () {
    expect(LlmService.shouldPlayAvatarVideo(availableRamMb: 1399), isFalse);
    expect(LlmService.shouldPlayAvatarVideo(availableRamMb: 1400), isTrue);
    expect(LlmService.shouldPlayAvatarVideo(availableRamMb: 2100), isTrue);
  });

  group('LlmService over a fake binding', () {
    test('loads in the isolate and streams a templated reply back', () async {
      final service = LlmService(fakeBindingFactory);
      addTearDown(service.dispose);

      await service.load('/tmp/fake.gguf', ctx: 512, threads: 2);
      expect(service.isLoaded, isTrue);
      expect(service.contextSize, 512);

      final chunks = await service
          .reply(system: 'SYS', userMessage: 'مرحبا', maxTokens: 8)
          .toList();
      expect(chunks.join(), 'tpl=true|sys=true|msg=true');
    });

    test('surfaces a load failure with the native message', () async {
      final service = LlmService(fakeBindingFactory);
      addTearDown(service.dispose);

      await expectLater(
        service.load('/tmp/missing.gguf'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('model file not found'),
          ),
        ),
      );
      expect(service.isLoaded, isFalse);
    });

    test('replies error out before a model is loaded', () async {
      final service = LlmService(fakeBindingFactory);
      addTearDown(service.dispose);

      await expectLater(
        service.reply(system: 'SYS', userMessage: 'hi').toList(),
        throwsA(isA<StateError>()),
      );
    });
  });
}
