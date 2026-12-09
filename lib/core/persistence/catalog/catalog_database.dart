import 'package:drift/drift.dart';

part 'catalog_database.g.dart';

/// Catálogo público. No contiene datos privados ni credenciales.
@DriftDatabase(
  include: {
    'catalog_control.drift',
    'catalog_territory.drift',
    'catalog_rail.drift',
    'catalog_cultural.drift',
  },
)
class CatalogDatabase extends _$CatalogDatabase {
  CatalogDatabase(super.executor);

  // v1 aún en construcción. No se distribuyen archivos de esta etapa.
  @override
  int get schemaVersion => 1;
}
