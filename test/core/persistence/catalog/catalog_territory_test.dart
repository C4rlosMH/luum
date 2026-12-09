import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';

// Identidades sintéticas; no representan publicaciones de Aura beh.
const _system = '00000000-0000-4000-8000-000000000001';
const _section = '00000000-0000-4000-8000-000000000002';
const _packageA = '00000000-0000-4000-8000-000000000003';
const _packageB = '00000000-0000-4000-8000-000000000004';
const _state = '00000000-0000-4000-8000-000000000005';
const _stateOther = '00000000-0000-4000-8000-000000000006';
const _municipality = '00000000-0000-4000-8000-000000000007';
const _municipalityOther = '00000000-0000-4000-8000-000000000008';
const _hash =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const _timestamp = '2026-12-08T00:00:00Z';

Future<void> _addPackage(
  CatalogDatabase db,
  String package, {
  bool section = false,
}) async {
  final scope = section ? '$_system/tramo/$_section' : '$_system/sistema';
  await db.customStatement(
    'INSERT INTO catalog_scopes (scope_key, system_id, section_id) VALUES (?, ?, ?)',
    [scope, _system, section ? _section : null],
  );
  await db.customStatement(
    'INSERT INTO catalog_packages (package_id, scope_key, version, schema_version, zip_sha256, zip_bytes, published_at, installed_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [package, scope, '1', 1, _hash, 100, _timestamp, _timestamp],
  );
}

Future<void> _addState(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _state,
  String code = '01',
  String name = 'Estado sintético',
}) {
  return db.customStatement(
    'INSERT INTO states (package_id, id, code, name) VALUES (?, ?, ?, ?)',
    [package, id, code, name],
  );
}

Future<void> _addMunicipality(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _municipality,
  String state = _state,
  String code = '01001',
  String stateCode = '01',
  String name = 'Municipio sintético',
}) {
  return db.customStatement(
    'INSERT INTO municipalities (package_id, id, state_id, code, state_code, name) VALUES (?, ?, ?, ?, ?, ?)',
    [package, id, state, code, stateCode, name],
  );
}

void main() {
  late CatalogDatabase db;
  final constraint = throwsA(isA<SqliteException>());

  setUp(() {
    db = CatalogDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
  });

  test('conserva las seis tablas de control y territorio', () async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      rows.map((row) => row.read<String>('name')),
      containsAll([
        'catalog_scopes',
        'catalog_packages',
        'catalog_heads',
        'media_objects',
        'states',
        'municipalities',
      ]),
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('preserva códigos INEGI textuales con ceros iniciales', () async {
    await _addPackage(db, _packageA);
    await _addState(db);
    await _addMunicipality(db);
    final state = await db.select(db.states).getSingle();
    final municipality = await db.select(db.municipalities).getSingle();
    expect(state.code, '01');
    expect(municipality.code, '01001');
    expect(municipality.stateCode, '01');
    expect(municipality.stateId, state.id);
  });

  test('rechaza estado sin paquete registrado', () async {
    await expectLater(_addState(db), constraint);
  });

  test('rechaza UUID no canónicos en entidades territoriales', () async {
    await _addPackage(db, _packageA);
    for (final id in [
      'bad',
      _state.replaceRange(0, 1, 'A'),
      _state.replaceRange(0, 1, 'g'),
    ]) {
      await expectLater(_addState(db, id: id), constraint);
    }
    await _addState(db);
    await expectLater(_addMunicipality(db, id: 'bad'), constraint);
  });

  test('rechaza códigos estatales inválidos y nombres vacíos', () async {
    await _addPackage(db, _packageA);
    for (final code in ['1', '001', '0a', ' 1']) {
      await expectLater(_addState(db, code: code), constraint);
    }
    await expectLater(_addState(db, name: ' '), constraint);
  });

  test('rechaza duplicados de estado por ID o código en el paquete', () async {
    await _addPackage(db, _packageA);
    await _addState(db);
    await expectLater(_addState(db, code: '02'), constraint);
    await expectLater(_addState(db, id: _stateOther), constraint);
  });

  test('rechaza municipio sin estado y sin paquete', () async {
    await expectLater(_addMunicipality(db), constraint);
    await _addPackage(db, _packageA);
    await expectLater(_addMunicipality(db), constraint);
  });

  test('rechaza estado perteneciente a otro paquete', () async {
    await _addPackage(db, _packageA);
    await _addPackage(db, _packageB, section: true);
    await _addState(db);
    await expectLater(_addMunicipality(db, package: _packageB), constraint);
  });

  test('rechaza códigos municipales inválidos o incoherentes', () async {
    await _addPackage(db, _packageA);
    await _addState(db);
    for (final code in ['1001', '010001', '01a01', '02001']) {
      await expectLater(_addMunicipality(db, code: code), constraint);
    }
    await expectLater(
      _addMunicipality(db, code: '02001', stateCode: '02'),
      constraint,
    );
    await expectLater(_addMunicipality(db, name: ' '), constraint);
  });

  test('rechaza duplicados municipales por ID o código', () async {
    await _addPackage(db, _packageA);
    await _addState(db);
    await _addMunicipality(db);
    await expectLater(_addMunicipality(db, code: '01002'), constraint);
    await expectLater(_addMunicipality(db, id: _municipalityOther), constraint);
  });

  test(
    'conserva snapshots divergentes y elimina solo el seleccionado',
    () async {
      await _addPackage(db, _packageA);
      await _addPackage(db, _packageB, section: true);
      await _addState(db);
      await _addState(db, package: _packageB, name: 'Otro estado sintético');
      await _addMunicipality(db);
      await _addMunicipality(
        db,
        package: _packageB,
        name: 'Otro municipio sintético',
      );
      expect(await db.select(db.municipalities).get(), hasLength(2));
      await db.transaction(() async {
        await db.customStatement(
          'DELETE FROM municipalities WHERE package_id = ?',
          [_packageA],
        );
        await db.customStatement('DELETE FROM states WHERE package_id = ?', [
          _packageA,
        ]);
        await db.customStatement(
          'DELETE FROM catalog_packages WHERE package_id = ?',
          [_packageA],
        );
      });
      final row = await db.select(db.municipalities).getSingle();
      expect(row.packageId, _packageB);
      expect(row.name, 'Otro municipio sintético');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    },
  );

  test('protege referencias y revierte el lote territorial inválido', () async {
    await _addPackage(db, _packageA);
    await expectLater(
      db.transaction(() async {
        await _addState(db);
        await _addMunicipality(db, code: '02001');
      }),
      constraint,
    );
    expect(await db.select(db.states).get(), isEmpty);
    await _addState(db);
    await _addMunicipality(db);
    await expectLater(
      db.customStatement('DELETE FROM states WHERE package_id = ?', [
        _packageA,
      ]),
      constraint,
    );
    await expectLater(
      db.customStatement('DELETE FROM catalog_packages WHERE package_id = ?', [
        _packageA,
      ]),
      constraint,
    );
    expect(await db.select(db.municipalities).get(), hasLength(1));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
}
