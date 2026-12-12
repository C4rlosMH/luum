import 'package:drift/drift.dart' show Variable;

import '../../../../core/persistence/catalog/catalog_database.dart'
    show CatalogDatabase;
import '../../domain/entities/offline_catalog_status.dart';

/// Called only by the coordinator after its local integrity check, under the
/// same exclusive operation. This reader does not perform verification itself.
final class OfflineCatalogStatusReader {
  const OfflineCatalogStatusReader(this._db);
  final CatalogDatabase _db;

  Future<OfflineCatalogStatus> readChecked(String scopeKey) async {
    final row = await _db
        .customSelect(
          'SELECT p.package_id, p.version, p.zip_bytes, h.highest_activated_version, '
          'previous.version AS previous_version, r.name AS system_name, '
          's.section_id, t.name AS section_name, '
          '(SELECT COUNT(*) FROM pois WHERE package_id = p.package_id) AS place_count, '
          '(SELECT COUNT(*) FROM stations WHERE package_id = p.package_id) AS station_count, '
          '(SELECT COUNT(DISTINCT sha256) FROM image_variants WHERE package_id = p.package_id) AS media_count '
          'FROM catalog_heads h JOIN catalog_scopes s ON s.scope_key = h.scope_key '
          'JOIN catalog_packages p ON p.scope_key = h.scope_key AND p.package_id = h.active_package_id '
          'JOIN systems r ON r.package_id = p.package_id AND r.id = s.system_id '
          'LEFT JOIN sections t ON t.package_id = p.package_id AND t.id = s.section_id '
          'LEFT JOIN catalog_packages previous ON previous.scope_key = h.scope_key '
          'AND previous.package_id = h.previous_package_id '
          'WHERE h.scope_key = ?',
          variables: [Variable<String>(scopeKey)],
        )
        .getSingleOrNull();
    if (row == null) {
      throw StateError('Verified snapshot missing');
    }
    final section = row.readNullable<String>('section_name');
    if (row.readNullable<String>('section_id') != null && section == null) {
      throw StateError('Snapshot section missing');
    }
    return OfflineCatalogStatus(
      packageId: row.read<String>('package_id'),
      systemName: row.read<String>('system_name'),
      sectionName: section,
      version: row.read<String>('version'),
      previousVersion: row.readNullable<String>('previous_version'),
      highestVersion: row.read<String>('highest_activated_version'),
      zipBytes: row.read<int>('zip_bytes'),
      placeCount: row.read<int>('place_count'),
      stationCount: row.read<int>('station_count'),
      mediaCount: row.read<int>('media_count'),
    );
  }
}
