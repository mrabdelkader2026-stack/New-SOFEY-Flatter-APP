import 'dart:async';
import 'dart:isolate';

import 'chat_template.dart';

export 'chat_template.dart';

/// Native inference binding. The implementation lives in `llama_ffi.dart`
/// (llama.cpp behind a small C ABI); tests can supply a fake.
abstract interface class LlamaBinding {
  /// Loads a GGUF file and returns a handle to it. Throws on failure with a
  /// message that is safe to show to the user.
  LlamaHandle load(String path, int ctx, int threads, int gpuLayers);

  /// Requests cancellation of whatever is generating on [handleAddress].
  ///
  /// Safe to call from another isolate while that handle is generating: the
  /// native side only sets an atomic flag.
  void cancelAt(int handleAddress);
}

abstract interface class LlamaHandle {
  /// Native pointer as an int, so the UI isolate can cancel generation.
  int get address;

  /// Context size actually allocated, in tokens.
  int get contextSize;

  /// Runs one completion. Blocks the calling isolate until it finishes.
  void generate(
    String prompt,
    int maxTokens, {
    required void Function(String token) onToken,
    double temperature,
    int topK,
    double topP,
    double repeatPenalty,
  });

  void cancel();

  void dispose();
}

final class _LoadCmd {
  const _LoadCmd(this.path, this.ctx, this.threads);
  final String path;
  final int ctx;
  final int threads;
}

final class _LoadedMsg {
  const _LoadedMsg(this.address, this.contextSize);
  final int address;
  final int contextSize;
}

final class _LoadErrMsg {
  const _LoadErrMsg(this.message);
  final String message;
}

final class _GenerateCmd {
  const _GenerateCmd(
    this.requestId,
    this.prompt,
    this.maxTokens,
    this.temperature,
    this.topK,
    this.topP,
    this.repeatPenalty,
  );
  final int requestId;
  final String prompt;
  final int maxTokens;
  final double temperature;
  final int topK;
  final double topP;
  final double repeatPenalty;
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

final class _StopCmd {
  const _StopCmd();
}

final class _DisposeCmd {
  const _DisposeCmd();
}

final class _DisposedMsg {
  const _DisposedMsg();
}

class _ActiveRequest {
  _ActiveRequest(this.controller, this.filter);
  final StreamController<String> controller;
  final StopFilter filter;
}

/// Orchestrates on-device generation.
///
/// Inference runs in a dedicated isolate so the UI keeps painting. The isolate
/// is spawned with [_llmWorkerMain] and receives [bindingFactory], which must be
/// a top-level or static function: a closure cannot be sent to another isolate
/// and `Isolate.spawn` would throw. Cancellation goes around the isolate (see
/// [LlamaBinding.cancelAt]) because a blocking native call cannot service
/// messages.
class LlmService {
  LlmService(this._bindingFactory);

  final LlamaBinding Function() _bindingFactory;
  Isolate? _isolate;
  SendPort? _toWorker;
  ReceivePort? _fromWorker;
  int _nextRequestId = 1;
  int? _handleAddress;
  int _contextSize = 0;
  Completer<void>? _loadCompleter;
  Completer<void>? _disposeAck;
  final _inFlight = <int, _ActiveRequest>{};

  bool get isLoaded => _handleAddress != null;

  int get contextSize => _contextSize;

  static bool shouldPlayAvatarVideo({required int availableRamMb}) =>
      availableRamMb >= 1400;

  /// Loads [ggufPath]. Completes when the model is ready, or throws with a
  /// readable message when it cannot be loaded.
  Future<void> load(
    String ggufPath, {
    int ctx = 4096,
    int threads = 4,
  }) async {
    await _ensureWorker();
    if (_loadCompleter != null) {
      throw StateError('A model load is already running.');
    }
    final completer = Completer<void>();
    _loadCompleter = completer;
    _handleAddress = null;
    _toWorker!.send(_LoadCmd(ggufPath, ctx, threads.clamp(1, 8)));
    return completer.future;
  }

  /// Streams a reply to [userMessage] using [template] for the model family.
  Stream<String> reply({
    required String system,
    required String userMessage,
    List<String> memories = const [],
    int maxTokens = 160,
    ChatTemplate template = chatmlTemplate,
    double temperature = 0.8,
    int topK = 40,
    double topP = 0.92,
    double repeatPenalty = 1.15,
  }) {
    final port = _toWorker;
    if (port == null || _handleAddress == null) {
      return Stream<String>.error(
        StateError('Model is not loaded yet.'),
      );
    }
    final id = _nextRequestId++;
    final filter = StopFilter(template.stopStrings);
    late final StreamController<String> controller;
    controller = StreamController<String>(
      onListen: () {
        _inFlight[id] = _ActiveRequest(controller, filter);
        port.send(
          _GenerateCmd(
            id,
            template.render(
              system: system,
              memories: memories.take(4).toList(growable: false),
              userMessage: userMessage,
            ),
            maxTokens,
            temperature,
            topK,
            topP,
            repeatPenalty,
          ),
        );
      },
      onCancel: () => _stopRequest(id),
    );
    return controller.stream;
  }

  /// Stops any generation that is running.
  void stop() {
    _toWorker?.send(const _StopCmd());
    final address = _handleAddress;
    if (address != null) _bindingFactory().cancelAt(address);
    for (final id in _inFlight.keys.toList(growable: false)) {
      _stopRequest(id);
    }
  }

  void _stopRequest(int id) {
    final active = _inFlight.remove(id);
    if (active == null) return;
    final address = _handleAddress;
    if (address != null) _bindingFactory().cancelAt(address);
    if (!active.controller.isClosed) active.controller.close();
  }

  Future<void> _ensureWorker() async {
    if (_toWorker != null) return;
    final rx = ReceivePort();
    _fromWorker = rx;
    final ready = Completer<SendPort>();
    rx.listen((msg) => _onWorkerMessage(msg, ready));
    try {
      _isolate = await Isolate.spawn(
        _llmWorkerMain,
        (rx.sendPort, _bindingFactory),
        debugName: 'sofey-llm',
      );
    } catch (e) {
      rx.close();
      _fromWorker = null;
      throw StateError(
        'Could not start the inference isolate: $e. The binding factory must '
        'be a top-level function.',
      );
    }
    _toWorker = await ready.future;
  }

  void _onWorkerMessage(Object? msg, Completer<SendPort> ready) {
    if (msg is SendPort) {
      if (!ready.isCompleted) ready.complete(msg);
      return;
    }
    if (msg is _LoadedMsg) {
      _handleAddress = msg.address;
      _contextSize = msg.contextSize;
      final c = _loadCompleter;
      _loadCompleter = null;
      if (c != null && !c.isCompleted) c.complete();
      return;
    }
    if (msg is _LoadErrMsg) {
      final c = _loadCompleter;
      _loadCompleter = null;
      if (c != null && !c.isCompleted) {
        c.completeError(StateError(msg.message));
      }
      return;
    }
    if (msg is _DisposedMsg) {
      final c = _disposeAck;
      _disposeAck = null;
      if (c != null && !c.isCompleted) c.complete();
      return;
    }
    if (msg is _TokenMsg) {
      final active = _inFlight[msg.requestId];
      if (active == null) return;
      final out = active.filter.feed(msg.token);
      if (out.isNotEmpty && !active.controller.isClosed) {
        active.controller.add(out);
      }
      if (active.filter.isStopped) _stopRequest(msg.requestId);
      return;
    }
    if (msg is _DoneMsg) {
      final active = _inFlight.remove(msg.requestId);
      if (active == null) return;
      final rest = active.filter.flush();
      if (rest.isNotEmpty && !active.controller.isClosed) {
        active.controller.add(rest);
      }
      if (!active.controller.isClosed) active.controller.close();
      return;
    }
    if (msg is _ErrorMsg) {
      final active = _inFlight.remove(msg.requestId);
      if (active == null) return;
      if (!active.controller.isClosed) {
        active.controller.addError(StateError(msg.message));
        active.controller.close();
      }
    }
  }

  Future<void> dispose() async {
    for (final active in _inFlight.values) {
      if (!active.controller.isClosed) await active.controller.close();
    }
    _inFlight.clear();
    final port = _toWorker;
    if (port != null) {
      final address = _handleAddress;
      if (address != null) _bindingFactory().cancelAt(address);
      final ack = Completer<void>();
      _disposeAck = ack;
      port.send(const _DisposeCmd());
      try {
        await ack.future.timeout(const Duration(seconds: 5));
      } catch (_) {
        // The worker did not confirm; kill it and let the OS reclaim memory
        // rather than freeing a handle that may still be in use.
      }
    }
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _toWorker = null;
    _fromWorker?.close();
    _fromWorker = null;
    _handleAddress = null;
    _contextSize = 0;
  }
}

/// Isolate entry point. Top-level on purpose: it must be sendable.
void _llmWorkerMain((SendPort, LlamaBinding Function()) init) {
  final (out, bindingFactory) = init;
  final rx = ReceivePort();
  out.send(rx.sendPort);

  final binding = bindingFactory();
  LlamaHandle? handle;

  rx.listen((msg) {
    if (msg is _LoadCmd) {
      try {
        handle?.dispose();
        handle = null;
        final loaded = binding.load(msg.path, msg.ctx, msg.threads, 0);
        handle = loaded;
        out.send(_LoadedMsg(loaded.address, loaded.contextSize));
      } catch (e) {
        out.send(_LoadErrMsg(_describe(e)));
      }
    } else if (msg is _GenerateCmd) {
      final active = handle;
      if (active == null) {
        out.send(_ErrorMsg(msg.requestId, 'Model is not loaded.'));
        return;
      }
      try {
        active.generate(
          msg.prompt,
          msg.maxTokens,
          onToken: (tok) => out.send(_TokenMsg(msg.requestId, tok)),
          temperature: msg.temperature,
          topK: msg.topK,
          topP: msg.topP,
          repeatPenalty: msg.repeatPenalty,
        );
        out.send(_DoneMsg(msg.requestId));
      } catch (e) {
        out.send(_ErrorMsg(msg.requestId, _describe(e)));
      }
    } else if (msg is _StopCmd) {
      handle?.cancel();
    } else if (msg is _DisposeCmd) {
      handle?.dispose();
      handle = null;
      out.send(const _DisposedMsg());
    }
  });
}

String _describe(Object e) {
  final text = e.toString();
  return text.startsWith('Exception: ') ? text.substring(11) : text;
}
