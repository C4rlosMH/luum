import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';

part 'sqlite_connection_test.g.dart';

// Esquema exclusivo de pruebas, no forma parte del catálogo de Lúum.
class ProbeParents extends Table {
  IntColumn get id => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class ProbeChildren extends Table {
  IntColumn get id => integer()();
  IntColumn get parentId => integer().references(ProbeParents, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [ProbeParents, ProbeChildren])
class ProbeDatabase extends _$ProbeDatabase {
  ProbeDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}

void main() {
  ProbeDatabase memoryDatabase() {
    final db = ProbeDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
    return db;
  }

  Future<int> foreignKeys(ProbeDatabase db) async {
    final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
    return row.read<int>('foreign_keys');
  }

  group('Conexión SQLite nativa', () {
    test('abre SQLite y devuelve su versión real', () async {
      final db = memoryDatabase();
      final row = await db
          .customSelect('SELECT sqlite_version() AS version')
          .getSingle();
      final version = row.read<String>('version');
      expect(version, matches(RegExp(r'^\d+\.\d+\.\d+')));
    });

    test('habilita las claves foráneas en memoria', () async {
      final db = memoryDatabase();
      expect(await foreignKeys(db), 1);
    });

    test('rechaza una referencia huérfana', () async {
      final db = memoryDatabase();
      await expectLater(
        db.customStatement(
          'INSERT INTO probe_children (id, parent_id) VALUES (1, 999)',
        ),
        throwsA(isA<SqliteException>()),
      );
      expect(await db.select(db.probeChildren).get(), isEmpty);
    });

    test('confirma una transacción válida', () async {
      final db = memoryDatabase();
      await db.transaction(() async {
        await db.customStatement('INSERT INTO probe_parents (id) VALUES (1)');
        await db.customStatement(
          'INSERT INTO probe_children (id, parent_id) VALUES (1, 1)',
        );
      });
      expect(await db.select(db.probeParents).get(), hasLength(1));
      expect(await db.select(db.probeChildren).get(), hasLength(1));
    });

    test('revierte una transacción ante error de integridad', () async {
      final db = memoryDatabase();
      await expectLater(
        db.transaction(() async {
          await db.customStatement('INSERT INTO probe_parents (id) VALUES (1)');
          await db.customStatement(
            'INSERT INTO probe_children (id, parent_id) VALUES (1, 999)',
          );
        }),
        throwsA(isA<SqliteException>()),
      );
      expect(await db.select(db.probeParents).get(), isEmpty);
      expect(await db.select(db.probeChildren).get(), isEmpty);
    });

    test('conserva datos al cerrar y reabrir un archivo', () async {
      final dir = await Directory.systemTemp.createTemp('luum_sqlite_');
      addTearDown(() async {
        await dir.delete(recursive: true);
      });
      final file = File('${dir.path}${Platform.pathSeparator}probe.sqlite');
      final first = ProbeDatabase(SqliteConnection.openFile(file));
      try {
        expect(await foreignKeys(first), 1);
        await first.customStatement(
          'INSERT INTO probe_parents (id) VALUES (1)',
        );
      } finally {
        await first.close();
      }
      final second = ProbeDatabase(SqliteConnection.openFile(file));
      try {
        expect(await foreignKeys(second), 1);
        expect(await second.select(second.probeParents).get(), hasLength(1));
      } finally {
        await second.close();
      }
    });
  });
}
