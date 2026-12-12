import '../../../../core/geography/geo_bounds.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../../application/catalog_map_repository.dart';

/// One explicitly selected scope and snapshot. Never chooses a new scope.
final class LocalCatalogMapRepository implements CatalogMapRepository {
  const LocalCatalogMapRepository(
    this._coordinator, {
    required this.scopeKey,
    required this.packageId,
    required this.sectionId,
  });
  final CatalogExplorationCoordinator _coordinator;
  final String scopeKey, packageId;
  final String? sectionId;

  @override
  Future<CatalogViewport> viewport(
    GeoBounds bounds, {
    String? categoryId,
    String? municipalityId,
  }) async {
    final result = await _coordinator.viewport(
      scopeKey,
      sectionId: sectionId,
      bounds: bounds,
      expectedPackageId: packageId,
      categoryId: categoryId,
      municipalityId: municipalityId,
    );
    if (result == null) {
      throw StateError('Pinned catalog not available');
    }
    return result;
  }
}
