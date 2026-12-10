import 'dart:typed_data';
import 'dart:ui' as ui;

import 'offline_catalog_validator.dart';

/// Explicit, caller-selected operational budget. Not a server contract.
/// No default production limits are assumed by the package verifier.
final class OfflineMediaPolicy {
  final int maxEncodedBytes;
  final int maxPixels;

  OfflineMediaPolicy({required this.maxEncodedBytes, required this.maxPixels}) {
    if (maxEncodedBytes < 1 || maxEncodedBytes > 67108864 || maxPixels < 1) {
      throw ArgumentError('Invalid media budget');
    }
  }
}

/// Validates the RIFF envelope and exercises Flutter's image decoder.
/// This is not a standalone WebP bitstream conformance checker.
final class OfflineWebpVerifier {
  const OfflineWebpVerifier();

  Future<({int width, int height})> verify(
    Uint8List bytes,
    OfflineMediaPolicy policy,
  ) async {
    if (bytes.length > policy.maxEncodedBytes) {
      throw const OfflineCatalogFailure('mediaBudget');
    }
    _checkEnvelope(bytes);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? image;
    try {
      final decoded = await ui.ImageDescriptor.encoded(buffer);
      descriptor = decoded;
      final width = decoded.width;
      final height = decoded.height;
      if (width < 1 || height < 1 || width > policy.maxPixels ~/ height) {
        throw const OfflineCatalogFailure('mediaBudget');
      }
      final decoder = await decoded.instantiateCodec();
      codec = decoder;
      if (decoder.frameCount != 1) {
        throw const OfflineCatalogFailure('mediaAnimation');
      }
      final frame = await decoder.getNextFrame();
      image = frame.image;
      if (image.width != width || image.height != height) {
        throw const OfflineCatalogFailure('mediaDimensions');
      }
      return (width: width, height: height);
    } on OfflineCatalogFailure {
      rethrow;
    } on Exception {
      throw const OfflineCatalogFailure('mediaDecode');
    } finally {
      image?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }

  void _checkEnvelope(Uint8List bytes) {
    String tag(int offset) =>
        String.fromCharCodes(bytes.sublist(offset, offset + 4));
    if (bytes.length < 20 || tag(0) != 'RIFF' || tag(8) != 'WEBP') {
      throw const OfflineCatalogFailure('mediaHeader');
    }
    final data = ByteData.sublistView(bytes);
    if (data.getUint32(4, Endian.little) != bytes.length - 8) {
      throw const OfflineCatalogFailure('mediaRiffLength');
    }
    var offset = 12;
    var imageChunks = 0;
    var extended = false;
    while (offset < bytes.length) {
      if (bytes.length - offset < 8) {
        throw const OfflineCatalogFailure('mediaChunk');
      }
      final kind = tag(offset);
      final size = data.getUint32(offset + 4, Endian.little);
      final start = offset + 8;
      if (size > bytes.length - start) {
        throw const OfflineCatalogFailure('mediaChunk');
      }
      final end = start + size;
      if (size.isOdd && (end >= bytes.length || bytes[end] != 0)) {
        throw const OfflineCatalogFailure('mediaChunk');
      }
      if (kind == 'ANIM' || kind == 'ANMF') {
        throw const OfflineCatalogFailure('mediaAnimation');
      }
      if (kind == 'VP8X') {
        if (extended || offset != 12 || size != 10) {
          throw const OfflineCatalogFailure('mediaChunk');
        }
        extended = true;
        if ((bytes[start] & 0x02) != 0) {
          throw const OfflineCatalogFailure('mediaAnimation');
        }
      }
      if (kind == 'VP8 ' || kind == 'VP8L') {
        imageChunks++;
        if (imageChunks != 1 || size == 0) {
          throw const OfflineCatalogFailure('mediaChunk');
        }
        // Basic bitstream signatures before involving the platform decoder.
        if (kind == 'VP8L' && (size < 5 || bytes[start] != 0x2f)) {
          throw const OfflineCatalogFailure('mediaDecode');
        }
        if (kind == 'VP8 ' &&
            (size < 10 ||
                (bytes[start] & 1) != 0 ||
                bytes[start + 3] != 0x9d ||
                bytes[start + 4] != 0x01 ||
                bytes[start + 5] != 0x2a)) {
          throw const OfflineCatalogFailure('mediaDecode');
        }
      }
      offset = end + (size.isOdd ? 1 : 0);
    }
    if (imageChunks != 1 || offset != bytes.length) {
      throw const OfflineCatalogFailure('mediaChunk');
    }
  }
}
