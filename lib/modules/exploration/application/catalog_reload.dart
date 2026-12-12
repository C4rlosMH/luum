import '../../../core/geography/geo_bounds.dart';
import '../../offline/application/catalog_exploration_coordinator.dart';
import 'catalog_browse_repository.dart';
import 'catalog_map_repository.dart';

/// A new, pinned read context. Both projections are obtained before exposure.
typedef CatalogReload = ({
  CatalogHome home,
  CatalogViewport? viewport,
  CatalogBrowseRepository repository,
  CatalogMapRepository? mapRepository,
});

typedef CatalogReloader = Future<CatalogReload?> Function(GeoBounds? bounds);
