import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/exploration/presentation/models/exploration_view_data.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/offline_catalog_installer.dart';
import 'package:luum/modules/offline/data/local/offline_catalog_validator.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixtures = jsonDecode(
    File('test/fixtures/offline_install_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  fixtures.addAll(jsonDecode(
    File('test/fixtures/offline_editorial_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>);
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

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');
  Future<String?> active() async =>
      (await db
              .customSelect('SELECT active_package_id FROM catalog_heads')
              .getSingleOrNull())
          ?.readNullable<String>('active_package_id');
  Matcher failure(String stage) =>
      isA<OfflineInstallFailure>().having((e) => e.stage, 'stage', stage);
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
  test('ficha editorial lee solo la traducción del paquete activo', () async {
    const poi = '00000000-0000-0000-0000-000000000006';
    final coordinator = CatalogExplorationCoordinator(db, root: root);
    Future<DetailViewData> detail(String key) async {
      final record = metadata(key);
      final value = await coordinator.detail(
        record.scopeKey,
        poi,
        expectedPackageId: record.id,
      );
      return DetailViewData.fromCatalog(value!);
    }

    await install('v1');
    expect((await detail('v1')).description, isNull);
    await install('editorial');
    final approved = await detail('editorial');
    expect(approved.description, 'Descripción sintética aprobada.');
    expect(approved.visitInfo, 'Consulta las condiciones locales.');
    expect(approved.relevance, isNull);
    expect(approved.recommendations, isNull);
    await installer.rollback(metadata('editorial').scopeKey,
        expectedActiveId: metadata('editorial').id);
    expect((await detail('v1')).description, isNull);
  });
  test('instala todas las proyecciones y comparte variantes por SHA', () async {
    expect(await install('v1'), isTrue);
    expect(await active(), metadata('v1').id);
    for (final table in [
      'systems',
      'sections',
      'stations',
      'section_stations',
      'states',
      'municipalities',
      'pois',
      'poi_sources',
      'poi_images',
      'poi_station_distances',
    ]) {
      expect(await count(table), 1, reason: table);
    }
    expect(await count('categories'), 2);
    expect(await count('image_variants'), 2);
    expect(await count('media_objects'), 1);
    final distance = await db
        .customSelect('SELECT direct_meters FROM poi_station_distances')
        .getSingle();
    expect(distance.read<double>('direct_meters'), 123.5);
    final objects = Directory.fromUri(root.uri.resolve('media/objects/'));
    expect(await objects.list().length, 1);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
  test('repetición idéntica no duplica filas', () async {
    await install('v1');
    expect(await install('v1'), isFalse);
    expect(await count('catalog_packages'), 1);
    expect(await count('pois'), 1);
  });
  test('actualización conserva la instantánea anterior', () async {
    await install('v1');
    expect(await install('v2'), isTrue);
    final head = await db
        .customSelect('SELECT * FROM catalog_heads')
        .getSingle();
    expect(head.read<String>('active_package_id'), metadata('v2').id);
    expect(head.read<String>('previous_package_id'), metadata('v1').id);
    expect(head.read<String>('highest_activated_version'), '2');
    expect(await count('pois'), 2);
    expect(await count('media_objects'), 1);
  });
  test('versiones se comparan numéricamente', () async {
    await install('v2');
    await install('v10');
    expect(await active(), metadata('v10').id);
    await expectLater(install('v2'), throwsA(failure('downgrade')));
  });
  test('rechaza descenso y conserva puntero', () async {
    await install('v2');
    await expectLater(install('v1'), throwsA(failure('downgrade')));
    expect(await active(), metadata('v2').id);
    expect(await count('catalog_packages'), 1);
  });
  test('rechaza conflicto de versión', () async {
    await install('v1');
    await expectLater(install('conflict'), throwsA(failure('versionConflict')));
    expect(await active(), metadata('v1').id);
  });
  test('aislamiento de alcance de sistema y tramo', () async {
    await install('v1');
    await install('otherScope');
    expect(await count('catalog_heads'), 2);
    expect(await count('catalog_packages'), 2);
    expect(await count('media_objects'), 1);
  });
  test('imagen inválida no activa ni promueve objetos', () async {
    await expectLater(
      install('invalid'),
      throwsA(isA<OfflineCatalogFailure>()),
    );
    expect(await count('catalog_packages'), 0);
    expect(await count('catalog_heads'), 0);
    expect(
      await Directory.fromUri(root.uri.resolve('media/objects/')).exists(),
      isFalse,
    );
  });
  test('objeto alterado no se reutiliza ni se sobreescribe', () async {
    await install('v1');
    final objects = Directory.fromUri(root.uri.resolve('media/objects/'));
    final file = await objects.list().first as File;
    final bytes = await file.readAsBytes();
    bytes[0] ^= 1;
    await file.writeAsBytes(bytes, flush: true);
    await expectLater(install('v2'), throwsA(failure('mediaObject')));
    expect(await active(), metadata('v1').id);
    expect(await file.readAsBytes(), bytes);
  });
  test(
    'fallo SQLite durante inserción revierte todas las filas nuevas',
    () async {
      await install('v1');
      await db.customStatement(
        "CREATE TRIGGER fail_poi BEFORE INSERT ON pois BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
      );
      await expectLater(install('v2'), throwsA(anything));
      expect(await active(), metadata('v1').id);
      expect(await count('catalog_packages'), 1);
      expect(await count('pois'), 1);
      expect(await count('categories'), 2);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    },
  );
  test('la instalación exitosa persiste al reabrir la base', () async {
    await install('v1');
    await db.close();
    db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('catalog.sqlite')),
      ),
    );
    expect(await active(), metadata('v1').id);
    expect(await count('pois'), 1);
  });
  // Reproduce the original schema 2 control table and remove the v3 table.
  Future<void> legacyControl(int version) async {
    await db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await db.transaction(() async {
        await db.customStatement('DROP TABLE poi_translations');
        await db.customStatement(
          File('test/fixtures/catalog_packages_v2.sql').readAsStringSync(),
        );
        await db.customStatement(
          'INSERT INTO catalog_packages_fixture SELECT * FROM catalog_packages',
        );
        await db.customStatement('DROP TABLE catalog_packages');
        await db.customStatement(
          'ALTER TABLE catalog_packages_fixture RENAME TO catalog_packages',
        );
        expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
        await db.customStatement('PRAGMA user_version = $version');
      });
    } finally {
      await db.customStatement('PRAGMA foreign_keys = ON');
    }
  }

  test('instala esquema 2 y aísla traducciones de la instantánea anterior', () async {
    await install('v1');
    expect(await install('editorial'), isTrue);
    expect(await install('editorial'), isFalse);
    expect(await count('poi_translations'), 1);
    final row = await db.customSelect('SELECT * FROM poi_translations').getSingle();
    expect(row.read<String>('description'), 'Descripción sintética aprobada.');
    expect(row.read<String>('package_id'), metadata('editorial').id);
    expect(row.read<String>('language'), 'es');
    expect(await count('media_objects'), 1);
    await installer.rollback(metadata('editorial').scopeKey,
        expectedActiveId: metadata('editorial').id);
    expect(await active(), metadata('v1').id);
    final activeTranslations = await db.customSelect(
      'SELECT t.* FROM poi_translations t JOIN catalog_heads h '
      'ON h.active_package_id = t.package_id',
    ).get();
    expect(activeTranslations, isEmpty);
  });
  for (final key in ['duplicate', 'wrongPoi', 'withoutSource', 'oversized',
      'v1WithTranslations', 'v2MissingTranslations']) {
    test('rechaza traducciones inválidas: $key', () async {
      await install('v1');
      await expectLater(install(key), throwsA(isA<OfflineCatalogFailure>()));
      expect(await active(), metadata('v1').id);
      expect(await count('catalog_packages'), 1);
      expect(await count('poi_translations'), 0);
    });
  }
  test('fallo al insertar traducción revierte el nuevo paquete completo', () async {
    await install('v1');
    await db.customStatement(
      "CREATE TRIGGER fail_translation BEFORE INSERT ON poi_translations "
      "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
    );
    await expectLater(install('editorial'), throwsA(anything));
    expect(await active(), metadata('v1').id);
    expect(await count('catalog_packages'), 1);
    expect(await count('pois'), 1);
    expect(await count('poi_translations'), 0);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
  test('esquema 2 admite lista de traducciones vacía', () async {
    expect(await install('emptyTranslations'), isTrue);
    expect(await count('poi_translations'), 0);
  });
  test('migra v2 a v3 conservando los dos punteros y el máximo activado', () async {
    await install('v1');
    await install('v2');
    await legacyControl(2);
    await db.close();
    db = CatalogDatabase(SqliteConnection.openFile(
      File.fromUri(root.uri.resolve('catalog.sqlite')),
    ));
    installer = OfflineCatalogInstaller(db, root: root);
    final head = await db.customSelect('SELECT * FROM catalog_heads').getSingle();
    expect(head.read<String>('active_package_id'), metadata('v2').id);
    expect(head.read<String>('previous_package_id'), metadata('v1').id);
    expect(head.read<String>('highest_activated_version'), '2');
    expect(await count('pois'), 2);
    expect(await count('media_objects'), 1);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    expect(await install('editorial'), isTrue);
    expect(await count('poi_translations'), 1);
  });
  test('migra esquema v1 a v3 sin perder el catálogo activo ni distancias', () async {
    await install('v1');
    await db.transaction(() async {
      await db.customStatement(
        'UPDATE poi_station_distances SET direct_meters = 0',
      );
      await db.customStatement(
        'ALTER TABLE poi_station_distances RENAME TO distances_fixture_v2',
      );
      // Reproducción explícita de la restricción v1 observada en Windows.
      await db.customStatement("""CREATE TABLE poi_station_distances (
  package_id TEXT NOT NULL REFERENCES catalog_packages (package_id),
  poi_id TEXT NOT NULL,
  station_id TEXT NOT NULL,
  station_name TEXT NOT NULL CHECK (length(trim(station_name)) > 0),
  direct_meters REAL NOT NULL CHECK (typeof(direct_meters) IN ('integer', 'real') AND direct_meters >= 0 AND direct_meters <= 0.0),
  verification TEXT NOT NULL CHECK (length(trim(verification)) > 0),
  meaning TEXT NOT NULL CHECK (meaning = 'distancia_geodesica_no_recorrido'),
  recommended INTEGER NOT NULL CHECK (recommended = 0),
  PRIMARY KEY (package_id, poi_id, station_id),
  FOREIGN KEY (package_id, poi_id) REFERENCES pois (package_id, id),
  FOREIGN KEY (package_id, station_id) REFERENCES stations (package_id, id)
)""");
      await db.customStatement(
        'INSERT INTO poi_station_distances SELECT * FROM distances_fixture_v2',
      );
      await db.customStatement('DROP TABLE distances_fixture_v2');
      await db.customStatement(
        'CREATE INDEX distances_by_station ON poi_station_distances (package_id, station_id, direct_meters)',
      );
    });
    await legacyControl(1);
    await expectLater(
      db.customStatement(
        'UPDATE poi_station_distances SET direct_meters = 123.5',
      ),
      throwsA(anything),
    );
    expect(await active(), metadata('v1').id);
    await db.close();
    db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('catalog.sqlite')),
      ),
    );
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);
    expect(await active(), metadata('v1').id);
    expect(await count('catalog_packages'), 1);
    expect(await count('media_objects'), 1);
    expect(await count('pois'), 1);
    expect(await count('poi_station_distances'), 1);
    final original = await db
        .customSelect('SELECT direct_meters FROM poi_station_distances')
        .getSingle();
    expect(original.read<double>('direct_meters'), 0.0);
    await db.customStatement(
      'UPDATE poi_station_distances SET direct_meters = 123.5',
    );
    final positive = await db
        .customSelect('SELECT direct_meters FROM poi_station_distances')
        .getSingle();
    expect(positive.read<double>('direct_meters'), 123.5);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);
    final indices = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'distances_by_station'",
        )
        .get();
    expect(indices, hasLength(1));
    final integrity = await db
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    expect(integrity.read<String>('integrity_check'), 'ok');
    await db.close();
    db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('catalog.sqlite')),
      ),
    );
    final reopened = await db
        .customSelect('SELECT direct_meters FROM poi_station_distances')
        .getSingle();
    expect(reopened.read<double>('direct_meters'), 123.5);
    expect(await active(), metadata('v1').id);
  });
}
