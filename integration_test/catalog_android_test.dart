import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android: catálogo v2 persistente, integridad y rollback', (
    tester,
  ) async {
    expect(Platform.isAndroid, isTrue);
    final directory = await Directory.systemTemp.createTemp('luum_catalog_');
    addTearDown(() async {
      await directory.delete(recursive: true);
    });
    final file = File(
      '${directory.path}${Platform.pathSeparator}catalog.sqlite',
    );
    const systemId = '00000000-0000-4000-8000-000000000001';
    const rollbackId = '00000000-0000-4000-8000-000000000002';

    final first = CatalogDatabase(SqliteConnection.openFile(file));
    try {
      final version = await first
          .customSelect('SELECT sqlite_version() AS version')
          .getSingle();
      final sqliteVersion = version.read<String>('version');
      expect(sqliteVersion, matches(RegExp(r'^\d+\.\d+\.\d+')));
      debugPrint('SQLite Android: $sqliteVersion');
      final userVersion = await first
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(userVersion.read<int>('user_version'), 2);
      final fk = await first.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fk.read<int>('foreign_keys'), 1);
      final tables = await first
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      expect(
        tables.map((row) => row.read<String>('name')),
        unorderedEquals([
          'catalog_scopes',
          'catalog_packages',
          'catalog_heads',
          'media_objects',
          'states',
          'municipalities',
          'systems',
          'sections',
          'stations',
          'section_stations',
          'categories',
          'pois',
          'poi_station_distances',
          'poi_sources',
          'poi_images',
          'image_variants',
        ]),
      );
      await first.transaction(() async {
        await first.customStatement(
          'INSERT INTO catalog_scopes(scope_key,system_id) VALUES (?,?)',
          ['$systemId/sistema', systemId],
        );
      });
      await expectLater(
        first.transaction(() async {
          await first.customStatement(
            'INSERT INTO catalog_scopes(scope_key,system_id) VALUES (?,?)',
            ['$rollbackId/sistema', rollbackId],
          );
          throw StateError('Rollback sintético');
        }),
        throwsA(isA<StateError>()),
      );
    } finally {
      await first.close();
    }

    final reopened = CatalogDatabase(SqliteConnection.openFile(file));
    try {
      final fk = await reopened.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fk.read<int>('foreign_keys'), 1);
      final rows = await reopened.select(reopened.catalogScopes).get();
      expect(rows.map((row) => row.systemId), [systemId]);
      expect(
        await reopened.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      final integrity = await reopened
          .customSelect('PRAGMA integrity_check')
          .getSingle();
      expect(integrity.read<String>('integrity_check'), 'ok');
    } finally {
      await reopened.close();
    }
  });

  testWidgets('Android: RTree funciona en SQLite nativo', (tester) async {
    expect(Platform.isAndroid, isTrue);
    final db = CatalogDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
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

  testWidgets('Android: FTS5 encuentra texto sin acentos', (tester) async {
    expect(Platform.isAndroid, isTrue);
    final db = CatalogDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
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
