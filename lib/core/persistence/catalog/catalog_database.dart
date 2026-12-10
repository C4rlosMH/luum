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

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from != 1 || to != 2) {
        throw StateError('Migración del catálogo no soportada: $from -> $to');
      }
      await transaction(() async {
        // Tabla hoja: no existen FK entrantes en el esquema v1.
        // Las FK salientes siguen activas durante la copia.
        await customStatement(
          'ALTER TABLE poi_station_distances RENAME TO luum_distances_v1',
        );
        await m.createTable(poiStationDistances);
        const columns =
            'package_id, poi_id, station_id, station_name, '
            'direct_meters, verification, meaning, recommended';
        await customStatement(
          'INSERT INTO poi_station_distances ($columns) '
          'SELECT $columns FROM luum_distances_v1',
        );
        final before = await customSelect(
          'SELECT count(*) AS n FROM luum_distances_v1',
        ).getSingle();
        final after = await customSelect(
          'SELECT count(*) AS n FROM poi_station_distances',
        ).getSingle();
        if (before.read<int>('n') != after.read<int>('n')) {
          throw StateError('Migración de distancias incompleta');
        }
        await customStatement('DROP TABLE luum_distances_v1');
        await customStatement(
          'CREATE INDEX distances_by_station ON '
          'poi_station_distances (package_id, station_id, direct_meters)',
        );
        if ((await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
          throw StateError('Claves foráneas inválidas después de migrar');
        }
      });
    },
  );
}
