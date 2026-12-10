import 'package:drift/drift.dart';

import '../../../../core/persistence/catalog/catalog_database.dart';

/// A place reference, not an access point or a route recommendation.
final class ActivePlace {
  final String id;
  final String slug;
  final String name;
  final String municipalityId;
  final String? categoryId;
  final String accessStatus;
  final double longitude;
  final double latitude;

  const ActivePlace({
    required this.id,
    required this.slug,
    required this.name,
    required this.municipalityId,
    required this.categoryId,
    required this.accessStatus,
    required this.longitude,
    required this.latitude,
  });
}

final class ActivePlacesPage {
  final String packageId;
  final String version;
  final List<ActivePlace> places;
  ActivePlacesPage({
    required this.packageId,
    required this.version,
    required List<ActivePlace> places,
  }) : places = List.unmodifiable(places);
}

/// Local source for M03. The caller coordinates availability checks before
/// serving data. This source does not check publication or repair snapshots.
final class ActiveCatalogReader {
  final CatalogDatabase _db;
  const ActiveCatalogReader(this._db);

  /// null = no active catalog; empty page = active catalog with no matching rows.
  /// Use packageId to detect snapshot changes between pagination calls.
  Future<ActivePlacesPage?> places(
    String scopeKey, {
    int limit = 50,
    int offset = 0,
  }) async {
    RangeError.checkValueInInterval(limit, 1, 100, 'limit');
    RangeError.checkValueInInterval(offset, 0, 2147483647, 'offset');
    return _db.transaction(() async {
      final head = await _db
          .customSelect(
            'SELECT p.package_id, p.version FROM catalog_heads h JOIN catalog_packages p '
            'ON p.scope_key = h.scope_key AND p.package_id = h.active_package_id '
            'WHERE h.scope_key = ?',
            variables: [Variable<String>(scopeKey)],
          )
          .getSingleOrNull();
      if (head == null) {
        return null;
      }
      final id = head.read<String>('package_id');
      final rows = await _db
          .customSelect(
            'SELECT id, slug, name, municipality_id, category_id, access_status, longitude, latitude '
            'FROM pois WHERE package_id = ? AND publication = ? '
            'ORDER BY name COLLATE NOCASE, id LIMIT ? OFFSET ?',
            variables: [
              Variable<String>(id),
              const Variable<String>('publicado'),
              Variable<int>(limit),
              Variable<int>(offset),
            ],
          )
          .get();
      return ActivePlacesPage(
        packageId: id,
        version: head.read<String>('version'),
        places: rows
            .map(
              (row) => ActivePlace(
                id: row.read<String>('id'),
                slug: row.read<String>('slug'),
                name: row.read<String>('name'),
                municipalityId: row.read<String>('municipality_id'),
                categoryId: row.readNullable<String>('category_id'),
                accessStatus: row.read<String>('access_status'),
                longitude: row.read<double>('longitude'),
                latitude: row.read<double>('latitude'),
              ),
            )
            .toList(),
      );
    });
  }
}
