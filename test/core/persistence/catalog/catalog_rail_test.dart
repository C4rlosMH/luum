import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';

// Identidades y geometría sintéticas; nunca datos publicados de Aura beh.
const _system = '00000000-0000-4000-8000-000000000001';
const _section = '00000000-0000-4000-8000-000000000002';
const _packageA = '00000000-0000-4000-8000-000000000003';
const _packageB = '00000000-0000-4000-8000-000000000004';
const _state = '00000000-0000-4000-8000-000000000005';
const _municipality = '00000000-0000-4000-8000-000000000006';
const _station = '00000000-0000-4000-8000-000000000007';
const _other = '00000000-0000-4000-8000-000000000008';
const _hash =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const _time = '2026-12-08T00:00:00Z';
const _geometry = '{"type":"MultiLineString","coordinates":[[[0,0],[1,1]]]}';

Future<void> _seed(
  CatalogDatabase db,
  String package, {
  bool section = false,
}) async {
  final scope = section ? '$_system/tramo/$_section' : '$_system/sistema';
  await db.customStatement(
    'INSERT INTO catalog_scopes (scope_key,system_id,section_id) VALUES (?,?,?)',
    [scope, _system, section ? _section : null],
  );
  await db.customStatement(
    'INSERT INTO catalog_packages (package_id,scope_key,version,schema_version,zip_sha256,zip_bytes,published_at,installed_at) VALUES (?,?,?,?,?,?,?,?)',
    [package, scope, '1', 1, _hash, 100, _time, _time],
  );
  await db.customStatement(
    'INSERT INTO states (package_id,id,code,name) VALUES (?,?,?,?)',
    [package, _state, '01', 'Estado sintético'],
  );
  await db.customStatement(
    'INSERT INTO municipalities (package_id,id,state_id,code,state_code,name) VALUES (?,?,?,?,?,?)',
    [package, _municipality, _state, '01001', '01', 'Municipio sintético'],
  );
}

Future<void> _addSystem(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _system,
  String slug = 'sistema-prueba',
  int phase = 1,
  int active = 1,
}) => db.customStatement(
  'INSERT INTO systems (package_id,id,slug,name,phase,active) VALUES (?,?,?,?,?,?)',
  [package, id, slug, 'Sistema sintético', phase, active],
);
Future<void> _addSection(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _section,
  String system = _system,
  String slug = 'sistema-prueba',
  String code = '01',
  String publication = 'publicado',
  String geometry = _geometry,
}) => db.customStatement(
  'INSERT INTO sections (package_id,id,system_id,system_slug,code,name,publication,operation,geometry_json) VALUES (?,?,?,?,?,?,?,?,?)',
  [
    package,
    id,
    system,
    slug,
    code,
    'Tramo sintético',
    publication,
    'estado-sintético',
    geometry,
  ],
);
Future<void> _addStation(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _station,
  String municipality = _municipality,
  String slug = 'estacion-prueba',
  String? reference,
  String? operating,
  String verification = 'verificado',
  String publication = 'publicado',
  double longitude = 0,
  double latitude = 0,
  String role = 'referencia_cartografica_no_acceso',
}) => db.customStatement(
  'INSERT INTO stations (package_id,id,municipality_id,slug,name,reference_type,operating_type,verification,publication,longitude,latitude,point_role) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
  [
    package,
    id,
    municipality,
    slug,
    'Estación sintética',
    reference,
    operating,
    verification,
    publication,
    longitude,
    latitude,
    role,
  ],
);
Future<void> _link(
  CatalogDatabase db, {
  String package = _packageA,
  String section = _section,
  String station = _station,
  int order = 1,
  String relation = 'ubicacion_cartografica',
  String verification = 'verificado',
}) => db.customStatement(
  'INSERT INTO section_stations (package_id,section_id,station_id,editorial_order,relation,verification) VALUES (?,?,?,?,?,?)',
  [package, section, station, order, relation, verification],
);
Future<void> _complete(CatalogDatabase db, {String package = _packageA}) async {
  await _addSystem(db, package: package);
  await _addSection(db, package: package);
  await _addStation(db, package: package);
  await _link(db, package: package);
}

void main() {
  late CatalogDatabase db;
  final constraint = throwsA(isA<SqliteException>());
  setUp(() {
    db = CatalogDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
  });
  test('incluye las diez tablas anteriores y conserva integridad', () async {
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
        'systems',
        'sections',
        'stations',
        'section_stations',
      ]),
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('preserva una instantánea ferroviaria válida y nulos', () async {
    await _seed(db, _packageA);
    await _complete(db);
    expect((await db.select(db.systems).getSingle()).id, _system);
    expect((await db.select(db.sections).getSingle()).geometryJson, _geometry);
    final station = await db.select(db.stations).getSingle();
    expect(station.referenceType, isNull);
    expect(station.operatingType, isNull);
    expect(station.pointRole, 'referencia_cartografica_no_acceso');
    expect((await db.select(db.sectionStations).getSingle()).editorialOrder, 1);
  });

  test('rechaza sistema sin paquete', () async {
    await expectLater(_addSystem(db), constraint);
  });

  test('rechaza sistemas inválidos o más de uno por paquete', () async {
    await _seed(db, _packageA);
    await expectLater(_addSystem(db, id: 'bad'), constraint);
    await expectLater(_addSystem(db, slug: 'Bad'), constraint);
    await expectLater(_addSystem(db, slug: 'a--b'), constraint);
    await expectLater(_addSystem(db, phase: 0), constraint);
    await expectLater(_addSystem(db, active: 0), constraint);
    await _addSystem(db);
    await expectLater(_addSystem(db, id: _other, slug: 'otro'), constraint);
  });

  test('rechaza tramo sin sistema o slug inconsistente', () async {
    await _seed(db, _packageA);
    await expectLater(_addSection(db), constraint);
    await _addSystem(db);
    await expectLater(_addSection(db, slug: 'otro'), constraint);
    await expectLater(_addSection(db, system: _other), constraint);
  });

  test('rechaza tramo con identidad o contenido inválido', () async {
    await _seed(db, _packageA);
    await _addSystem(db);
    await expectLater(_addSection(db, id: 'bad'), constraint);
    await expectLater(_addSection(db, code: ' '), constraint);
    await expectLater(_addSection(db, publication: 'candidato'), constraint);
    await expectLater(_addSection(db, geometry: ' '), constraint);
  });

  test('rechaza duplicación de código ferroviario', () async {
    await _seed(db, _packageA);
    await _addSystem(db);
    await _addSection(db);
    await expectLater(_addSection(db, id: _other), constraint);
  });

  test('rechaza estación sin municipio de su instantánea', () async {
    await _seed(db, _packageA);
    await expectLater(_addStation(db, municipality: _other), constraint);
    await expectLater(_addStation(db, package: _packageB), constraint);
  });

  test('rechaza coordenadas y rol cartográfico inválidos', () async {
    await _seed(db, _packageA);
    await expectLater(_addStation(db, longitude: 181), constraint);
    await expectLater(_addStation(db, latitude: -91), constraint);
    await expectLater(_addStation(db, role: 'acceso'), constraint);
  });

  test('rechaza estación no publicada o no verificada', () async {
    await _seed(db, _packageA);
    await expectLater(_addStation(db, publication: 'candidato'), constraint);
    await expectLater(_addStation(db, verification: 'pendiente'), constraint);
  });

  test('valida identidad y tipos opcionales de estación', () async {
    await _seed(db, _packageA);
    await expectLater(_addStation(db, id: 'bad'), constraint);
    await expectLater(_addStation(db, slug: 'a--b'), constraint);
    await expectLater(_addStation(db, reference: ' '), constraint);
    await expectLater(_addStation(db, operating: ' '), constraint);
    await _addStation(db, reference: 'tipo-sintético', operating: 'otro-tipo');
    expect(
      (await db.select(db.stations).getSingle()).referenceType,
      'tipo-sintético',
    );
    await expectLater(_addStation(db, id: _other), constraint);
  });

  test('rechaza relación con extremo ausente', () async {
    await _seed(db, _packageA);
    await _addSystem(db);
    await _addSection(db);
    await expectLater(_link(db), constraint);
    await _addStation(db);
    await expectLater(_link(db, section: _other), constraint);
  });

  test('rechaza relaciones con orden o tipo inválidos', () async {
    await _seed(db, _packageA);
    await _addSystem(db);
    await _addSection(db);
    await _addStation(db);
    await expectLater(_link(db, order: 0), constraint);
    await expectLater(_link(db, relation: 'acceso'), constraint);
    await expectLater(_link(db, verification: 'pendiente'), constraint);
    await _link(db, relation: 'extremo_corredor');
    await _addStation(db, id: _other, slug: 'otra-estacion');
    await expectLater(_link(db, station: _other), constraint);
  });

  test('impide cruzar sistemas, tramos y estaciones entre paquetes', () async {
    await _seed(db, _packageA);
    await _seed(db, _packageB, section: true);
    await _complete(db);
    await expectLater(_addSection(db, package: _packageB), constraint);
    await _addSystem(db, package: _packageB);
    await _addSection(db, package: _packageB);
    await expectLater(_link(db, package: _packageB), constraint);
  });

  test('permite instantáneas superpuestas y eliminación aislada', () async {
    await _seed(db, _packageA);
    await _seed(db, _packageB, section: true);
    await _complete(db);
    await _complete(db, package: _packageB);
    expect(await db.select(db.sectionStations).get(), hasLength(2));
    await expectLater(
      db.customStatement('DELETE FROM stations WHERE package_id = ?', [
        _packageA,
      ]),
      constraint,
    );
    await db.transaction(() async {
      for (final table in [
        'section_stations',
        'stations',
        'sections',
        'systems',
        'municipalities',
        'states',
        'catalog_packages',
      ]) {
        await db.customStatement('DELETE FROM $table WHERE package_id = ?', [
          _packageA,
        ]);
      }
    });
    expect(
      (await db.select(db.sectionStations).getSingle()).packageId,
      _packageB,
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('revierte lote ferroviario inválido', () async {
    await _seed(db, _packageA);
    await expectLater(
      db.transaction(() async {
        await _addSystem(db);
        await _addSection(db);
        await _addStation(db, latitude: 100);
      }),
      constraint,
    );
    expect(await db.select(db.systems).get(), isEmpty);
    expect(await db.select(db.sections).get(), isEmpty);
  });
}
