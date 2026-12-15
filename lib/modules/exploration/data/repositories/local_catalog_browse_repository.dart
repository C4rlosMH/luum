import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../../application/catalog_browse_repository.dart';

/// Reuses the existing coordinator; no duplicate SQL or media verification.
final class LocalCatalogBrowseRepository implements CatalogBrowseRepository {
  const LocalCatalogBrowseRepository(
    this._coordinator, {
    required this.scopeKey,
    required this.packageId,
    this.editorialLanguage,
  });
  final CatalogExplorationCoordinator _coordinator;
  final String scopeKey;
  final String packageId;
  final String Function()? editorialLanguage;

  @override
  Future<CatalogHome> home({
    required String query,
    String? categoryId,
    String? municipalityId,
    required int limit,
    required int offset,
  }) async {
    final result = await _coordinator.home(
      scopeKey,
      query: query,
      categoryId: categoryId,
      municipalityId: municipalityId,
      expectedPackageId: packageId,
      limit: limit,
      offset: offset,
    );
    if (result == null) {
      throw StateError('Pinned catalog not available');
    }
    return result;
  }

  @override
  Future<CatalogDetail?> detail(String poiId) => _coordinator.detail(
    scopeKey,
    poiId,
    expectedPackageId: packageId,
    language: editorialLanguage?.call() ?? 'es',
  );
}
