import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';

// Datos sintéticos, exclusivamente para pruebas de restricciones.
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

Future<void> _addStation(CatalogDatabase db, {String package = _packageA}) =>
    db.customStatement(
      'INSERT INTO stations (package_id,id,municipality_id,slug,name,reference_type,operating_type,verification,publication,longitude,latitude,point_role) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
      [
        package,
        _station,
        _municipality,
        'estacion-prueba',
        'Estación sintética',
        null,
        null,
        'verificado',
        'publicado',
        0.0,
        0.0,
        'referencia_cartografica_no_acceso',
      ],
    );

const _category = '00000000-0000-4000-8000-000000000009';
const _poi = '00000000-0000-4000-8000-000000000010';
const _source = '00000000-0000-4000-8000-000000000011';
const _image = '00000000-0000-4000-8000-000000000012';
const _mediaHash =
    'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';

Future<void> _categoryRow(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _category,
  String? parent,
  String slug = 'categoria',
  int order = 0,
  int active = 1,
}) => db.customStatement(
  'INSERT INTO categories (package_id,id,parent_id,slug,name,sort_order,active) VALUES (?,?,?,?,?,?,?)',
  [package, id, parent, slug, 'Categoría sintética', order, active],
);
Future<void> _poiRow(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _poi,
  String municipality = _municipality,
  String? category,
  String slug = 'poi-prueba',
  String publication = 'publicado',
  double longitude = 0,
  double latitude = 0,
}) => db.customStatement(
  'INSERT INTO pois (package_id,id,municipality_id,slug,name,category_id,location_type,access_type,access_status,verification,publication,priority,longitude,latitude) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
  [
    package,
    id,
    municipality,
    slug,
    'POI sintético',
    category,
    'punto',
    'no_verificado',
    'pendiente',
    'verificado',
    publication,
    'media',
    longitude,
    latitude,
  ],
);
Future<void> _distance(
  CatalogDatabase db, {
  String package = _packageA,
  String poi = _poi,
  String station = _station,
  double meters = 10,
  String meaning = 'distancia_geodesica_no_recorrido',
  int recommended = 0,
}) => db.customStatement(
  'INSERT INTO poi_station_distances (package_id,poi_id,station_id,station_name,direct_meters,verification,meaning,recommended) VALUES (?,?,?,?,?,?,?,?)',
  [
    package,
    poi,
    station,
    'Estación sintética',
    meters,
    'verificado',
    meaning,
    recommended,
  ],
);
Future<void> _sourceRow(
  CatalogDatabase db, {
  String package = _packageA,
  String poi = _poi,
  String id = _source,
  String? url,
  String? reference = 'Referencia sintética',
  String? date,
  String title = 'Fuente sintética',
}) => db.customStatement(
  'INSERT INTO poi_sources (package_id,poi_id,source_id,title,organization,url,license,consulted_on,reference,scope) VALUES (?,?,?,?,?,?,?,?,?,?)',
  [
    package,
    poi,
    id,
    title,
    null,
    url,
    null,
    date,
    reference,
    'alcance sintético',
  ],
);
Future<void> _imageRow(
  CatalogDatabase db, {
  String package = _packageA,
  String id = _image,
  String poi = _poi,
  String source = _source,
  String author = 'Autor sintético',
  String attribution = 'Atribución sintética',
  String review = 'aprobado',
  int cover = 1,
}) => db.customStatement(
  'INSERT INTO poi_images (package_id,id,poi_id,source_id,source_url,author,license,license_url,attribution,sort_order,cover,review) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
  [
    package,
    id,
    poi,
    source,
    null,
    author,
    'CC0',
    null,
    attribution,
    0,
    cover,
    review,
  ],
);
Future<void> _object(CatalogDatabase db) => db.customStatement(
  'INSERT INTO media_objects (sha256,bytes,relative_path) VALUES (?,?,?)',
  [_mediaHash, 100, 'media/objects/$_mediaHash.webp'],
);
Future<void> _variant(
  CatalogDatabase db, {
  String package = _packageA,
  String image = _image,
  String kind = 'portada',
  String mime = 'image/webp',
  int bytes = 100,
  int width = 1,
  int height = 1,
  String changes = 'Prueba',
  String? uri,
  String hash = _mediaHash,
}) => db.customStatement(
  'INSERT INTO image_variants (package_id,image_id,kind,uri,mime,width,height,bytes,sha256,changes) VALUES (?,?,?,?,?,?,?,?,?,?)',
  [
    package,
    image,
    kind,
    uri ?? 'm03/test/$hash/$kind.webp',
    mime,
    width,
    height,
    bytes,
    hash,
    changes,
  ],
);
Future<void> _base(
  CatalogDatabase db, {
  String package = _packageA,
  bool section = false,
}) async {
  await _seed(db, package, section: section);
  await _poiRow(db, package: package);
}

Future<int> _count(CatalogDatabase db, String table) async =>
    (await db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
        .read<int>('n');
void main() {
  late CatalogDatabase db;
  final constraint = throwsA(isA<SqliteException>());
  setUp(() {
    db = CatalogDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
  });
  test('crea las diecisiete tablas del catálogo', () async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      rows.map((r) => r.read<String>('name')),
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
        'poi_translations',
      ]),
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
  test('conserva categorías raíz e hijas e inactivas', () async {
    await _seed(db, _packageA);
    await _categoryRow(db, active: 0);
    await _categoryRow(
      db,
      id: _other,
      parent: _category,
      slug: 'hija',
      order: 1,
    );
    expect(await db.select(db.categories).get(), hasLength(2));
  });
  test('rechaza categoría huérfana y autorreferencia', () async {
    await _seed(db, _packageA);
    await expectLater(_categoryRow(db, parent: _other), constraint);
    await expectLater(_categoryRow(db, parent: _category), constraint);
  });
  test('rechaza identidad, orden, booleano y slug inválidos', () async {
    await _seed(db, _packageA);
    await expectLater(_categoryRow(db, id: 'bad'), constraint);
    await expectLater(_categoryRow(db, order: -1), constraint);
    await expectLater(_categoryRow(db, active: 2), constraint);
    await expectLater(_categoryRow(db, slug: 'a--b'), constraint);
    await _categoryRow(db);
    await expectLater(_categoryRow(db, id: _other), constraint);
  });
  test('acepta POI sin categoría y con categoría válida', () async {
    await _base(db);
    await _categoryRow(db);
    await _poiRow(db, id: _other, slug: 'otro-poi', category: _category);
    expect(await db.select(db.pois).get(), hasLength(2));
  });
  test('rechaza POI con municipio o categoría ausentes', () async {
    await _seed(db, _packageA);
    await expectLater(_poiRow(db, municipality: _other), constraint);
    await expectLater(_poiRow(db, category: _other), constraint);
  });
  test('rechaza POI no publicado, coordenadas y slug inválidos', () async {
    await _seed(db, _packageA);
    await expectLater(_poiRow(db, publication: 'candidato'), constraint);
    await expectLater(_poiRow(db, latitude: 91), constraint);
    await expectLater(_poiRow(db, longitude: -181), constraint);
    await expectLater(_poiRow(db, slug: 'Bad'), constraint);
    await expectLater(_poiRow(db, id: 'bad'), constraint);
  });
  test('conserva distancia geodésica sin recomendar acceso', () async {
    await _base(db);
    await _addStation(db);
    await _distance(db, meters: 0);
    final row = await db
        .customSelect(
          'SELECT direct_meters,meaning,recommended FROM poi_station_distances',
        )
        .getSingle();
    expect(row.read<double>('direct_meters'), 0);
    expect(row.read<String>('meaning'), 'distancia_geodesica_no_recorrido');
    expect(row.read<int>('recommended'), 0);
  });
  test(
    'acepta distancias positivas fraccionarias y el máximo REAL finito',
    () async {
      await _base(db);
      await _addStation(db);
      await _distance(db, meters: 123.5);
      final row = await db
          .customSelect('SELECT direct_meters FROM poi_station_distances')
          .getSingle();
      expect(row.read<double>('direct_meters'), 123.5);
      await db.customStatement(
        'UPDATE poi_station_distances SET direct_meters = ?',
        [double.maxFinite],
      );
      final maximum = await db
          .customSelect('SELECT direct_meters FROM poi_station_distances')
          .getSingle();
      expect(maximum.read<double>('direct_meters'), double.maxFinite);
      await expectLater(
        db.customStatement(
          'UPDATE poi_station_distances SET direct_meters = ?',
          [double.infinity],
        ),
        constraint,
      );
      await expectLater(
        db.customStatement(
          'UPDATE poi_station_distances SET direct_meters = ?',
          [double.nan],
        ),
        constraint,
      );
    },
  );
  test('rechaza distancias negativas, infinitas y recomendaciones', () async {
    await _base(db);
    await _addStation(db);
    await expectLater(_distance(db, meters: -1), constraint);
    await expectLater(_distance(db, meters: double.infinity), constraint);
    await expectLater(_distance(db, meaning: 'recorrido'), constraint);
    await expectLater(_distance(db, recommended: 1), constraint);
  });
  test('rechaza distancia sin POI o estación', () async {
    await _base(db);
    await expectLater(_distance(db), constraint);
    await _addStation(db);
    await expectLater(_distance(db, poi: _other), constraint);
    await expectLater(_distance(db, station: _other), constraint);
  });
  test('acepta fuente con referencia y fecha ausente o con URL', () async {
    await _base(db);
    await _sourceRow(db);
    await _sourceRow(
      db,
      id: _other,
      url: 'https://example.test/fuente',
      reference: null,
      date: '2026-12-08',
    );
    final rows = await db
        .customSelect('SELECT consulted_on FROM poi_sources')
        .get();
    expect(
      rows.map((r) => r.data['consulted_on']),
      unorderedEquals([null, '2026-12-08']),
    );
  });
  test('rechaza fuente sin referencia, sin POI o con UUID inválido', () async {
    await _base(db);
    await expectLater(_sourceRow(db, reference: null), constraint);
    await expectLater(
      _sourceRow(db, url: 'file:///test', reference: null),
      constraint,
    );
    await expectLater(_sourceRow(db, poi: _other), constraint);
    await expectLater(_sourceRow(db, id: 'bad'), constraint);
    await expectLater(_sourceRow(db, title: ' '), constraint);
  });
  test(
    'acepta imagen cuya fuente no figura entre las fuentes del POI',
    () async {
      await _base(db);
      await _imageRow(db);
      expect(await _count(db, 'poi_sources'), 0);
      expect(await _count(db, 'poi_images'), 1);
    },
  );
  test(
    'rechaza imágenes sin atribución o aprobación y doble portada',
    () async {
      await _base(db);
      await expectLater(_imageRow(db, author: ' '), constraint);
      await expectLater(_imageRow(db, attribution: ' '), constraint);
      await expectLater(_imageRow(db, review: 'en_revision'), constraint);
      await expectLater(_imageRow(db, source: 'bad'), constraint);
      await expectLater(_imageRow(db, poi: _other), constraint);
      await _imageRow(db);
      await expectLater(_imageRow(db, id: _other), constraint);
      await _imageRow(db, id: _other, cover: 0);
    },
  );
  test('deduplica el mismo objeto para portada y miniatura', () async {
    await _base(db);
    await _imageRow(db);
    await _object(db);
    await _variant(db);
    await _variant(db, kind: 'miniatura');
    expect(await _count(db, 'media_objects'), 1);
    expect(await _count(db, 'image_variants'), 2);
    await expectLater(
      db.customStatement('DELETE FROM media_objects'),
      constraint,
    );
  });
  test('rechaza variantes huérfanas y tamaño distinto del objeto', () async {
    await _base(db);
    await _imageRow(db);
    await expectLater(_variant(db), constraint);
    await _object(db);
    await expectLater(_variant(db, image: _other), constraint);
    await expectLater(_variant(db, bytes: 99), constraint);
    await expectLater(_variant(db, hash: 'bad'), constraint);
  });
  test(
    'rechaza original, MIME, dimensiones, cambios y rutas inválidos',
    () async {
      await _base(db);
      await _imageRow(db);
      await _object(db);
      await expectLater(_variant(db, kind: 'original'), constraint);
      await expectLater(_variant(db, mime: 'image/jpeg'), constraint);
      await expectLater(_variant(db, width: 0), constraint);
      await expectLater(_variant(db, height: 0), constraint);
      await expectLater(_variant(db, changes: ' '), constraint);
      await expectLater(
        _variant(db, uri: '../$_mediaHash/portada.webp'),
        constraint,
      );
      await expectLater(
        _variant(db, uri: 'm03//$_mediaHash/portada.webp'),
        constraint,
      );
      await expectLater(
        _variant(db, uri: 'm03/$_mediaHash/miniatura.webp'),
        constraint,
      );
      await _variant(db);
      await expectLater(_variant(db), constraint);
    },
  );
  test('impide cruzar referencias culturales entre paquetes', () async {
    await _base(db);
    await _seed(db, _packageB, section: true);
    await _categoryRow(db);
    await _addStation(db);
    await _imageRow(db);
    await _object(db);
    await expectLater(
      _categoryRow(db, package: _packageB, parent: _category),
      constraint,
    );
    await expectLater(
      _poiRow(db, package: _packageB, category: _category),
      constraint,
    );
    await expectLater(_imageRow(db, package: _packageB), constraint);
    await expectLater(_sourceRow(db, package: _packageB), constraint);
    await expectLater(_variant(db, package: _packageB), constraint);
    await _poiRow(db, package: _packageB);
    await expectLater(_distance(db, package: _packageB), constraint);
  });
  test('conserva objeto compartido al retirar una instantánea', () async {
    await _base(db);
    await _base(db, package: _packageB, section: true);
    await _object(db);
    await _imageRow(db);
    await _imageRow(db, package: _packageB);
    await _variant(db);
    await _variant(db, package: _packageB);
    await db.transaction(() async {
      for (final table in [
        'image_variants',
        'poi_images',
        'pois',
        'municipalities',
        'states',
        'catalog_packages',
      ]) {
        await db.customStatement('DELETE FROM $table WHERE package_id = ?', [
          _packageA,
        ]);
      }
    });
    expect(await _count(db, 'media_objects'), 1);
    expect(await _count(db, 'image_variants'), 1);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    await expectLater(
      db.customStatement('DELETE FROM media_objects'),
      constraint,
    );
  });
  test('revierte lote cultural ante una variante inválida', () async {
    await _base(db);
    await _object(db);
    await expectLater(
      db.transaction(() async {
        await _imageRow(db);
        await _variant(db);
        await _variant(db, kind: 'miniatura', bytes: 99);
      }),
      constraint,
    );
    expect(await _count(db, 'poi_images'), 0);
    expect(await _count(db, 'image_variants'), 0);
    expect(await _count(db, 'pois'), 1);
  });
}
