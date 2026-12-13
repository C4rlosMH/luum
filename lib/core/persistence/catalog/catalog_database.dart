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
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if ((from != 1 && from != 2) || to != 3) {
        throw StateError('Migración del catálogo no soportada: $from -> $to');
      }
      // Drift requires foreign_keys OFF before rebuilding a referenced table.
      // The catalog connection is exclusively owned during opening.
      await customStatement('PRAGMA foreign_keys = OFF');
      try {
        final fk = await customSelect('PRAGMA foreign_keys').getSingle();
        if (fk.read<int>('foreign_keys') != 0) {
          throw StateError('No se pudo preparar la migración del catálogo');
        }
        await transaction(() async {
          if (from == 1) {
            await _migrateDistances(m);
          }
          final before = await customSelect(
            'SELECT count(*) AS n FROM catalog_packages',
          ).getSingle();
          await m.alterTable(TableMigration(catalogPackages));
          final after = await customSelect(
            'SELECT count(*) AS n FROM catalog_packages',
          ).getSingle();
          if (before.read<int>('n') != after.read<int>('n')) {
            throw StateError('Migración de paquetes incompleta');
          }
          await m.createTable(poiTranslations);
          if ((await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
            throw StateError('Claves foráneas inválidas después de migrar');
          }
        });
      } finally {
        await customStatement('PRAGMA foreign_keys = ON');
      }
    },
  );

  Future<void> _migrateDistances(Migrator m) async {
    // Tabla hoja: no existen FK entrantes en el esquema v1.
    // Las FK se comprueban antes de confirmar la migración.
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
  }
}
