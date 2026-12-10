import '../../../core/geography/geo_bounds.dart';
import '../../offline/application/catalog_exploration_coordinator.dart';

/// Read port for settled map windows; no camera or Flutter dependencies.
abstract interface class CatalogMapRepository {
  Future<CatalogViewport> viewport(
    GeoBounds bounds, {
    String? categoryId,
    String? municipalityId,
  });
}
