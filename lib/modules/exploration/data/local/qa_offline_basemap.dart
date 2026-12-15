import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

import '../models/basemap_manifest.dart';

/// Verified local cartography handle. The legacy QA entry point remains for
/// debug builds; published packages use the same resource verification.
final class QaOfflineBasemap {
  const QaOfflineBasemap._(this.directory);

  final Directory directory;

  static const attribution = '© OpenMapTiles · © OpenStreetMap contributors';
  String get sourceUrl =>
      'mbtiles://${directory.uri.resolve('territory.mbtiles').toFilePath()}';
  String get glyphsUrl =>
      '${directory.uri.resolve('fonts/')}{fontstack}/{range}.pbf';

  /// Move an already verified package within its private store. The caller
  /// must not mutate files between verification and this atomic rename.
  Future<QaOfflineBasemap> commitTo(Directory target) async {
    if (await FileSystemEntity.type(target.path, followLinks: false) !=
        FileSystemEntityType.notFound) {
      throw const FormatException('Versión cartográfica ya existente.');
    }
    return QaOfflineBasemap._(await directory.rename(target.path));
  }

  static const maxBytes = BasemapManifest.maxBytes;

  static Future<QaOfflineBasemap> openInWorker(
    Directory support,
    String expected,
  ) => Isolate.run(() => open(support, expected));

  static Future<QaOfflineBasemap> open(
    Directory support,
    String expected,
  ) async {
    if (!BasemapManifest.validDigest(expected)) {
      throw const FormatException('Identidad cartográfica QA inválida.');
    }
    return openDirectory(
      Directory.fromUri(support.uri.resolve('qa-basemap-$expected/')),
      expected,
    );
  }

  static Future<QaOfflineBasemap> verifyPublished(
    Directory directory,
    String expected,
  ) => Isolate.run(() => openDirectory(directory, expected, published: true));

  static Future<QaOfflineBasemap> openDirectory(
    Directory directory,
    String expected, {
    bool published = false,
  }) async {
    if (await FileSystemEntity.type(directory.path, followLinks: false) !=
        FileSystemEntityType.directory) {
      throw const FormatException('Directorio cartográfico no disponible.');
    }
    final manifest = File.fromUri(directory.uri.resolve('manifest.json'));
    if (await FileSystemEntity.type(manifest.path, followLinks: false) !=
            FileSystemEntityType.file ||
        await manifest.length() > BasemapManifest.maxManifestBytes) {
      throw const FormatException('Manifiesto cartográfico no disponible.');
    }
    final data = BasemapManifest.parse(
      await manifest.readAsBytes(),
      expected,
      published: published,
    );
    for (final entry in data.files.entries) {
      final file = File.fromUri(directory.uri.resolve(entry.key));
      if (await FileSystemEntity.type(file.path, followLinks: false) !=
              FileSystemEntityType.file ||
          await file.length() != entry.value.bytes ||
          (await sha256.bind(file.openRead()).single).toString() !=
              entry.value.sha256) {
        throw const FormatException('Integridad cartográfica incorrecta.');
      }
    }
    return QaOfflineBasemap._(directory);
  }
}
