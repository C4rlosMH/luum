import '../../offline/application/catalog_exploration_coordinator.dart';

/// Transitional read port using the existing immutable catalog projections.
/// The session is pinned to one scope and snapshot; never silently switches.
abstract interface class CatalogBrowseRepository {
  Future<CatalogHome> home({
    required String query,
    String? categoryId,
    String? municipalityId,
    required int limit,
    required int offset,
  });
  Future<CatalogDetail?> detail(String poiId);
}
