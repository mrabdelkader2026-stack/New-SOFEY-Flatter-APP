import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'llm_service.dart';

// ---------------------------------------------------------------------------
// Native signatures (native/sofey_llm.c)
// ---------------------------------------------------------------------------

typedef _AbiVersionNative = Int32 Function();
typedef _AbiVersionDart = int Function();

typedef _LoadNative = Pointer<Void> Function(
    Pointer<Utf8> path, Int32 nCtx, Int32 threads, Pointer<Utf8> err, Int32 errCap);
typedef _LoadDart = Pointer<Void> Function(
    Pointer<Utf8> path, int nCtx, int threads, Pointer<Utf8> err, int errCap);

typedef _FreeNative = Void Function(Pointer<Void>);
typedef _FreeDart = void Function(Pointer<Void>);

typedef _CancelNative = Void Function(Pointer<Void>);
typedef _CancelDart = void Function(Pointer<Void>);

typedef _IntOfHandleNative = Int32 Function(Pointer<Void>);
typedef _IntOfHandleDart = int Function(Pointer<Void>);

typedef _TokenCbNative = Void Function(Pointer<Uint8>, Int32, Pointer<Void>);

typedef _GenerateNative = Int32 Function(
  Pointer<Void> handle,
  Pointer<Utf8> prompt,
  Int32 maxTokens,
  Float temp,
  Int32 topK,
  Float topP,
  Float repeatPenalty,
  Pointer<NativeFunction<_TokenCbNative>> onToken,
  Pointer<Void> userData,
  Pointer<Utf8> err,
  Int32 errCap,
);
typedef _GenerateDart = int Function(
  Pointer<Void> handle,
  Pointer<Utf8> prompt,
  int maxTokens,
  double temp,
  int topK,
  double topP,
  double repeatPenalty,
  Pointer<NativeFunction<_TokenCbNative>> onToken,
  Pointer<Void> userData,
  Pointer<Utf8> err,
  int errCap,
);

const int _abiVersion = 1;
const int _errCap = 512;

/// llama.cpp behind the small C ABI in `native/sofey_llm.c`.
final class SofeyLlamaBinding implements LlamaBinding {
  SofeyLlamaBinding({String? libraryPath}) : _lib = _openLibrary(libraryPath) {
    _abi = _lib.lookupFunction<_AbiVersionNative, _AbiVersionDart>('sofey_llm_abi_version');
    final version = _abi();
    if (version != _abiVersion) {
      throw UnsupportedError(
        'Sofey engine ABI $version does not match the app (expected $_abiVersion).',
      );
    }
    _load = _lib.lookupFunction<_LoadNative, _LoadDart>('sofey_llm_load');
    _free = _lib.lookupFunction<_FreeNative, _FreeDart>('sofey_llm_free');
    _cancel = _lib.lookupFunction<_CancelNative, _CancelDart>('sofey_llm_cancel');
    _generate = _lib.lookupFunction<_GenerateNative, _GenerateDart>('sofey_llm_generate');
    _nCtx = _lib.lookupFunction<_IntOfHandleNative, _IntOfHandleDart>('sofey_llm_n_ctx');
  }

  static DynamicLibrary _openLibrary(String? explicitPath) {
    if (explicitPath != null) return DynamicLibrary.open(explicitPath);
    if (Platform.isAndroid) return DynamicLibrary.open('libsofeyllama.so');
    if (Platform.isLinux) return DynamicLibrary.open('libsofeyllama.so');
    if (Platform.isMacOS) return DynamicLibrary.open('libsofeyllama.dylib');
    if (Platform.isIOS) return DynamicLibrary.process();
    throw UnsupportedError(
      'The Sofey engine is not available on ${Platform.operatingSystem}.',
    );
  }

  final DynamicLibrary _lib;
  late final _AbiVersionDart _abi;
  late final _LoadDart _load;
  late final _FreeDart _free;
  late final _CancelDart _cancel;
  late final _GenerateDart _generate;
  late final _IntOfHandleDart _nCtx;

  @override
  LlamaHandle load(String path, int ctx, int threads, int gpuLayers) {
    final pathPtr = path.toNativeUtf8();
    final errPtr = calloc<Uint8>(_errCap).cast<Utf8>();
    try {
      final handle = _load(pathPtr, ctx, threads, errPtr, _errCap);
      if (handle == nullptr) {
        throw StateError(_readError(errPtr, 'The model could not be loaded.'));
      }
      return SofeyLlamaHandle(
        binding: this,
        handle: handle,
        contextSize: _nCtx(handle),
      );
    } finally {
      calloc.free(pathPtr);
      calloc.free(errPtr);
    }
  }

  @override
  void cancelAt(int handleAddress) {
    if (handleAddress == 0) return;
    _cancel(Pointer<Void>.fromAddress(handleAddress));
  }

  static String _readError(Pointer<Utf8> err, String fallback) {
    final text = err.toDartString();
    return text.trim().isEmpty ? fallback : text.trim();
  }
}

final class SofeyLlamaHandle implements LlamaHandle {
  SofeyLlamaHandle({
    required SofeyLlamaBinding binding,
    required Pointer<Void> handle,
    required int contextSize,
  })  : _binding = binding,
        _handle = handle,
        _contextSize = contextSize;

  final SofeyLlamaBinding _binding;
  Pointer<Void> _handle;
  final int _contextSize;
  bool _disposed = false;

  @override
  int get address => _handle.address;

  @override
  int get contextSize => _contextSize;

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
    if (_disposed) throw StateError('The model was already unloaded.');
    final promptPtr = prompt.toNativeUtf8();
    final errPtr = calloc<Uint8>(_errCap).cast<Utf8>();
    final callable = NativeCallable<_TokenCbNative>.isolateLocal(
      (Pointer<Uint8> piece, int len, Pointer<Void> _) {
        if (len <= 0) return;
        final bytes = piece.asTypedList(len);
        onToken(utf8.decode(bytes, allowMalformed: true));
      },
    );
    try {
      final produced = _binding._generate(
        _handle,
        promptPtr,
        maxTokens,
        temperature,
        topK,
        topP,
        repeatPenalty,
        callable.nativeFunction,
        nullptr,
        errPtr,
        _errCap,
      );
      if (produced < 0) {
        throw StateError(
          SofeyLlamaBinding._readError(errPtr, 'Generation failed.'),
        );
      }
    } finally {
      callable.close();
      calloc.free(promptPtr);
      calloc.free(errPtr);
    }
  }

  @override
  void cancel() => _binding.cancelAt(address);

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _binding._free(_handle);
    _handle = nullptr;
  }
}
