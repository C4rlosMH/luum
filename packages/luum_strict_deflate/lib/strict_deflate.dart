import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

const _asset = 'package:luum_strict_deflate/strict_deflate.dart';

final class _Context extends Opaque {}

@Native<Uint32 Function()>(symbol: 'luum_deflate_abi', assetId: _asset)
external int _abi();

@Native<Pointer<Uint8> Function()>(
  symbol: 'luum_deflate_version',
  assetId: _asset,
)
external Pointer<Uint8> _version();

@Native<Pointer<_Context> Function(Uint32, Uint32)>(
  symbol: 'luum_deflate_create',
  assetId: _asset,
)
external Pointer<_Context> _create(int inputBytes, int outputBytes);

@Native<Void Function(Pointer<_Context>)>(
  symbol: 'luum_deflate_destroy',
  assetId: _asset,
)
external void _destroy(Pointer<_Context> context);

void _verifyVersion() {
  final abi = _abi();
  if (abi != 1) throw StateError('Unexpected ABI: $abi');
  final version = _version();
  if (version == nullptr ||
      version[0] != 49 ||
      version[1] != 46 ||
      version[2] != 52 ||
      version[3] != 0) {
    throw StateError('Expected native zlib 1.4');
  }
}

@Native<
  Int32 Function(
    Pointer<_Context>,
    Pointer<Uint8>,
    Uint32,
    Pointer<Uint8>,
    Uint32,
    Pointer<Uint32>,
    Pointer<Uint32>,
  )
>(symbol: 'luum_deflate_step', assetId: _asset)
external int _step(
  Pointer<_Context> context,
  Pointer<Uint8> input,
  int inputLength,
  Pointer<Uint8> output,
  int outputCapacity,
  Pointer<Uint32> consumed,
  Pointer<Uint32> produced,
);

enum StrictDeflateFailureKind {
  length,
  trailing,
  truncated,
  invalid,
  memory,
  nativeContract,
}

final class StrictDeflateFailure implements Exception {
  const StrictDeflateFailure(this.kind);
  final StrictDeflateFailureKind kind;
  @override
  String toString() => 'StrictDeflateFailure(${kind.name})';
}

StrictDeflateFailure _failure(int code) => StrictDeflateFailure(switch (code) {
  -3 => StrictDeflateFailureKind.invalid,
  -4 => StrictDeflateFailureKind.length,
  -5 => StrictDeflateFailureKind.trailing,
  -6 => StrictDeflateFailureKind.truncated,
  -7 => StrictDeflateFailureKind.memory,
  _ => StrictDeflateFailureKind.nativeContract,
});

/// Dart adapter. Each invocation owns its native resources.
/// Input chunks must be at most 4096 bytes. Output is an independent copy.
/// Output is provisional until this future completes successfully. The caller
/// must discard it on any failure; CRC and SHA-256 belong to the ZIP auditor.
final class StrictDeflateDecoder {
  const StrictDeflateDecoder();

  Future<void> decode(
    Stream<Uint8List> chunks, {
    required int compressedBytes,
    required int uncompressedBytes,
    required void Function(Uint8List) onOutput,
  }) async {
    if (compressedBytes < 1 ||
        compressedBytes > 268435456 ||
        uncompressedBytes < 0 ||
        uncompressedBytes > 67108864) {
      throw const StrictDeflateFailure(StrictDeflateFailureKind.length);
    }
    _verifyVersion();
    final arena = Arena();
    Pointer<_Context> context = nullptr;
    try {
      context = _create(compressedBytes, uncompressedBytes);
      if (context == nullptr) {
        throw const StrictDeflateFailure(StrictDeflateFailureKind.memory);
      }
      final input = arena<Uint8>(4096);
      final output = arena<Uint8>(8192);
      final consumed = arena<Uint32>();
      final produced = arena<Uint32>();
      var received = 0;
      var totalIn = 0;
      var totalOut = 0;
      var done = false;

      int step(int offset, int length) {
        final status = _step(
          context,
          input + offset,
          length,
          output,
          8192,
          consumed,
          produced,
        );
        if (status < 0) throw _failure(status);
        final used = consumed.value;
        final made = produced.value;
        if (status > 2 ||
            used > length ||
            made > 8192 ||
            totalIn + used > compressedBytes ||
            totalOut + made > uncompressedBytes ||
            (status == 2 && (length != 0 || used != 0 || made != 0)) ||
            (status == 0 && used == 0 && made == 0)) {
          throw const StrictDeflateFailure(
            StrictDeflateFailureKind.nativeContract,
          );
        }
        totalIn += used;
        totalOut += made;
        if (status == 1) {
          if (totalIn != compressedBytes ||
              totalOut != uncompressedBytes ||
              used != length) {
            throw const StrictDeflateFailure(
              StrictDeflateFailureKind.nativeContract,
            );
          }
          done = true;
        }
        if (made != 0) {
          onOutput(Uint8List.fromList(output.asTypedList(made)));
        }
        return status;
      }

      await for (final chunk in chunks) {
        if (chunk.isEmpty) continue;
        if (done || chunk.length > compressedBytes - received) {
          throw const StrictDeflateFailure(StrictDeflateFailureKind.trailing);
        }
        if (chunk.length > 4096) {
          throw const StrictDeflateFailure(StrictDeflateFailureKind.length);
        }
        received += chunk.length;
        input.asTypedList(chunk.length).setAll(0, chunk);
        var offset = 0;
        while (offset < chunk.length) {
          final status = step(offset, chunk.length - offset);
          offset += consumed.value;
          if (status == 1) break;
          if (status == 2) {
            throw const StrictDeflateFailure(
              StrictDeflateFailureKind.nativeContract,
            );
          }
        }
      }
      if (received != compressedBytes) {
        throw const StrictDeflateFailure(StrictDeflateFailureKind.truncated);
      }
      // A full output buffer may require further calls with no input.
      while (!done) {
        final status = step(0, 0);
        if (status == 2) {
          throw const StrictDeflateFailure(StrictDeflateFailureKind.truncated);
        }
      }
    } finally {
      try {
        if (context != nullptr) _destroy(context);
      } finally {
        arena.releaseAll();
      }
    }
  }
}
