import 'dart:io';
import 'dart:typed_data';

/// Failure of the structural preflight, not of decompression or hashing.
enum OfflineZipFailureKind {
  structure,
  unsupported,
  limits,
  path,
  duplicate,
  missing,
}

final class OfflineZipFailure implements Exception {
  final OfflineZipFailureKind kind;
  const OfflineZipFailure(this.kind);

  @override
  String toString() => 'OfflineZipFailure(${kind.name})';
}

/// A declared entry, not a verified decompressed payload.
final class OfflineZipEntry {
  final String path;
  final int method;
  final int compressedBytes;
  final int bytes;
  final int crc32;
  final int dataOffset;

  const OfflineZipEntry({
    required this.path,
    required this.method,
    required this.compressedBytes,
    required this.bytes,
    required this.crc32,
    required this.dataOffset,
  });
}

/// Strict preflight for the classic ZIP profile emitted by Aura beh v1.
/// Caller must own the private file exclusively and verify SHA-256 separately.
/// Never inflates payloads, extracts paths or modifies the input.
final class OfflineZipInspector {
  static const maxArchiveBytes = 256 * 1024 * 1024;
  static const maxEntryBytes = 64 * 1024 * 1024;
  static const maxEntries = 4096;
  // Additional defensive profile limit, not a backend contract field.
  static const maxPathBytes = 4096;
  static final _mediaPath = RegExp(
    r'^media/[a-z0-9][a-z0-9/_-]*/[0-9a-f]{64}/(portada|miniatura)\.webp$',
  );

  const OfflineZipInspector();

  Future<List<OfflineZipEntry>> inspect(File file) async {
    _require(
      await FileSystemEntity.type(file.path, followLinks: false) ==
          FileSystemEntityType.file,
      OfflineZipFailureKind.structure,
    );
    final input = await file.open();
    try {
      final length = await input.length();
      _require(length <= maxArchiveBytes, OfflineZipFailureKind.limits);
      _require(length >= 22, OfflineZipFailureKind.structure);
      final end = await _read(input, length - 22, 22, length);
      _require(_u32(end, 0) == 0x06054b50, OfflineZipFailureKind.structure);
      _require(
        _u16(end, 4) == 0 && _u16(end, 6) == 0 && _u16(end, 20) == 0,
        OfflineZipFailureKind.unsupported,
      );
      final count = _u16(end, 10);
      _require(count <= maxEntries, OfflineZipFailureKind.limits);
      _require(
        count >= 2 && _u16(end, 8) == count,
        OfflineZipFailureKind.structure,
      );
      final centralSize = _u32(end, 12);
      final centralOffset = _u32(end, 16);
      final centralEnd = length - 22;
      _require(
        centralOffset + centralSize == centralEnd && centralSize >= count * 46,
        OfflineZipFailureKind.structure,
      );
      var cursor = centralOffset;
      var total = 0;
      final paths = <String>{};
      final ranges = <(int, int)>[];
      final entries = <OfflineZipEntry>[];
      for (var i = 0; i < count; i++) {
        final c = await _read(input, cursor, 46, centralEnd);
        _require(_u32(c, 0) == 0x02014b50, OfflineZipFailureKind.structure);
        final needed = _u16(c, 6);
        final flags = _u16(c, 8);
        final method = _u16(c, 10);
        final crc = _u32(c, 16);
        final compressed = _u32(c, 20);
        final bytes = _u32(c, 24);
        final nameLength = _u16(c, 28);
        final external = _u32(c, 38);
        final localOffset = _u32(c, 42);
        final unixType = (external >> 16) & 0xf000;
        _require(
          needed >= 10 &&
              needed <= 20 &&
              (flags == 0 || flags == 0x800) &&
              (method == 0 || method == 8) &&
              _u16(c, 30) == 0 &&
              _u16(c, 32) == 0 &&
              _u16(c, 34) == 0 &&
              (external & 0x18) == 0 &&
              (unixType == 0 || unixType == 0x8000),
          OfflineZipFailureKind.unsupported,
        );
        _require(
          bytes > 0 &&
              bytes <= maxEntryBytes &&
              compressed > 0 &&
              compressed <= maxArchiveBytes,
          OfflineZipFailureKind.limits,
        );
        total += bytes;
        _require(total <= maxArchiveBytes, OfflineZipFailureKind.limits);
        _require(
          method != 0 || compressed == bytes,
          OfflineZipFailureKind.structure,
        );
        _require(
          nameLength > 0 && nameLength <= maxPathBytes,
          OfflineZipFailureKind.path,
        );
        final name = await _read(input, cursor + 46, nameLength, centralEnd);
        final path = String.fromCharCodes(
          List<int>.generate(nameLength, name.getUint8),
        );
        _require(
          path == 'catalog.json' ||
              path == 'manifest.json' ||
              (!path.contains('//') &&
                  _mediaPath.firstMatch(path)?.end == path.length),
          OfflineZipFailureKind.path,
        );
        _require(paths.add(path), OfflineZipFailureKind.duplicate);
        cursor += 46 + nameLength;

        final local = await _read(input, localOffset, 30, centralOffset);
        _require(
          _u32(local, 0) == 0x04034b50 &&
              _u16(local, 4) == needed &&
              _u16(local, 6) == flags &&
              _u16(local, 8) == method &&
              _u16(local, 10) == _u16(c, 12) &&
              _u16(local, 12) == _u16(c, 14) &&
              _u32(local, 14) == crc &&
              _u32(local, 18) == compressed &&
              _u32(local, 22) == bytes &&
              _u16(local, 26) == nameLength &&
              _u16(local, 28) == 0,
          OfflineZipFailureKind.structure,
        );
        final localName = await _read(
          input,
          localOffset + 30,
          nameLength,
          centralOffset,
        );
        for (var j = 0; j < nameLength; j++) {
          _require(
            localName.getUint8(j) == name.getUint8(j),
            OfflineZipFailureKind.structure,
          );
        }
        final dataOffset = localOffset + 30 + nameLength;
        final dataEnd = dataOffset + compressed;
        _require(dataEnd <= centralOffset, OfflineZipFailureKind.structure);
        ranges.add((localOffset, dataEnd));
        entries.add(
          OfflineZipEntry(
            path: path,
            method: method,
            compressedBytes: compressed,
            bytes: bytes,
            crc32: crc,
            dataOffset: dataOffset,
          ),
        );
      }
      _require(cursor == centralEnd, OfflineZipFailureKind.structure);
      _require(
        paths.contains('catalog.json') && paths.contains('manifest.json'),
        OfflineZipFailureKind.missing,
      );
      // Reject overlaps, gaps, hidden local records and prepended bytes.
      ranges.sort((a, b) => a.$1.compareTo(b.$1));
      var next = 0;
      for (final range in ranges) {
        _require(range.$1 == next, OfflineZipFailureKind.structure);
        next = range.$2;
      }
      _require(
        next == centralOffset && await input.length() == length,
        OfflineZipFailureKind.structure,
      );
      return List<OfflineZipEntry>.unmodifiable(entries);
    } finally {
      await input.close();
    }
  }

  static Future<ByteData> _read(
    RandomAccessFile input,
    int offset,
    int size,
    int limit,
  ) async {
    _require(
      offset >= 0 && size >= 0 && offset + size <= limit,
      OfflineZipFailureKind.structure,
    );
    await input.setPosition(offset);
    final data = await input.read(size);
    _require(data.length == size, OfflineZipFailureKind.structure);
    return ByteData.sublistView(data);
  }

  static int _u16(ByteData data, int offset) =>
      data.getUint16(offset, Endian.little);
  static int _u32(ByteData data, int offset) =>
      data.getUint32(offset, Endian.little);
  static void _require(bool condition, OfflineZipFailureKind kind) {
    if (!condition) {
      throw OfflineZipFailure(kind);
    }
  }
}
