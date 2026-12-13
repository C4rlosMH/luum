import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../../../core/persistence/catalog/catalog_database.dart';
import '../models/offline_package_metadata.dart';
import 'offline_catalog_validator.dart';
import 'offline_package_catalog_verifier.dart';
import 'offline_webp_verifier.dart';

final class OfflineInstallFailure implements Exception {
  final String stage;
  const OfflineInstallFailure(this.stage);
  @override
  String toString() => 'OfflineInstallFailure($stage)';
}

final class OfflineInstallCleanupFailure implements Exception {
  final Object original;
  final Object cleanup;
  const OfflineInstallCleanupFailure(this.original, this.cleanup);
}

/// One writer per private store, owned exclusively by the application. All
/// readers use the active head. Never pass an untrusted directory or ZIP path.
/// The caller supplies fresh trusted metadata, an exclusively owned ZIP and
/// an explicit media budget. No network, user DB or schema changes here.
final class OfflineCatalogInstaller {
  final CatalogDatabase _db;
  final Directory _root;
  bool _busy = false;
  OfflineCatalogInstaller(this._db, {required this._root});

  /// Returns true when a new snapshot is activated; false for the identical
  /// already-active package (after verifying the input and its local media).
  Future<bool> install(
    File zip,
    OfflinePackageMetadata metadata, {
    required OfflineMediaPolicy policy,
  }) async {
    if (_busy) {
      throw const OfflineInstallFailure('busy');
    }
    _busy = true;
    Directory? workspace;
    try {
      await _directory(_root, create: false);
      final work = await _root.createTemp('luum-install-');
      workspace = work;
      final staged = <String, int>{};
      final catalog = await const OfflinePackageCatalogVerifier()
          .verifyWithMedia(
            zip,
            metadata,
            policy: policy,
            onProvisionalMedia: (hash, bytes) async {
              if (staged.containsKey(hash)) {
                if (staged[hash] != bytes.length) {
                  throw const OfflineInstallFailure('mediaIdentity');
                }
                return;
              }
              final file = File.fromUri(work.uri.resolve('$hash.webp'));
              await file.writeAsBytes(bytes, flush: true);
              await _checkObject(file, hash, bytes.length);
              staged[hash] = bytes.length;
            },
          );
      final media = Directory.fromUri(_root.uri.resolve('media/'));
      await _directory(media);
      final objects = Directory.fromUri(media.uri.resolve('objects/'));
      await _directory(objects);
      final activated = await _db.transaction(() async {
        final fk = await _db.customSelect('PRAGMA foreign_keys').getSingle();
        if (fk.read<int>('foreign_keys') != 1) {
          throw const OfflineInstallFailure('foreignKeysDisabled');
        }
        final head = await _db
            .customSelect(
              'SELECT * FROM catalog_heads WHERE scope_key = ?',
              variables: [Variable<String>(metadata.scopeKey)],
            )
            .getSingleOrNull();
        final highest = head?.readNullable<String>('highest_activated_version');
        final active = head?.readNullable<String>('active_package_id');
        if (highest != null) {
          final cmp = BigInt.parse(metadata.version)
              .compareTo(BigInt.parse(highest));
          if (cmp < 0) {
            throw const OfflineInstallFailure('downgrade');
          }
          if (cmp == 0 &&
              (head!.readNullable<String>('highest_activated_package_id') !=
                      metadata.id ||
                  head.readNullable<String>('highest_activated_sha256') !=
                      metadata.sha256)) {
            throw const OfflineInstallFailure('versionConflict');
          }
        }
        final existing = await _db
            .customSelect(
              'SELECT * FROM catalog_packages WHERE package_id = ?',
              variables: [Variable<String>(metadata.id)],
            )
            .getSingleOrNull();
        if (existing != null) {
          if (existing.read<String>('scope_key') != metadata.scopeKey ||
              existing.read<String>('version') != metadata.version ||
              existing.read<String>('zip_sha256') != metadata.sha256 ||
              existing.read<int>('zip_bytes') != metadata.bytes ||
              existing.read<int>('schema_version') != metadata.schemaVersion ||
              existing.read<String>('published_at') !=
                  metadata.publishedAt.toIso8601String()) {
            throw const OfflineInstallFailure('packageConflict');
          }
          if (active != metadata.id) {
            throw const OfflineInstallFailure('inactiveExisting');
          }
          for (final item in staged.entries) {
            await _checkObject(
              File.fromUri(objects.uri.resolve('${item.key}.webp')),
              item.key,
              item.value,
            );
          }
          return false;
        }
        if (highest == metadata.version) {
          throw const OfflineInstallFailure('versionConflict');
        }
        // Promote immutable content before the SQLite head changes. A failure
        // may leave an unreferenced object, never a partially activated head.
        // The single writer invariant is required across the entire store.
        for (final item in staged.entries) {
          final hash = item.key;
          final target = File.fromUri(objects.uri.resolve('$hash.webp'));
          if (await FileSystemEntity.type(target.path, followLinks: false) ==
              FileSystemEntityType.notFound) {
            await File.fromUri(work.uri.resolve('$hash.webp'))
                .rename(target.path);
          }
          await _checkObject(target, hash, item.value);
          await _db.customStatement(
            'INSERT INTO media_objects(sha256,bytes,relative_path) VALUES (?,?,?) ON CONFLICT(sha256) DO NOTHING',
            [hash, item.value, 'media/objects/$hash.webp'],
          );
          final recorded = await _db
              .customSelect(
                'SELECT bytes,relative_path FROM media_objects WHERE sha256 = ?',
                variables: [Variable<String>(hash)],
              )
              .getSingle();
          if (recorded.read<int>('bytes') != item.value ||
              recorded.read<String>('relative_path') !=
                  'media/objects/$hash.webp') {
            throw const OfflineInstallFailure('mediaIdentity');
          }
        }
        await _db.customStatement(
          'INSERT INTO catalog_scopes(scope_key,system_id,section_id) VALUES (?,?,?) ON CONFLICT(scope_key) DO NOTHING',
          [metadata.scopeKey, metadata.systemId, metadata.sectionId],
        );
        await _insert('catalog_packages', {
          'package_id': metadata.id,
          'scope_key': metadata.scopeKey,
          'version': metadata.version,
          'schema_version': metadata.schemaVersion,
          'zip_sha256': metadata.sha256,
          'zip_bytes': metadata.bytes,
          'published_at': metadata.publishedAt.toIso8601String(),
          'installed_at': DateTime.now().toUtc().toIso8601String(),
        });
        await _project(catalog.catalog, metadata.id);
        final violations = await _db
            .customSelect('PRAGMA foreign_key_check')
            .get();
        if (violations.isNotEmpty) {
          throw const OfflineInstallFailure('foreignKeys');
        }
        await _db.customStatement(
          '''
INSERT INTO catalog_heads(scope_key,active_package_id,previous_package_id,highest_activated_version,highest_activated_package_id,highest_activated_sha256,inventory_state,last_inventory_check_at)
VALUES (?,?,?,?,?,?,'unknown',NULL)
ON CONFLICT(scope_key) DO UPDATE SET active_package_id=excluded.active_package_id,
previous_package_id=excluded.previous_package_id,highest_activated_version=excluded.highest_activated_version,
highest_activated_package_id=excluded.highest_activated_package_id,highest_activated_sha256=excluded.highest_activated_sha256,
inventory_state='unknown',last_inventory_check_at=NULL
''',
          [
            metadata.scopeKey,
            metadata.id,
            active,
            metadata.version,
            metadata.id,
            metadata.sha256,
          ],
        );
        return true;
      });
      if (activated) _db.markTablesUpdated(_db.allTables);
      // Failure to remove staging after commit is reported separately. The
      // activation itself has already succeeded; do not suggest retry/rollback.
      try {
        await work.delete(recursive: true);
      } on FileSystemException {
        workspace = null;
        throw const OfflineInstallFailure('committedCleanupPending');
      }
      workspace = null;
      return activated;
    } catch (error, stack) {
      if (workspace != null) {
        try {
          await workspace.delete(recursive: true);
        } catch (cleanup) {
          Error.throwWithStackTrace(
            OfflineInstallCleanupFailure(error, cleanup),
            stack,
          );
        }
      }
      rethrow;
    } finally {
      _busy = false;
    }
  }

  /// Startup diagnostic, not a publication check. False means no active head.
  /// Must run before serving the snapshot; the private store must have one
  /// coordinator, including readers, installers and maintenance operations.
  Future<bool> checkActive(String scopeKey) async {
    if (_busy) {
      throw const OfflineInstallFailure('busy');
    }
    _busy = true;
    try {
      return await _db.transaction(() async {
        final head = await _head(scopeKey);
        final active = head?.readNullable<String>('active_package_id');
        if (active == null) {
          return false;
        }
        await _checkSnapshot(scopeKey, active);
        return true;
      });
    } finally {
      _busy = false;
    }
  }

  /// Explicit local rollback to the previous verified snapshot only.
  /// Does not imply remote publication. Never lower the high-water mark.
  /// No automatic rollback and no deletion of files or package rows.
  Future<void> rollback(
    String scopeKey, {
    required String expectedActiveId,
  }) async {
    if (_busy) {
      throw const OfflineInstallFailure('busy');
    }
    _busy = true;
    try {
      await _db.transaction(() async {
        final head = await _head(scopeKey);
        final active = head?.readNullable<String>('active_package_id');
        final previous = head?.readNullable<String>('previous_package_id');
        if (active == null || active != expectedActiveId) {
          throw const OfflineInstallFailure('staleHead');
        }
        if (previous == null) {
          throw const OfflineInstallFailure('noPrevious');
        }
        final previousVersion = await _checkSnapshot(scopeKey, previous);
        final activeRow = await _db
            .customSelect(
              'SELECT version FROM catalog_packages WHERE scope_key = ? AND package_id = ?',
              variables: [Variable<String>(scopeKey), Variable<String>(active)],
            )
            .getSingle();
        if (BigInt.parse(previousVersion) >=
            BigInt.parse(activeRow.read<String>('version'))) {
          throw const OfflineInstallFailure('rollbackVersion');
        }
        await _db.customStatement(
          "UPDATE catalog_heads SET active_package_id = ?, previous_package_id = NULL, "
          "inventory_state = 'unknown', last_inventory_check_at = NULL WHERE scope_key = ?",
          [previous, scopeKey],
        );
      });
      _db.markTablesUpdated(_db.allTables);
    } finally {
      _busy = false;
    }
  }

  /// Explicit local restoration after rollback. The caller must confirm both
  /// identities. This is not a remote publication check or a media repair.
  Future<void> restoreHighest(
    String scopeKey, {
    required String expectedActiveId,
    required String expectedHighestId,
  }) async {
    if (_busy) {
      throw const OfflineInstallFailure('busy');
    }
    _busy = true;
    try {
      await _db.transaction(() async {
        final head = await _head(scopeKey);
        final active = head?.readNullable<String>('active_package_id');
        final highest = head?.readNullable<String>(
          'highest_activated_package_id',
        );
        if (head == null ||
            active == null ||
            active != expectedActiveId ||
            highest == null ||
            highest != expectedHighestId) {
          throw const OfflineInstallFailure('staleHead');
        }
        if (active == highest) {
          throw const OfflineInstallFailure('alreadyHighest');
        }
        final currentVersion = await _checkSnapshot(scopeKey, active);
        final targetVersion = await _checkSnapshot(scopeKey, highest);
        final target = await _db
            .customSelect(
              'SELECT zip_sha256 FROM catalog_packages WHERE scope_key = ? AND package_id = ?',
              variables: [
                Variable<String>(scopeKey),
                Variable<String>(highest),
              ],
            )
            .getSingle();
        if (targetVersion !=
                head.readNullable<String>('highest_activated_version') ||
            target.read<String>('zip_sha256') !=
                head.readNullable<String>('highest_activated_sha256') ||
            BigInt.parse(targetVersion) <= BigInt.parse(currentVersion)) {
          throw const OfflineInstallFailure('restoreIdentity');
        }
        await _db.customStatement(
          "UPDATE catalog_heads SET active_package_id = ?, previous_package_id = ?, "
          "inventory_state = 'unknown', last_inventory_check_at = NULL WHERE scope_key = ?",
          [highest, active, scopeKey],
        );
      });
      _db.markTablesUpdated(_db.allTables);
    } finally {
      _busy = false;
    }
  }

  Future<QueryRow?> _head(String scopeKey) => _db
      .customSelect(
        'SELECT * FROM catalog_heads WHERE scope_key = ?',
        variables: [Variable<String>(scopeKey)],
      )
      .getSingleOrNull();

  // Validate local references and media availability. The original catalog
  // JSON is not retained; this does not re-authenticate all projected rows.
  Future<String> _checkSnapshot(String scopeKey, String packageId) async {
    final fk = await _db.customSelect('PRAGMA foreign_keys').getSingle();
    if (fk.read<int>('foreign_keys') != 1 ||
        (await _db.customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
      throw const OfflineInstallFailure('foreignKeys');
    }
    final package = await _db
        .customSelect(
          'SELECT p.version FROM catalog_packages p JOIN catalog_scopes s '
          'ON s.scope_key = p.scope_key JOIN systems r ON r.package_id = p.package_id '
          'AND r.id = s.system_id WHERE p.scope_key = ? AND p.package_id = ?',
          variables: [Variable<String>(scopeKey), Variable<String>(packageId)],
        )
        .getSingleOrNull();
    if (package == null) {
      throw const OfflineInstallFailure('snapshotMissing');
    }
    await _directory(_root, create: false);
    final media = await _db
        .customSelect(
          'SELECT DISTINCT v.sha256, v.bytes FROM image_variants v WHERE v.package_id = ?',
          variables: [Variable<String>(packageId)],
        )
        .get();
    if (media.isNotEmpty) {
      final dir = Directory.fromUri(_root.uri.resolve('media/'));
      await _directory(dir, create: false);
      final objects = Directory.fromUri(dir.uri.resolve('objects/'));
      await _directory(objects, create: false);
      for (final row in media) {
        final hash = row.read<String>('sha256');
        if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hash)) {
          throw const OfflineInstallFailure('mediaIdentity');
        }
        await _checkObject(
          File.fromUri(objects.uri.resolve('$hash.webp')),
          hash,
          row.read<int>('bytes'),
        );
      }
    }
    return package.read<String>('version');
  }

  Future<void> _directory(Directory directory, {bool create = true}) async {
    var type = await FileSystemEntity.type(directory.path, followLinks: false);
    if (type == FileSystemEntityType.notFound && create) {
      await directory.create();
      type = await FileSystemEntity.type(directory.path, followLinks: false);
    }
    if (type != FileSystemEntityType.directory) {
      throw const OfflineInstallFailure('directory');
    }
  }

  Future<void> _checkObject(File file, String hash, int bytes) async {
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        await file.length() != bytes) {
      throw const OfflineInstallFailure('mediaObject');
    }
    var count = 0;
    Stream<List<int>> bounded() async* {
      await for (final chunk in file.openRead()) {
        count += chunk.length;
        if (count > bytes) {
          throw const OfflineInstallFailure('mediaObject');
        }
        yield chunk;
      }
    }

    final digest = await sha256.bind(bounded()).single;
    if (count != bytes || digest.toString() != hash) {
      throw const OfflineInstallFailure('mediaObject');
    }
  }

  // Names come exclusively from code below; values are bound parameters.
  Future<void> _insert(
    String table,
    Map<String, Object?> row,
  ) => _db.customStatement(
    'INSERT INTO $table (${row.keys.join(',')}) VALUES (${List.filled(row.length, '?').join(',')})',
    row.values.map((v) => v is bool ? (v ? 1 : 0) : v).toList(),
  );

  Future<void> _project(CatalogRow root, String package) async {
    Iterable<CatalogRow> rows(String key) =>
        (root[key] as List<Object?>).cast<CatalogRow>();
    Future<void> copy(
      String table,
      CatalogRow row,
      String fields, {
      Map<String, Object?> extra = const {},
    }) async {
      final values = <String, Object?>{'package_id': package};
      for (final field in fields.split(' ')) {
        final parts = field.split(':');
        values[parts.last] = row[parts.first];
      }
      values.addAll(extra);
      await _insert(table, values);
    }

    await copy(
      'systems',
      root['system'] as CatalogRow,
      'id slug name phase active',
    );
    for (final row in rows('states')) {
      await copy('states', row, 'id code name');
    }
    for (final row in rows('municipalities')) {
      await copy(
        'municipalities',
        row,
        'id stateId:state_id code stateCode:state_code name',
      );
    }
    for (final row in rows('sections')) {
      await copy(
        'sections',
        row,
        'id systemId:system_id systemSlug:system_slug code name publication operation',
        extra: {'geometry_json': jsonEncode(row['geometry'])},
      );
    }
    for (final row in rows('stations')) {
      await copy(
        'stations',
        row,
        'id municipalityId:municipality_id slug name referenceType:reference_type operatingType:operating_type verification publication longitude latitude pointRole:point_role',
      );
    }
    for (final row in rows('relations')) {
      await copy(
        'section_stations',
        row,
        'sectionId:section_id stationId:station_id editorialOrder:editorial_order relation verification',
      );
    }
    // Topological insertion, linear in categories. No recursive stack.
    final children = <String?, List<CatalogRow>>{};
    for (final row in rows('categories')) {
      children.putIfAbsent(row['parentId'] as String?, () => []).add(row);
    }
    final pending = [...?children[null]];
    for (var i = 0; i < pending.length; i++) {
      final row = pending[i];
      await copy(
        'categories',
        row,
        'id parentId:parent_id slug name order:sort_order active',
      );
      pending.addAll(children[row['id']] ?? const <CatalogRow>[]);
    }
    final poiIds = <String, Object?>{};
    for (final row in rows('pois')) {
      poiIds[row['slug'] as String] = row['id'];
      await copy(
        'pois',
        row,
        'id municipalityId:municipality_id slug name categoryId:category_id locationType:location_type accessType:access_type accessStatus:access_status verification publication priority longitude latitude',
      );
    }
    for (final row in rows('distances')) {
      await copy(
        'poi_station_distances',
        row,
        'stationId:station_id stationName:station_name directMeters:direct_meters verification meaning recommended',
        extra: {'poi_id': poiIds[row['poiSlug']]},
      );
    }
    for (final row in rows('sources')) {
      await copy(
        'poi_sources',
        row,
        'id:source_id title organization url license consultedOn:consulted_on reference scope',
        extra: {'poi_id': poiIds[row['poiSlug']]},
      );
    }
    if (root.containsKey('translations')) {
      for (final row in rows('translations')) {
        await copy(
          'poi_translations',
          row,
          'poiId:poi_id language name description relevance recommendations visitInfo:visit_info',
        );
      }
    }
    for (final row in rows('images')) {
      await copy(
        'poi_images',
        row,
        'id sourceId:source_id sourceUrl:source_url author license licenseUrl:license_url attribution order:sort_order cover review',
        extra: {'poi_id': poiIds[row['poiSlug']]},
      );
      for (final variant
          in (row['variants'] as List<Object?>).cast<CatalogRow>()) {
        await copy(
          'image_variants',
          variant,
          'kind uri mime width height bytes sha256 changes',
          extra: {'image_id': row['id']},
        );
      }
    }
  }
}
