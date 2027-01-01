import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

class ModelTier {
  const ModelTier({
    required this.id,
    required this.bytes,
    required this.quant,
    required this.ctx,
    required this.url,
    required this.sha256Hex,
    this.label = '',
    this.templateId = 'chatml',
    this.localPath,
  });

  final String id;
  final int bytes;
  final String quant;
  final int ctx;
  final String url;
  final String sha256Hex;

  /// Shown in the Engine/Talk UI, e.g. "Balanced · Qwen2.5 1.5B".
  final String label;

  /// Chat format for the GGUF family, see `services/llm/chat_template.dart`.
  final String templateId;

  /// Set only for a model he imported from the phone: the file is already on
  /// disk, so there is nothing to download and no published checksum to match.
  final String? localPath;

  bool get isImported => localPath != null;
}

class DownloadCancelled implements Exception {}

class ChecksumMismatch implements Exception {}

class InsufficientStorage implements Exception {
  const InsufficientStorage(this.requiredBytes);
  final int requiredBytes;
}

class ModelManager {
  ModelManager({
    required this.dio,
    required this.modelsDir,
    required this.freeSpaceBytes,
    required this.confirmMobileData,
    required this.onProgress,
    required this.onActiveTierChanged,
    this.tierCatalog = tiers,
  });

  final Dio dio;
  final Future<Directory> Function() modelsDir;
  final Future<int> Function() freeSpaceBytes;
  final Future<bool> Function(int megabytes) confirmMobileData;
  final void Function(String tierId, double progress) onProgress;
  final Future<void> Function(String tierId) onActiveTierChanged;
  final Map<String, ModelTier> tierCatalog;

  CancelToken? _cancelToken;

  /// Real GGUF files, Apache-2.0 licensed (Qwen2.5 instruct, ChatML format).
  /// Sizes and SHA-256 come from the Hugging Face file metadata, so a truncated
  /// download is caught before the engine ever opens the file.
  static const Map<String, ModelTier> tiers = {
    'light': ModelTier(
      id: 'light',
      label: 'Light · Qwen2.5 0.5B',
      bytes: 491400032,
      quant: 'Q4_K_M',
      ctx: 2048,
      url:
          'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_k_m.gguf',
      sha256Hex: '74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db',
    ),
    'balanced': ModelTier(
      id: 'balanced',
      label: 'Balanced · Qwen2.5 1.5B',
      bytes: 1117320736,
      quant: 'Q4_K_M',
      ctx: 4096,
      url:
          'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf',
      sha256Hex: '6a1a2eb6d15622bf3c96857206351ba97e1af16c30d7a74ee38970e434e9407e',
    ),
    'smart': ModelTier(
      id: 'smart',
      label: 'Smart · Qwen2.5 3B',
      bytes: 2104932768,
      quant: 'Q4_K_M',
      ctx: 4096,
      url:
          'https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/main/qwen2.5-3b-instruct-q4_k_m.gguf',
      sha256Hex: '626b4a6678b86442240e33df819e00132d3ba7dddfe1cdc4fbb18e0a9615c62d',
    ),
  };

  Future<File> downloadTier(
    String tierId, {
    required bool onWifi,
  }) async {
    final tier = tierCatalog[tierId];
    if (tier == null) {
      throw ArgumentError.value(tierId, 'tierId', 'Unknown model tier');
    }
    if (tier.isImported || tier.url.isEmpty) {
      throw ArgumentError.value(
          tierId, 'tierId', 'This model is already on the phone');
    }

    if (!onWifi && tier.bytes > 300 * 1024 * 1024) {
      final mb = (tier.bytes / (1024 * 1024)).round();
      final ok = await confirmMobileData(mb);
      if (!ok) throw DownloadCancelled();
    }

    final dir = await modelsDir();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final partFile = File('${dir.path}/${tier.id}.gguf.part');
    final existing = await partFile.exists() ? await partFile.length() : 0;
    final resuming = existing > 0 && existing < tier.bytes;
    final remaining = resuming ? tier.bytes - existing : tier.bytes;

    if (await freeSpaceBytes() < (remaining * 1.2).ceil()) {
      throw InsufficientStorage(tier.bytes);
    }

    _cancelToken = CancelToken();
    await dio.download(
      tier.url,
      partFile.path,
      cancelToken: _cancelToken,
      deleteOnError: false,
      // Resume has to append: the default write mode truncates the .part file
      // and the byte offset we report would then be a lie.
      fileAccessMode: resuming ? FileAccessMode.append : FileAccessMode.write,
      options: Options(
        headers: resuming ? {'Range': 'bytes=$existing-'} : null,
        followRedirects: true,
      ),
      onReceiveProgress: (received, _) {
        final done = (resuming ? existing : 0) + received;
        final ratio = (done / tier.bytes).clamp(0.0, 1.0);
        onProgress(tier.id, ratio);
      },
    );

    final digest = await sha256.bind(partFile.openRead()).first;
    if (digest.toString() != tier.sha256Hex) {
      await partFile.delete();
      throw ChecksumMismatch();
    }

    final finalFile = File('${dir.path}/${tier.id}.gguf');
    if (await finalFile.exists()) await finalFile.delete();
    await partFile.rename(finalFile.path);
    await onActiveTierChanged(tier.id);
    return finalFile;
  }

  void pause() {
    _cancelToken?.cancel('paused_by_user');
    _cancelToken = null;
  }
}
