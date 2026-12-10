import 'dart:io';

import '../../application/catalog_media_locator.dart';

/// Private root owned by the same coordinator as the active catalog. The
/// coordinator verifies the snapshot before returning media metadata.
/// No cleanup may run while a consumer is displaying this snapshot.
final class LocalCatalogMediaLocator implements CatalogMediaLocator {
  const LocalCatalogMediaLocator(this._root);
  final Directory _root;
  static final _sha256 = RegExp(r'^[0-9a-f]{64}$');

  @override
  Uri? locate(String sha256) {
    if (sha256.length != 64 || !_sha256.hasMatch(sha256)) {
      return null;
    }
    // The installer stores objects by hash, not by the ZIP entry path.
    return _root.uri.resolve('media/objects/$sha256.webp');
  }
}
