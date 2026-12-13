import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';

void main() {
  late CatalogDatabase db;

  setUp(() {
    db = CatalogDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
  });

  test('v3 nace con claves foráneas e integridad correctas', () async {
    expect(db.schemaVersion, 3);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    final integrity = await db
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    expect(integrity.read<String>('integrity_check'), 'ok');
  });

  test('conserva los once índices explícitos de v2', () async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      rows.map((row) => row.read<String>('name')),
      unorderedEquals([
        'catalog_scopes_system_unique',
        'municipalities_by_state',
        'stations_by_municipality',
        'section_stations_by_station',
        'categories_by_parent',
        'pois_by_municipality',
        'pois_by_category',
        'distances_by_station',
        'images_by_poi',
        'images_cover_per_poi',
        'variants_by_object',
      ]),
    );
  });

  const plans = <String, String>{
    'municipalities_by_state':
        'SELECT name FROM municipalities WHERE package_id = ? AND state_id = ?',
    'stations_by_municipality': 'SELECT name FROM stations WHERE package_id = ? AND municipality_id = ?',
    'pois_by_category':
        'SELECT name FROM pois WHERE package_id = ? AND category_id = ?',
    'distances_by_station':
        'SELECT poi_id, direct_meters FROM poi_station_distances '
        'WHERE package_id = ? AND station_id = ? ORDER BY direct_meters',
    'images_by_poi':
        'SELECT id FROM poi_images WHERE package_id = ? AND poi_id = ? '
        'ORDER BY sort_order',
  };

  for (final entry in plans.entries) {
    test('plan de consulta utiliza ${entry.key}', () async {
      final rows = await db
          .customSelect(
            'EXPLAIN QUERY PLAN ${entry.value}',
            variables: [
              const Variable<String>('paquete-sintetico'),
              const Variable<String>('entidad-sintetica'),
            ],
          )
          .get();
      final details = rows.map((row) => row.read<String>('detail')).toList();
      expect(
        details.any((detail) => detail.contains(entry.key)),
        isTrue,
        reason: details.join(' | '),
      );
    });
  }

  test('sonda RTree admite consultas de rectángulo inclusivo', () async {
    await db.customStatement(
      'CREATE VIRTUAL TABLE temp.probe_rtree USING rtree(id,min_x,max_x,min_y,max_y)',
    );
    await db.customStatement(
      'INSERT INTO probe_rtree VALUES (1,0,0,0,0),(2,3,3,3,3),(3,-1,-1,1,1)',
    );
    final rows = await db
        .customSelect(
          'SELECT id FROM probe_rtree WHERE max_x >= -1 AND min_x <= 1 '
          'AND max_y >= -1 AND min_y <= 1 ORDER BY id',
        )
        .get();
    expect(rows.map((row) => row.read<int>('id')), [1, 3]);
  });

  test('sonda FTS5 encuentra texto con acentos mediante unicode61', () async {
    await db.customStatement(
      "CREATE VIRTUAL TABLE temp.probe_fts USING fts5(name, tokenize='unicode61 remove_diacritics 2')",
    );
    await db.customStatement('INSERT INTO probe_fts(name) VALUES (?),(?)', [
      'Estación sintética',
      'Museo sintético',
    ]);
    final rows = await db
        .customSelect(
          'SELECT name FROM probe_fts WHERE probe_fts MATCH ?',
          variables: [const Variable<String>('estacion')],
        )
        .get();
    expect(rows.map((row) => row.read<String>('name')), ['Estación sintética']);
  });
}
