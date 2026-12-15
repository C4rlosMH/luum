import '../../../../core/geography/geo_bounds.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../../../offline/data/local/active_catalog_reader.dart'
    show ActiveSnapshotChanged;
import '../../application/catalog_reload.dart';
import 'local_catalog_browse_repository.dart';
import 'local_catalog_map_repository.dart';

/// Reopens the current scope, never silently switches to a different territory.
/// A change between the two coordinated reads invalidates the entire result.
final class LocalCatalogReload {
  const LocalCatalogReload(
    this._coordinator, {
    required this.scopeKey,
    required this.sectionId,
    this.editorialLanguage,
  });
  final CatalogExplorationCoordinator _coordinator;
  final String scopeKey;
  final String? sectionId;
  final String Function()? editorialLanguage;

  Future<CatalogReload?> read(GeoBounds? bounds) async {
    final home = await _coordinator.home(scopeKey);
    if (home == null) {
      return null;
    }
    final packageId = home.places.packageId;
    final map = LocalCatalogMapRepository(
      _coordinator,
      scopeKey: scopeKey,
      packageId: packageId,
      sectionId: sectionId,
    );
    final viewport = bounds == null ? null : await map.viewport(bounds);
    // Recheck the head after reading both projections. No write is performed.
    final status = await _coordinator.checkStatus(scopeKey);
    if (status?.packageId != packageId) {
      throw ActiveSnapshotChanged(packageId, status?.packageId);
    }
    return (
      home: home,
      viewport: viewport,
      repository: LocalCatalogBrowseRepository(
        _coordinator,
        scopeKey: scopeKey,
        packageId: packageId,
        editorialLanguage: editorialLanguage,
      ),
      mapRepository: map,
    );
  }
}
