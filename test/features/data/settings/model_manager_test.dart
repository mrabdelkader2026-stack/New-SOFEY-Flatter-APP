import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/features/settings/data/model_manager.dart';

class _FakeDio extends Fake implements Dio {
  _FakeDio(this.onDownload);

  final Future<Response<dynamic>> Function(
    String urlPath,
    String savePath,
    Options? options,
    ProgressCallback? onReceiveProgress,
  ) onDownload;

  @override
  Future<Response<dynamic>> download(
    String urlPath,
    dynamic savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool deleteOnError = true,
    String lengthHeader = Headers.contentLengthHeader,
    Object? data,
    Options? options,
    FileAccessMode fileAccessMode = FileAccessMode.write,
  }) {
    return onDownload(urlPath, savePath as String, options, onReceiveProgress);
  }
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sofey_model_mgr_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('resumes from existing .part file and promotes on valid SHA-256', () async {
    final fullBytes = utf8.encode('0123456789');
    final expectedSha = sha256.convert(fullBytes).toString();
    final partFile = File('${tempDir.path}/light.gguf.part');
    await partFile.writeAsBytes(fullBytes.sublist(0, 4));

    String? capturedRangeHeader;
    String? activatedTier;
    final progressEvents = <double>[];

    final manager = ModelManager(
      dio: _FakeDio((_, savePath, options, onProgress) async {
        capturedRangeHeader = options?.headers?['Range'] as String?;
        final sink = File(savePath).openWrite(mode: FileMode.append);
        sink.add(fullBytes.sublist(4));
        await sink.close();
        onProgress?.call(6, 6);
        return Response(requestOptions: RequestOptions(path: savePath));
      }),
      modelsDir: () async => tempDir,
      freeSpaceBytes: () async => 1024,
      confirmMobileData: (_) async => true,
      onProgress: (_, ratio) => progressEvents.add(ratio),
      onActiveTierChanged: (tierId) async => activatedTier = tierId,
      tierCatalog: {
        'light': ModelTier(
          id: 'light',
          bytes: fullBytes.length,
          quant: 'Q4_K_M',
          ctx: 2048,
          url: 'https://example.com',
          sha256Hex: expectedSha,
        ),
      },
    );

    final installed = await manager.downloadTier('light', onWifi: true);

    expect(capturedRangeHeader, 'bytes=4-');
    expect(installed.path, '${tempDir.path}/light.gguf');
    expect(await installed.exists(), isTrue);
    expect(await partFile.exists(), isFalse);
    expect(await installed.readAsBytes(), fullBytes);
    expect(progressEvents.last, 1.0);
    expect(activatedTier, 'light');
  });

  test('deletes corrupt .part file and throws ChecksumMismatch', () async {
    final payload = utf8.encode('corrupted-bytes');
    final partFile = File('${tempDir.path}/light.gguf.part');

    final manager = ModelManager(
      dio: _FakeDio((_, savePath, __, ___) async {
        await File(savePath).writeAsBytes(payload);
        return Response(requestOptions: RequestOptions(path: savePath));
      }),
      modelsDir: () async => tempDir,
      freeSpaceBytes: () async => 1024,
      confirmMobileData: (_) async => true,
      onProgress: (_, __) {},
      onActiveTierChanged: (_) async {},
      tierCatalog: {
        'light': ModelTier(
          id: 'light',
          bytes: payload.length,
          quant: 'Q4_K_M',
          ctx: 2048,
          url: 'https://example.com',
          sha256Hex: '0' * 64,
        ),
      },
    );

    await expectLater(
      manager.downloadTier('light', onWifi: true),
      throwsA(isA<ChecksumMismatch>()),
    );
    expect(await partFile.exists(), isFalse);
    expect(await File('${tempDir.path}/light.gguf').exists(), isFalse);
  });

  test('aborts before download when user declines mobile data over 300 MB', () async {
    var downloadCalled = false;

    final manager = ModelManager(
      dio: _FakeDio((_, savePath, __, ___) async {
        downloadCalled = true;
        return Response(requestOptions: RequestOptions(path: savePath));
      }),
      modelsDir: () async => tempDir,
      freeSpaceBytes: () async => 2 * 1024 * 1024 * 1024,
      confirmMobileData: (_) async => false,
      onProgress: (_, __) {},
      onActiveTierChanged: (_) async {},
    );

    await expectLater(
      manager.downloadTier('light', onWifi: false),
      throwsA(isA<DownloadCancelled>()),
    );
    expect(downloadCalled, isFalse);
  });
}
