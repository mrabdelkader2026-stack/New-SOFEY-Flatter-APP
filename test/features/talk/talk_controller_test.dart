import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/features/talk/talk_controller.dart';
import 'package:sofey/services/llm/llm_service.dart';

class _EchoHandle implements LlamaHandle {
  @override
  int get address => 0x2000;

  @override
  int get contextSize => 1024;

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
    onToken('أهلاً');
    onToken(' بيك');
  }

  @override
  void cancel() {}

  @override
  void dispose() {}
}

class _EchoBinding implements LlamaBinding {
  @override
  LlamaHandle load(String path, int ctx, int threads, int gpuLayers) =>
      _EchoHandle();

  @override
  void cancelAt(int handleAddress) {}
}

LlamaBinding echoBindingFactory() => _EchoBinding();

int _retryCalls = 0;

class _RetryHandle implements LlamaHandle {
  @override
  int get address => 0x3000;

  @override
  int get contextSize => 1024;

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
    _retryCalls += 1;
    if (_retryCalls == 1) {
      onToken('أحسنت');
    } else {
      onToken('أهلاً');
      onToken(' بيك');
    }
  }

  @override
  void cancel() {}

  @override
  void dispose() {}
}

class _RetryBinding implements LlamaBinding {
  @override
  LlamaHandle load(String path, int ctx, int threads, int gpuLayers) =>
      _RetryHandle();

  @override
  void cancelAt(int handleAddress) {}
}

LlamaBinding retryBindingFactory() => _RetryBinding();

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sofey_talk_');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  TalkController build() => TalkController(
        service: LlmService(echoBindingFactory),
        modelsDir: () async => tempDir,
        freeSpaceBytes: () async => 8 * 1024 * 1024 * 1024,
      );

  test('no model on disk puts the tab in the download state', () async {
    final controller = build();
    addTearDown(controller.dispose);

    await controller.init();
    expect(controller.status, TalkStatus.noModel);
    expect(controller.canSend, isFalse);
  });

  test('existing model file loads and answers a message', () async {
    await File('${tempDir.path}/balanced.gguf').writeAsBytes(const [1, 2, 3]);
    final controller = build();
    addTearDown(controller.dispose);

    await controller.init();
    expect(controller.status, TalkStatus.modelReady);

    await controller.loadModel();
    expect(controller.status, TalkStatus.engineReady);
    expect(controller.canSend, isTrue);

    await controller.send('إزيك');
    expect(controller.turns.length, 2);
    expect(controller.turns.first.fromUser, isTrue);
    expect(controller.turns.first.text, 'إزيك');
    expect(controller.turns.last.fromUser, isFalse);
    expect(controller.turns.last.text, 'أهلاً بيك');
    expect(controller.streaming, isEmpty);
  });

  test('offers Light and Balanced, defaults to Balanced, follows the tier file',
      () async {
    await File('${tempDir.path}/balanced.gguf').writeAsBytes(const [1, 2, 3]);
    final controller = build();
    addTearDown(controller.dispose);

    await controller.init();
    expect(controller.tierId, 'balanced');
    expect(controller.offeredTiers.map((t) => t.id), ['light', 'balanced']);
    expect(controller.status, TalkStatus.modelReady);

    await controller.selectTier('light');
    expect(controller.tierId, 'light');
    expect(controller.status, TalkStatus.noModel);
    expect((controller.tier.bytes / (1024 * 1024)).round(), 508);

    await controller.selectTier('balanced');
    expect(controller.tierId, 'balanced');
    expect(controller.status, TalkStatus.modelReady);
  });

  test('a bare acknowledgement is retried once and the real answer is kept',
      () async {
    await File('${tempDir.path}/balanced.gguf').writeAsBytes(const [1, 2, 3]);
    final controller = TalkController(
      service: LlmService(retryBindingFactory),
      modelsDir: () async => tempDir,
    );
    addTearDown(controller.dispose);

    await controller.init();
    await controller.loadModel();
    await controller.send('انتي بتفهمي اللغة العربية؟');

    expect(controller.turns.length, 2);
    // The fake lives in the inference isolate, so the proof is the reply text:
    // the bare 'أحسنت' was replaced by the second, real answer.
    expect(controller.turns.last.text, 'أهلاً بيك');
  });

  test('load failure is reported instead of thrown', () async {
    await File('${tempDir.path}/balanced.gguf').writeAsBytes(const [1, 2, 3]);
    final controller = TalkController(
      service: _FailingService(),
      modelsDir: () async => tempDir,
    );
    addTearDown(controller.dispose);

    await controller.init();
    await controller.loadModel();
    expect(controller.status, TalkStatus.error);
    expect(controller.error, contains('out of memory'));
  });
}

class _FailingService extends LlmService {
  _FailingService() : super(() => throw UnimplementedError());

  @override
  Future<void> load(String ggufPath, {int ctx = 4096, int threads = 4}) async {
    throw StateError('out of memory for this context size');
  }
}
