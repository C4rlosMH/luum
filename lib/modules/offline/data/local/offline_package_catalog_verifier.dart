import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../models/offline_package_metadata.dart';
import 'offline_catalog_validator.dart';
import 'offline_package_manifest_verifier.dart';
import 'offline_webp_verifier.dart';

/// Read-only verification. Neither method authorizes installation.
final class OfflinePackageCatalogVerifier {
  const OfflinePackageCatalogVerifier();

  /// Historical structural verifier: does not decode images.
  Future<ValidatedOfflineCatalog> verify(
    File file,
    OfflinePackageMetadata metadata,
  ) => _verify(file, metadata, null, null);

  /// Adds real WebP decoding with an explicit operational budget. One entry
  /// at a time, no second ZIP decompression and no persisted output.
  Future<ValidatedOfflineCatalog> verifyWithMedia(
    File file,
    OfflinePackageMetadata metadata, {
    required OfflineMediaPolicy policy,
    Future<void> Function(String sha256, Uint8List bytes)? onProvisionalMedia,
  }) => _verify(file, metadata, policy, onProvisionalMedia);

  Future<ValidatedOfflineCatalog> _verify(
    File file,
    OfflinePackageMetadata metadata,
    OfflineMediaPolicy? policy,
    Future<void> Function(String sha256, Uint8List bytes)? onProvisionalMedia,
  ) async {
    final catalogBytes = BytesBuilder();
    final prefixes = <String, List<int>>{};
    final dimensions = <String, ({int width, int height})>{};
    final mediaBytes = BytesBuilder(copy: false);
    final entries = await const OfflinePackageManifestVerifier().verify(
      file,
      metadata,
      onEntryChunk: (path, chunk) {
        if (path == 'catalog.json') {
          catalogBytes.add(chunk);
        } else if (path.startsWith('media/')) {
          final prefix = prefixes.putIfAbsent(path, () => <int>[]);
          final remaining = 12 - prefix.length;
          if (remaining > 0) {
            prefix.addAll(chunk.take(min(remaining, chunk.length)));
          }
          if (policy != null) {
            if (chunk.length > policy.maxEncodedBytes - mediaBytes.length) {
              throw const OfflineCatalogFailure('mediaBudget');
            }
            mediaBytes.add(chunk);
          }
        }
      },
      onEntryComplete: policy == null
          ? null
          : (entry) async {
              if (entry.path.startsWith('media/')) {
                final bytes = mediaBytes.takeBytes();
                dimensions[entry.path] = await const OfflineWebpVerifier()
                    .verify(bytes, policy);
                // Bytes provisionalmente auditados; no publicar antes del retorno exitoso.
                await onProvisionalMedia?.call(entry.sha256, bytes);
              }
            },
    );
    final validated = const OfflineCatalogValidator().validate(
      catalogBytes.takeBytes(),
      metadata,
    );
    final media = entries
        .where((entry) => entry.path.startsWith('media/'))
        .toList();
    if (media.length != validated.media.length) {
      throw const OfflineCatalogFailure('mediaSet');
    }
    for (final entry in media) {
      final variant = validated.media[entry.path];
      if (variant == null ||
          variant['bytes'] != entry.bytes ||
          variant['sha256'] != entry.sha256) {
        throw const OfflineCatalogFailure('mediaIdentity');
      }
      final prefix = prefixes[entry.path];
      if (prefix == null ||
          prefix.length != 12 ||
          String.fromCharCodes(prefix.take(4)) != 'RIFF' ||
          String.fromCharCodes(prefix.skip(8)) != 'WEBP') {
        throw const OfflineCatalogFailure('mediaHeader');
      }
      if (policy != null) {
        final size = dimensions[entry.path];
        if (size == null ||
            size.width != variant['width'] ||
            size.height != variant['height']) {
          throw const OfflineCatalogFailure('mediaDimensions');
        }
      }
    }
    return validated;
  }
}
