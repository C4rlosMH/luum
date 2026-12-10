import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:luum_strict_deflate/strict_deflate.dart';

import 'offline_zip_inspector.dart';

enum OfflineZipPayloadFailureKind {
  lengthMismatch,
  crcMismatch,
  invalidDeflate,
}

final class OfflineZipPayloadFailure implements Exception {
  final OfflineZipPayloadFailureKind kind;
  final String path;

  const OfflineZipPayloadFailure(this.kind, this.path);

  @override
  String toString() => 'OfflineZipPayloadFailure(${kind.name}, $path)';
}

/// Evidence about a structurally valid entry with checked payload and termination.
final class OfflineZipPayloadAuditEntry {
  final String path;
  final int bytes;
  final String sha256;

  const OfflineZipPayloadAuditEntry({
    required this.path,
    required this.bytes,
    required this.sha256,
  });
}

/// Read-only bounded audit. Does not extract or authorize installation.
/// Caller must retain exclusive ownership of a private file and check its
/// external SHA-256 separately. No installation authorization is implied.
final class OfflineZipPayloadAuditor {
  static const _inputChunkBytes = 4096;
  static final _crcTable = List<int>.generate(256, (index) {
    var crc = index;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc >> 1) ^ ((crc & 1) == 1 ? 0xedb88320 : 0);
    }
    return crc;
  }, growable: false);

  const OfflineZipPayloadAuditor();

  Future<List<OfflineZipPayloadAuditEntry>> audit(
    File file, {
    void Function(String path, Uint8List chunk)? onEntryChunk,
    Future<void> Function(OfflineZipPayloadAuditEntry entry)? onEntryComplete,
  }) async {
    final entries = await const OfflineZipInspector().inspect(file);
    final input = await file.open();
    try {
      final length = await input.length();
      final result = <OfflineZipPayloadAuditEntry>[];
      for (final entry in entries) {
        final digest = await _checked(input, entry, onEntryChunk);
        final checked = OfflineZipPayloadAuditEntry(
          path: entry.path,
          bytes: entry.bytes,
          sha256: digest.toString(),
        );
        await onEntryComplete?.call(checked);
        result.add(checked);
      }
      if (await input.length() != length) {
        throw const OfflineZipFailure(OfflineZipFailureKind.structure);
      }
      return List<OfflineZipPayloadAuditEntry>.unmodifiable(result);
    } finally {
      await input.close();
    }
  }

  Future<Digest> _checked(
    RandomAccessFile input,
    OfflineZipEntry entry,
    void Function(String path, Uint8List chunk)? onEntryChunk,
  ) async {
    var received = 0;
    var crc = 0xffffffff;
    final result = _DigestSink();
    final hash = sha256.startChunkedConversion(result);
    void consume(Uint8List chunk) {
      received += chunk.length;
      if (received > entry.bytes ||
          received > OfflineZipInspector.maxEntryBytes) {
        throw OfflineZipPayloadFailure(
          OfflineZipPayloadFailureKind.lengthMismatch,
          entry.path,
        );
      }
      for (final byte in chunk) {
        crc = _crcTable[(crc ^ byte) & 0xff] ^ (crc >> 8);
      }
      hash.add(chunk);
      // Provisional bytes: never persist or trust until audit and manifest succeed.
      onEntryChunk?.call(entry.path, chunk);
    }

    try {
      final chunks = _readCompressed(input, entry);
      if (entry.method == 0) {
        await for (final chunk in chunks) {
          consume(chunk);
        }
      } else if (entry.method == 8) {
        try {
          await const StrictDeflateDecoder().decode(
            chunks,
            compressedBytes: entry.compressedBytes,
            uncompressedBytes: entry.bytes,
            onOutput: consume,
          );
        } on StrictDeflateFailure catch (failure) {
          final kind = switch (failure.kind) {
            StrictDeflateFailureKind.length =>
              OfflineZipPayloadFailureKind.lengthMismatch,
            StrictDeflateFailureKind.invalid ||
            StrictDeflateFailureKind.trailing ||
            StrictDeflateFailureKind.truncated =>
              OfflineZipPayloadFailureKind.invalidDeflate,
            // Resource and ABI errors are operational failures, not evidence
            // that the archive is corrupt. Propagate; never fall back.
            _ => null,
          };
          if (kind == null) rethrow;
          throw OfflineZipPayloadFailure(kind, entry.path);
        }
      } else {
        throw const OfflineZipFailure(OfflineZipFailureKind.structure);
      }
      if (received != entry.bytes) {
        throw OfflineZipPayloadFailure(
          OfflineZipPayloadFailureKind.lengthMismatch,
          entry.path,
        );
      }
      if ((crc ^ 0xffffffff) != entry.crc32) {
        throw OfflineZipPayloadFailure(
          OfflineZipPayloadFailureKind.crcMismatch,
          entry.path,
        );
      }
    } finally {
      hash.close();
    }
    return result.value!;
  }

  Stream<Uint8List> _readCompressed(
    RandomAccessFile input,
    OfflineZipEntry entry,
  ) async* {
    await input.setPosition(entry.dataOffset);
    var remaining = entry.compressedBytes;
    while (remaining > 0) {
      final count = min(remaining, _inputChunkBytes);
      final chunk = await input.read(count);
      if (chunk.length != count) {
        throw OfflineZipPayloadFailure(
          OfflineZipPayloadFailureKind.lengthMismatch,
          entry.path,
        );
      }
      remaining -= chunk.length;
      yield chunk;
    }
  }
}

final class _DigestSink implements Sink<Digest> {
  Digest? value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}
