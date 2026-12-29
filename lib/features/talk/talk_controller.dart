import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sofey/features/settings/data/model_manager.dart';
import 'package:sofey/services/llm/chat_template.dart';
import 'package:sofey/services/llm/engine_binding.dart';
import 'package:sofey/services/llm/llm_service.dart';

enum TalkStatus {
  checking,

  /// No model file on the phone yet.
  noModel,

  /// Model file is downloading.
  downloading,

  /// Model file is on disk, engine not loaded.
  modelReady,

  /// Engine is loading the model into RAM.
  loading,

  /// Engine is loaded and can answer.
  engineReady,

  /// Something failed; see [TalkController.error].
  error,
}

class ChatTurn {
  const ChatTurn({required this.text, required this.fromUser});
  final String text;
  final bool fromUser;
}

/// Drives the Talk tab: model download, engine load, one streaming reply at a
/// time, and cancel. Deliberately plain Dart + ChangeNotifier so the whole
/// vertical slice is easy to follow.
class TalkController extends ChangeNotifier {
  TalkController({
    LlmService? service,
    LlmService Function()? serviceFactory,
    String tierId = 'balanced',
    Future<Directory> Function()? modelsDir,
    Future<bool> Function(int megabytes)? confirmMobileData,
    Future<int> Function()? freeSpaceBytes,
    Dio? dio,
  })  : _tierId = tierId,
        _service = service ?? (serviceFactory ?? createSofeyLlmService)(),
        _serviceFactory = serviceFactory ??
            (service != null ? (() => service) : createSofeyLlmService),
        _modelsDirOverride = modelsDir,
        _confirmMobileData = confirmMobileData,
        _freeSpaceBytesOverride = freeSpaceBytes,
        _dio = dio ?? Dio();

  static const String systemPrompt =
      'إنتي صوفي، بتتكلمي مصري طبيعي ودافي. ردي بجمل قصيرة وواضحة.';

  LlmService _service;
  final LlmService Function() _serviceFactory;
  String _tierId;
  final Future<Directory> Function()? _modelsDirOverride;
  final Future<bool> Function(int megabytes)? _confirmMobileData;
  final Future<int> Function()? _freeSpaceBytesOverride;
  final Dio _dio;

  TalkStatus status = TalkStatus.checking;
  double downloadProgress = 0;
  String? error;
  String streaming = '';
  final List<ChatTurn> turns = [];

  StreamSubscription<String>? _sub;
  ModelManager? _manager;
  Directory? _dir;

  /// Tier currently selected on the Talk screen. Balanced by default.
  String get tierId => _tierId;

  ModelTier get tier =>
      ModelManager.tiers[_tierId] ?? ModelManager.tiers['balanced']!;

  /// Tiers offered in the UI, lightest first.
  List<ModelTier> get offeredTiers => [
        ModelManager.tiers['light']!,
        ModelManager.tiers['balanced']!,
      ];

  /// Switches model tier. Unloads the engine first when one is loaded, so the
  /// phone never holds a model that no longer matches what the screen says.
  Future<void> selectTier(String id) async {
    if (id == _tierId || !ModelManager.tiers.containsKey(id)) return;
    if (isStreaming || status == TalkStatus.downloading || status == TalkStatus.loading) {
      return;
    }
    final hadEngine = status == TalkStatus.engineReady;
    _tierId = id;
    error = null;
    downloadProgress = 0;
    if (hadEngine) {
      await _service.dispose();
      _service = _serviceFactory();
    }
    if (_dir == null) {
      status = TalkStatus.checking;
    } else {
      status = await modelFile.exists() ? TalkStatus.modelReady : TalkStatus.noModel;
    }
    _notify();
  }

  bool get isStreaming => _sub != null;

  bool get canSend =>
      status == TalkStatus.engineReady && !isStreaming && !_disposed;

  bool _disposed = false;

  File get modelFile => File('${_dir!.path}/${tier.id}.gguf');

  Future<Directory> _resolveDir() async {
    final override = _modelsDirOverride;
    if (override != null) return override();
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/models');
  }

  Future<void> init() async {
    try {
      _dir = await _resolveDir();
      if (!await _dir!.exists()) await _dir!.create(recursive: true);
      _manager = ModelManager(
        dio: _dio,
        modelsDir: () async => _dir!,
        freeSpaceBytes: _freeSpaceBytes,
        confirmMobileData: _confirmMobileData ?? (_) async => true,
        onProgress: (_, ratio) {
          downloadProgress = ratio;
          _notify();
        },
        onActiveTierChanged: (_) async {},
      );
      final exists = await modelFile.exists();
      status = exists ? TalkStatus.modelReady : TalkStatus.noModel;
    } catch (e) {
      error = _describe(e);
      status = TalkStatus.error;
    }
    _notify();
  }

  Future<int> _freeSpaceBytes() async {
    final override = _freeSpaceBytesOverride;
    if (override != null) return override();
    // Flutter has no portable free-space API; the download itself fails loudly
    // when the phone is out of room, so do not block on a guess here.
    return 32 * 1024 * 1024 * 1024;
  }

  Future<void> downloadModel() async {
    final manager = _manager;
    if (manager == null) return;
    status = TalkStatus.downloading;
    error = null;
    downloadProgress = 0;
    _notify();
    try {
      await manager.downloadTier(tier.id, onWifi: true);
      status = TalkStatus.modelReady;
    } on DownloadCancelled {
      status = TalkStatus.noModel;
      error = 'Download cancelled.';
    } on ChecksumMismatch {
      status = TalkStatus.noModel;
      error = 'The downloaded file was incomplete (checksum mismatch). Try again.';
    } on InsufficientStorage {
      status = TalkStatus.noModel;
      error = 'Not enough free storage for the ${_mb(tier.bytes)} MB model.';
    } catch (e) {
      status = TalkStatus.noModel;
      error = 'Download failed: ${_describe(e)}';
    }
    _notify();
  }

  Future<void> loadModel() async {
    if (status == TalkStatus.loading) return;
    status = TalkStatus.loading;
    error = null;
    _notify();
    try {
      if (!await modelFile.exists()) {
        status = TalkStatus.noModel;
        error = 'Model file is missing on this phone.';
        _notify();
        return;
      }
      await _service.load(modelFile.path, ctx: tier.ctx, threads: 4);
      status = TalkStatus.engineReady;
    } catch (e) {
      error = _describe(e);
      status = TalkStatus.error;
    }
    _notify();
  }

  Future<void> send(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || !canSend) return;
    turns.add(ChatTurn(text: text, fromUser: true));
    streaming = '';
    error = null;
    _notify();

    final completer = Completer<void>();
    _sub = _service
        .reply(
          system: systemPrompt,
          userMessage: text,
          maxTokens: 200,
          template: templateById(tier.templateId),
        )
        .listen(
      (chunk) {
        streaming += chunk;
        _notify();
      },
      onError: (Object e) {
        error = _describe(e);
        _finishReply(completer);
      },
      onDone: () => _finishReply(completer),
      cancelOnError: true,
    );
    await completer.future;
  }

  void _finishReply(Completer<void> completer) {
    _sub = null;
    final text = streaming.trim();
    if (text.isNotEmpty) {
      turns.add(ChatTurn(text: text, fromUser: false));
    }
    streaming = '';
    if (!completer.isCompleted) completer.complete();
    _notify();
  }

  void stop() {
    if (_sub == null) return;
    _service.stop();
    _sub?.cancel();
    _sub = null;
    final text = streaming.trim();
    if (text.isNotEmpty) {
      turns.add(ChatTurn(text: text, fromUser: false));
    }
    streaming = '';
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    _service.dispose();
    super.dispose();
  }

  static String _mb(int bytes) => (bytes / (1024 * 1024)).round().toString();

  static String _describe(Object e) {
    final text = e.toString();
    return text.startsWith('Bad state: ') ? text.substring(11) : text;
  }
}
