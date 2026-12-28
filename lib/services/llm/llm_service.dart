import 'dart:async';
import 'dart:isolate';

abstract interface class LlamaBinding {
  LlamaHandle load(String path, int ctx, int threads, int gpuLayers);
}

abstract interface class LlamaHandle {
  void generate(
    String prompt,
    int maxTokens, {
    required void Function(String token) onToken,
  });
  void cancel();
}

final class _LoadCmd {
  const _LoadCmd(this.path, this.ctx, this.threads);
  final String path;
  final int ctx;
  final int threads;
}

final class _GenerateCmd {
  const _GenerateCmd(
    this.requestId,
    this.system,
    this.memories,
    this.userMessage,
    this.maxTokens,
  );
  final int requestId;
  final String system;
  final List<String> memories;
  final String userMessage;
  final int maxTokens;
}

final class _StopCmd {
  const _StopCmd();
}

final class _TokenMsg {
  const _TokenMsg(this.requestId, this.token);
  final int requestId;
  final String token;
}

final class _DoneMsg {
  const _DoneMsg(this.requestId);
  final int requestId;
}

final class _ErrorMsg {
  const _ErrorMsg(this.requestId, this.message);
  final int requestId;
  final String message;
}

class LlmService {
  LlmService(this._bindingFactory);

  final LlamaBinding Function() _bindingFactory;
  Isolate? _isolate;
  SendPort? _toWorker;
  int _nextRequestId = 1;
  final _inFlight = <int, StreamController<String>>{};

  static bool shouldPlayAvatarVideo({required int availableRamMb}) =>
      availableRamMb >= 1400;

  Future<void> load(
    String ggufPath, {
    int ctx = 2048,
    int threads = 4,
  }) async {
    await dispose();
    final rx = ReceivePort();
    final ready = Completer<SendPort>();

    rx.listen((msg) {
      if (msg is SendPort) {
        ready.complete(msg);
      } else if (msg is _TokenMsg) {
        _inFlight[msg.requestId]?.add(msg.token);
      } else if (msg is _DoneMsg) {
        _inFlight.remove(msg.requestId)?.close();
      } else if (msg is _ErrorMsg) {
        final ctrl = _inFlight.remove(msg.requestId);
        ctrl?.addError(StateError(msg.message));
        ctrl?.close();
      }
    });

    _isolate = await Isolate.spawn(
      _workerMain,
      (rx.sendPort, _bindingFactory),
      debugName: 'sofey-llm',
    );
    _toWorker = await ready.future;
    _toWorker!.send(_LoadCmd(ggufPath, ctx, threads.clamp(2, 4)));
  }

  Stream<String> stream({
    required String system,
    required String userMessage,
    List<String> memories = const [],
    int maxTokens = 220,
  }) {
    final port = _toWorker;
    if (port == null) {
      return Stream.error(StateError('Model is not loaded.'));
    }
    final id = _nextRequestId++;
    final ctrl = StreamController<String>();
    _inFlight[id] = ctrl;
    port.send(
      _GenerateCmd(
        id,
        system,
        memories.take(4).toList(growable: false),
        userMessage,
        maxTokens,
      ),
    );
    return ctrl.stream;
  }

  void stop() => _toWorker?.send(const _StopCmd());

  Future<void> dispose() async {
    stop();
    for (final ctrl in _inFlight.values) {
      await ctrl.close();
    }
    _inFlight.clear();
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _toWorker = null;
  }
}

void _workerMain((SendPort, LlamaBinding Function()) init) {
  final (out, bindingFactory) = init;
  final rx = ReceivePort();
  out.send(rx.sendPort);

  final binding = bindingFactory();
  LlamaHandle? handle;

  rx.listen((msg) {
    if (msg is _LoadCmd) {
      handle = binding.load(msg.path, msg.ctx, msg.threads, 0);
    } else if (msg is _GenerateCmd) {
      final active = handle;
      if (active == null) {
        out.send(_ErrorMsg(msg.requestId, 'Model handle missing.'));
        return;
      }
      try {
        final prompt = buildGemmaPrompt(
          system: msg.system,
          memories: msg.memories,
          userMessage: msg.userMessage,
        );
        active.generate(
          prompt,
          msg.maxTokens,
          onToken: (tok) => out.send(_TokenMsg(msg.requestId, tok)),
        );
        out.send(_DoneMsg(msg.requestId));
      } catch (e) {
        out.send(_ErrorMsg(msg.requestId, e.toString()));
      }
    } else if (msg is _StopCmd) {
      handle?.cancel();
    }
  });
}

String buildGemmaPrompt({
  required String system,
  required List<String> memories,
  required String userMessage,
}) {
  final sb = StringBuffer()
    ..writeln('<start_of_turn>user')
    ..writeln(system);
  if (memories.isNotEmpty) {
    sb.writeln('Things you remember:');
    for (final fact in memories) {
      sb.writeln('- $fact');
    }
  }
  sb
    ..writeln()
    ..writeln(userMessage)
    ..writeln('<end_of_turn>')
    ..writeln('<start_of_turn>model');
  return sb.toString();
}
