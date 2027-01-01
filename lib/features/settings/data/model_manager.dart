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

  /// Shown in the Engine/Talk UI, e.g. "Balanced · Qwen3.5 2B".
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

  /// Real GGUF files, Apache-2.0 licensed (Qwen3.5 instruct, ChatML format).
  /// Sizes and SHA-256 come from the Hugging Face file metadata, so a truncated
  /// download is caught before the engine ever opens the file.
  static const Map<String, ModelTier> tiers = {
    'light': ModelTier(
      id: 'light',
      label: 'Light · Qwen3.5 0.8B',
      bytes: 532517120,
      quant: 'Q4_K_M',
      ctx: 2048,
      url:
          'https://huggingface.co/unsloth/Qwen3.5-0.8B-GGUF/resolve/main/Qwen3.5-0.8B-Q4_K_M.gguf',
      sha256Hex: 'bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517',
    ),
    'balanced': ModelTier(
      id: 'balanced',
      label: 'Balanced · Qwen3.5 2B',
      bytes: 1280835840,
      quant: 'Q4_K_M',
      ctx: 4096,
      url:
          'https://huggingface.co/unsloth/Qwen3.5-2B-GGUF/resolve/main/Qwen3.5-2B-Q4_K_M.gguf',
      sha256Hex: 'aaf42c8b7c3cab2bf3d69c355048d4a0ee9973d48f16c731c0520ee914699223',
    ),
    'smart': ModelTier(
      id: 'smart',
      label: 'Smart · Qwen3.5 4B',
      bytes: 2740937888,
      quant: 'Q4_K_M',
      ctx: 4096,
      url:
          'https://huggingface.co/unsloth/Qwen3.5-4B-GGUF/resolve/main/Qwen3.5-4B-Q4_K_M.gguf',
      sha256Hex: '00fe7986ff5f6b463e62455821146049db6f9313603938a70800d1fb69ef11a4',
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
