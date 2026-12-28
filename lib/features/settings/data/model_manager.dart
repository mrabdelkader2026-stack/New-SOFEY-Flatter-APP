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
  });

  final String id;
  final int bytes;
  final String quant;
  final int ctx;
  final String url;
  final String sha256Hex;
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

  static const Map<String, ModelTier> tiers = {
    'light': ModelTier(
      id: 'light',
      bytes: 507 * 1024 * 1024,
      quant: 'Q4_K_M',
      ctx: 2048,
      url: 'https://example.com',
      sha256Hex: 'REPLACE_WITH_LIGHT_SHA256',
    ),
    'balanced': ModelTier(
      id: 'balanced',
      bytes: 768 * 1024 * 1024,
      quant: 'Q4_K_M',
      ctx: 3072,
      url: 'https://example.com',
      sha256Hex: 'REPLACE_WITH_BALANCED_SHA256',
    ),
    'smart': ModelTier(
      id: 'smart',
      bytes: 1200 * 1024 * 1024,
      quant: 'Q5_K_M',
      ctx: 4096,
      url: 'https://example.com',
      sha256Hex: 'REPLACE_WITH_SMART_SHA256',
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
    final remaining = (tier.bytes - existing).clamp(0, tier.bytes);

    if (await freeSpaceBytes() < (remaining * 1.2).ceil()) {
      throw InsufficientStorage(tier.bytes);
    }

    _cancelToken = CancelToken();
    await dio.download(
      tier.url,
      partFile.path,
      cancelToken: _cancelToken,
      deleteOnError: false,
      options: Options(
        headers: existing > 0 ? {'Range': 'bytes=$existing-'} : null,
      ),
      onReceiveProgress: (received, _) {
        final ratio = ((existing + received) / tier.bytes).clamp(0.0, 1.0);
        onProgress(tier.id, ratio);
      },
    );

    final digest = await sha256.bind(partFile.openRead()).first;
    if (digest.toString() != tier.sha256Hex) {
      await partFile.delete();
      throw ChecksumMismatch();
    }

    final finalFile = File('${dir.path}/${tier.id}.gguf');
    await partFile.rename(finalFile.path);
    await onActiveTierChanged(tier.id);
    return finalFile;
  }

  void pause() {
    _cancelToken?.cancel('paused_by_user');
    _cancelToken = null;
  }
}
