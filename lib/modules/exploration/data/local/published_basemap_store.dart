import 'dart:io';
import 'dart:typed_data';

import '../../../../core/network/binary_cancellation.dart';
import '../models/basemap_manifest.dart';
import 'qa_offline_basemap.dart';

typedef InstalledBasemap = ({
  int version,
  String identity,
  QaOfflineBasemap map,
});
typedef BasemapProgress = void Function(int received, int total);
typedef BasemapResourceDownload = Future<void> Function(
  ({int bytes, String sha256}) resource,
  Future<void> Function(Stream<Uint8List>) consume,
);

/// Immutable versions. Directory rename is the commit point; incomplete
/// downloads are invisible to readers. No deletion of a mounted native map.
final class PublishedBasemapStore {
  PublishedBasemapStore(Directory support)
    : root = Directory.fromUri(
        support.uri.resolve('basemaps-v1/tren-maya-normal/'),
      );
  final Directory root;
  static final _name = RegExp(r'^installed-([1-9][0-9]*)-([a-f0-9]{64})$');
  bool _installing = false;

  Future<({int version, String identity, Directory directory})?>
  _latest() async {
    if (!await root.exists()) return null;
    ({int version, String identity, Directory directory})? latest;
    final versions = <int>{};
    await for (final entry in root.list(followLinks: false)) {
      final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
      final match = _name.firstMatch(name);
      if (match == null || match.end != name.length) continue;
      final version = int.tryParse(match.group(1)!);
      if (entry is! Directory ||
          version == null ||
          version > 9007199254740991 ||
          !versions.add(version)) {
        throw const FormatException('Historial cartográfico inválido.');
      }
      if (latest == null || version > latest.version) {
        latest = (
          version: version,
          identity: match.group(2)!,
          directory: entry,
        );
      }
    }
    return latest;
  }

  Future<InstalledBasemap?> read() async {
    final latest = await _latest();
    if (latest == null) return null;
    final map = await QaOfflineBasemap.verifyPublished(
      latest.directory,
      latest.identity,
    );
    return (version: latest.version, identity: latest.identity, map: map);
  }

  Future<InstalledBasemap> install(
    BasemapOffer offer,
    BasemapResourceDownload download,
    BinaryCancellation cancellation,
    BasemapProgress progress,
  ) async {
    if (_installing) throw StateError('Instalación cartográfica en curso.');
    _installing = true;
    Directory? staging;
    try {
      cancellation.throwIfCancelled();
      final latest = await _latest();
      final identity = offer.manifest.identity;
      if (latest != null) {
        if (offer.version < latest.version ||
            (offer.version == latest.version && identity != latest.identity)) {
          throw const FormatException('Versión cartográfica incompatible.');
        }
        if (offer.version == latest.version) {
          final current = await read();
          cancellation.throwIfCancelled();
          return current!;
        }
      }
      await root.create(recursive: true);
      // Orphans from interrupted installs are never activated. Only this store
      // owns the staging namespace, and operations are serialized in-process.
      await for (final entry in root.list(followLinks: false)) {
        final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
        if (entry is Directory && name.startsWith('.pending-')) {
          await entry.delete(recursive: true);
        }
      }
      final pending = await root.createTemp('.pending-');
      staging = pending;
      var received = 0;
      for (final entry in offer.manifest.files.entries) {
        cancellation.throwIfCancelled();
        final file = File.fromUri(pending.uri.resolve(entry.key));
        await file.parent.create(recursive: true);
        await download(entry.value, (body) async {
          final output = await file.open(mode: FileMode.write);
          try {
            await for (final chunk in body) {
              cancellation.throwIfCancelled();
              await output.writeFrom(chunk);
              received += chunk.length;
              progress(received, offer.manifest.bytes);
            }
            await output.flush();
          } finally {
            await output.close();
          }
        });
      }
      await File.fromUri(pending.uri.resolve('manifest.json'))
          .writeAsBytes(offer.raw, flush: true);
      final verified = await QaOfflineBasemap.verifyPublished(
        pending,
        identity,
      );
      cancellation.throwIfCancelled();
      final target = Directory.fromUri(
        root.uri.resolve('installed-${offer.version}-$identity/'),
      );
      if (await FileSystemEntity.type(target.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        throw const FormatException('Versión cartográfica ya existente.');
      }
      cancellation.throwIfCancelled();
      final map = await verified.commitTo(target);
      staging = null;
      // Renaming does not change the verified bytes. The map opens the new path.
      return (version: offer.version, identity: identity, map: map);
    } finally {
      try {
        if (staging != null && await staging.exists()) {
          await staging.delete(recursive: true);
        }
      } finally {
        _installing = false;
      }
    }
  }
}
