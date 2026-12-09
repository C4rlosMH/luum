import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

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

/// Evidence about emitted bytes, NOT proof of exact DEFLATE termination.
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
/// external SHA-256 separately. Exact DEFLATE termination remains a gate.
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

  Future<List<OfflineZipPayloadAuditEntry>> audit(File file) async {
    final entries = await const OfflineZipInspector().inspect(file);
    final input = await file.open();
    try {
      final length = await input.length();
      final result = <OfflineZipPayloadAuditEntry>[];
      for (final entry in entries) {
        final digest = await sha256.bind(_checked(input, entry)).single;
        result.add(
          OfflineZipPayloadAuditEntry(
            path: entry.path,
            bytes: entry.bytes,
            sha256: digest.toString(),
          ),
        );
      }
      if (await input.length() != length) {
        throw const OfflineZipFailure(OfflineZipFailureKind.structure);
      }
      return List<OfflineZipPayloadAuditEntry>.unmodifiable(result);
    } finally {
      await input.close();
    }
  }

  Stream<List<int>> _checked(
    RandomAccessFile input,
    OfflineZipEntry entry,
  ) async* {
    var received = 0;
    var crc = 0xffffffff;
    await for (final chunk in _decode(input, entry)) {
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
      yield chunk;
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
  }

  Stream<List<int>> _decode(
    RandomAccessFile input,
    OfflineZipEntry entry,
  ) async* {
    await input.setPosition(entry.dataOffset);
    var remaining = entry.compressedBytes;
    final filter = entry.method == 8
        ? RawZLibFilter.inflateFilter(raw: true)
        : null;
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
      if (filter == null) {
        yield chunk;
      } else {
        try {
          filter.process(chunk, 0, chunk.length);
          while (true) {
            final output = filter.processed(flush: false);
            if (output == null) break;
            yield output;
          }
        } on FormatException {
          throw OfflineZipPayloadFailure(
            OfflineZipPayloadFailureKind.invalidDeflate,
            entry.path,
          );
        }
      }
    }
    if (filter != null) {
      try {
        while (true) {
          final output = filter.processed(end: true);
          if (output == null) break;
          yield output;
        }
      } on FormatException {
        throw OfflineZipPayloadFailure(
          OfflineZipPayloadFailureKind.invalidDeflate,
          entry.path,
        );
      }
    }
  }
}
