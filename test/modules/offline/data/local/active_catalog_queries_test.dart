import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/data/local/offline_catalog_installer.dart';
import 'package:luum/modules/offline/data/local/active_catalog_reader.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixtures = jsonDecode(
    File('test/fixtures/offline_install_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  fixtures.addAll(
    jsonDecode(
      File('test/fixtures/offline_editorial_cases.json').readAsStringSync(),
    ) as Map<String, dynamic>,
  );
  late Directory root;
  late CatalogDatabase db;
  late OfflineCatalogInstaller installer;
  final policy = OfflineMediaPolicy(
    maxEncodedBytes: 1024 * 1024,
    maxPixels: 100000,
  );
  OfflinePackageMetadata metadata(String key) =>
      OfflinePackageMetadata.fromJson(fixtures[key]['metadata']);
  Future<bool> install(String key) async {
    final file = File.fromUri(root.uri.resolve('$key.zip'));
    await file.writeAsBytes(base64Decode(fixtures[key]['archive'] as String));
    return installer.install(file, metadata(key), policy: policy);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-install-test-');
    db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('catalog.sqlite')),
      ),
    );
    installer = OfflineCatalogInstaller(db, root: root);
  });
  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });
  String getScope(String key) => metadata(key).scopeKey;
  String getPoi() => '00000000-0000-0000-0000-000000000006';
  const category = '00000000-0000-0000-0000-00000000000a';
  const municipality = '00000000-0000-0000-0000-000000000004';
  const section = '00000000-0000-0000-0000-000000000002';
  test('territorio conserva códigos y estado', () async {
    await install('v1');
    final page = (await ActiveCatalogReader(db)
        .municipalities(getScope('v1')))!;
    expect(page.packageId, metadata('v1').id);
    expect(page.items.single.code, '04001');
    expect(page.items.single.stateCode, '04');
    expect(page.items.single.stateName, 'Estado');
  });
  test('categorías activas conservan jerarquía y orden', () async {
    await install('v1');
    final page = (await ActiveCatalogReader(db).categories(getScope('v1')))!;
    expect(page.items.map((e) => e.slug), ['cultura', 'subcategoria']);
    expect(page.items.last.parentId, category);
  });
  test('tramos y estaciones conservan significado cartográfico', () async {
    await install('v1');
    final reader = ActiveCatalogReader(db);
    final sections = (await reader.sections(getScope('v1')))!;
    expect(sections.items.single.operation, 'no_verificado');
    final stations = (await reader.stations(getScope('v1'), section))!;
    expect(stations.items.single.editorialOrder, 1);
    expect(
      stations.items.single.pointRole,
      'referencia_cartografica_no_acceso',
    );
  });
  test(
    'consulta general conserva el paquete fijado y permite paginar',
    () async {
      await install('otherScope');
      final reader = ActiveCatalogReader(db);
      final system = metadata('otherScope');
      final geometries = (await reader.sectionGeometry(
        system.scopeKey,
        null,
        expectedPackageId: system.id,
      ))!;
      expect(geometries.items, isNotEmpty);
      expect(geometries.packageId, system.id);
      final stations = (await reader.stations(
        system.scopeKey,
        null,
        limit: 1,
      ))!;
      expect(stations.items, isNotEmpty);
      expect(stations.packageId, system.id);
      final second = (await reader.stations(
        system.scopeKey,
        null,
        limit: 1,
        offset: 1,
      ))!;
      expect(second.items.any((s) => s.id == stations.items.first.id), isFalse);
    },
  );

  test('búsqueda literal y filtros combinados', () async {
    await install('v1');
    final reader = ActiveCatalogReader(db);
    final scope = getScope('v1');
    expect(
      (await reader.places(
        scope,
        query: ' SITIO ',
        categoryId: category,
        municipalityId: municipality,
      ))!.places.single.name,
      'Sitio de prueba',
    );
    expect((await reader.places(scope, query: '%'))!.places, isEmpty);
    expect((await reader.places(scope, query: "' OR 1=1 --"))!.places, isEmpty);
    expect(
      (await reader.places(scope, categoryId: 'missing'))!.places,
      isEmpty,
    );
    await expectLater(
      reader.places(scope, query: List.filled(121, 'x').join()),
      throwsArgumentError,
    );
  });
  test('ficha cultural conserva estados y referencias territoriales', () async {
    await install('v1');
    final reader = ActiveCatalogReader(db);
    final detail = (await reader.detail(
      getScope('v1'),
      getPoi(),
    ))!.items.single;
    expect(detail.municipalityName, 'Municipio');
    expect(detail.stateName, 'Estado');
    expect(detail.categoryName, 'Cultura');
    expect(detail.accessType, 'no_verificado');
    expect(detail.place.accessStatus, 'pendiente');
    expect((await reader.detail(getScope('v1'), 'missing'))!.items, isEmpty);
  });
  test(
    'consulta editorial explícita es/en sin inventar traducciones',
    () async {
      await install('v1');
      await install('editorial');
      final reader = ActiveCatalogReader(db);
      final scope = getScope('editorial');
      final initial = (await reader.detail(scope, getPoi()))!.items.single;
      expect(initial.translation!.language, 'es');
      expect(
        initial.translation!.description,
        'Descripción sintética aprobada.',
      );
      final missing = (await reader.detail(
        scope,
        getPoi(),
        language: 'en',
      ))!.items.single;
      expect(missing.translation, isNull);
      expect(missing.place.id, initial.place.id);
      // Synthetic English record only in this temporary test database.
      await db.customStatement(
        'INSERT INTO poi_translations (package_id, poi_id, language, name, description) VALUES (?, ?, ?, ?, ?)',
        [
          metadata('editorial').id,
          getPoi(),
          'en',
          'Test place',
          'Approved test description.',
        ],
      );
      final english = (await reader.detail(
        scope,
        getPoi(),
        language: 'en',
      ))!.items.single;
      expect(english.translation!.language, 'en');
      expect(english.translation!.name, 'Test place');
      expect(english.translation!.description, 'Approved test description.');
      expect(english.place.id, initial.place.id);
      expect(
        (await reader.detail(
          scope,
          getPoi(),
          language: 'es',
        ))!.items.single.translation!.description,
        initial.translation!.description,
      );
    },
  );
  test(
    'rechaza idioma no admitido y conserva verificación de instantánea',
    () async {
      await install('v1');
      final reader = ActiveCatalogReader(db);
      await expectLater(
        reader.detail(getScope('v1'), getPoi(), language: 'fr'),
        throwsArgumentError,
      );
      final oldId = metadata('v1').id;
      await install('editorial');
      await expectLater(
        reader.detail(
          getScope('editorial'),
          getPoi(),
          language: 'en',
          expectedPackageId: oldId,
        ),
        throwsA(isA<ActiveSnapshotChanged>()),
      );
    },
  );
  test('fuentes conservan referencia y ausencia de URL', () async {
    await install('v1');
    final source = (await ActiveCatalogReader(
      db,
    ).sources(getScope('v1'), getPoi()))!.items.single;
    expect(source.title, 'Fuente sintética');
    expect(source.url, isNull);
    expect(source.reference, 'Prueba');
  });
  test('distancia real sin recomendación de acceso', () async {
    await install('v1');
    final distance = (await ActiveCatalogReader(
      db,
    ).distances(getScope('v1'), getPoi()))!.items.single;
    expect(distance.directMeters, 123.5);
    expect(distance.meaning, 'distancia_geodesica_no_recorrido');
    expect(distance.recommended, isFalse);
  });
  test(
    'variantes incluyen atribución y hash sin duplicar significado',
    () async {
      await install('v1');
      final page = (await ActiveCatalogReader(db)
          .images(getScope('v1'), getPoi()))!;
      expect(page.items.map((e) => e.kind).toSet(), {'portada', 'miniatura'});
      expect(page.items.map((e) => e.sha256).toSet(), hasLength(1));
      expect(page.items.first.attribution, 'Prueba');
      expect(page.items.first.license, 'CC0');
      expect(page.items.first.width, 3);
      expect(() => page.items.clear(), throwsUnsupportedError);
    },
  );
  test(
    'rechaza lectura de instantánea obsoleta después de actualización',
    () async {
      await install('v1');
      final reader = ActiveCatalogReader(db);
      final page = (await reader.places(getScope('v1')))!;
      await install('v2');
      await expectLater(
        reader.detail(
          getScope('v2'),
          getPoi(),
          expectedPackageId: page.packageId,
        ),
        throwsA(isA<ActiveSnapshotChanged>()),
      );
      expect(
        (await reader.detail(
          getScope('v2'),
          getPoi(),
          expectedPackageId: metadata('v2').id,
        ))!.items.single.place.name,
        'Sitio de prueba actualizado',
      );
    },
  );
  test('ausencia, paginación y aislamiento se mantienen', () async {
    final reader = ActiveCatalogReader(db);
    expect(await reader.sections(getScope('v1')), isNull);
    await install('v1');
    expect(await reader.sections('missing'), isNull);
    expect(
      (await reader.municipalities(getScope('v1'), offset: 1))!.items,
      isEmpty,
    );
    await expectLater(
      reader.images(getScope('v1'), getPoi(), limit: 101),
      throwsRangeError,
    );
    await install('otherScope');
    expect(
      (await reader.municipalities(getScope('otherScope')))!.packageId,
      metadata('otherScope').id,
    );
  });
}
