import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_map_repository.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart'
    show CatalogDatabase;
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/active_catalog_reader.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_browse_repository.dart';
import 'package:luum/modules/exploration/data/local/local_catalog_media_locator.dart';
import 'package:luum/modules/exploration/presentation/models/exploration_view_data.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixtures = jsonDecode(
    File('test/fixtures/offline_install_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final policy = OfflineMediaPolicy(
    maxEncodedBytes: 1024 * 1024,
    maxPixels: 100000,
  );
  late Directory root;
  late CatalogDatabase db;
  late CatalogExplorationCoordinator coordinator;
  OfflinePackageMetadata metadata(String key) =>
      OfflinePackageMetadata.fromJson(fixtures[key]['metadata']);
  final scope = metadata('v1').scopeKey;
  const poi = '00000000-0000-0000-0000-000000000006';
  Future<bool> install(String key) async {
    final file = File.fromUri(root.uri.resolve('$key.zip'));
    await file.writeAsBytes(base64Decode(fixtures[key]['archive'] as String));
    return coordinator.install(file, metadata(key), policy: policy);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-coordinator-test-');
    db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('catalog.sqlite')),
      ),
    );
    coordinator = CatalogExplorationCoordinator(db, root: root);
  });
  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });
  LocalCatalogBrowseRepository repo() => LocalCatalogBrowseRepository(
    coordinator,
    scopeKey: scope,
    packageId: metadata('v1').id,
  );
  test(
    'portada aprobada se resuelve por hash desde la instantánea instalada',
    () async {
      await install('v1');
      final page = await repo().home(query: '', limit: 50, offset: 0);
      final locator = LocalCatalogMediaLocator(root);
      final cover = page.places.places.single.cover!;
      final card = HomeViewData.fromCatalog(page, media: locator).places.single;
      expect(card.cover!.uri, locator.locate(cover.coverSha256));
      expect(card.thumbnail!.uri, locator.locate(cover.thumbnailSha256));
      expect(await File.fromUri(card.cover!.uri).exists(), isTrue);
      expect(card.cover!.license, isNotEmpty);
      expect(HomeViewData.fromCatalog(page).places.single.cover, isNull);
    },
  );
  test(
    'ficha resuelve portada aprobada y no acepta hashes que sean rutas',
    () async {
      await install('v1');
      final locator = LocalCatalogMediaLocator(root);
      final detail = (await repo().detail(poi))!;
      final model = DetailViewData.fromCatalog(detail, media: locator);
      expect(model.image, isNotNull);
      expect(await File.fromUri(model.image!.uri).exists(), isTrue);
      expect(locator.locate('../catalog.sqlite'), isNull);
      expect(locator.locate(List.filled(64, 'A').join()), isNull);
    },
  );
  test('repositorio consulta SQLite con búsqueda y filtro literal', () async {
    await install('v1');
    final repository = repo();
    final page = await repository.home(query: 'Sitio', limit: 50, offset: 0);
    expect(page.places.places.single.id, poi);
    final empty = await repository.home(
      query: 'Sitio',
      categoryId: 'missing',
      limit: 50,
      offset: 0,
    );
    expect(empty.places.places, isEmpty);
    final next = await repository.home(query: '', limit: 1, offset: 1);
    expect(next.places.places, isEmpty);
  });
  test(
    'paginación exacta no anuncia una página vacía cuando el límite coincide',
    () async {
      await install('v1');
      final page = await repo().home(query: '', limit: 1, offset: 0);
      expect(page.places.places, hasLength(1));
      expect(page.places.hasNext, isFalse);
      expect(HomeViewData.fromCatalog(page).hasNext, isFalse);
    },
  );
  test('paginación detecta una fila adicional sin devolverla', () async {
    await install('v1');
    // Test-only second row in the synthetic SQLite fixture.
    await db.customStatement(
      'INSERT INTO pois (package_id,id,municipality_id,slug,name,category_id,location_type,access_type,access_status,verification,publication,priority,longitude,latitude) '
      'SELECT package_id,?,municipality_id,?, ?,category_id,location_type,access_type,access_status,verification,publication,priority,longitude,latitude '
      'FROM pois WHERE id = ?',
      ['00000000-0000-0000-0000-000000000099', 'segundo', 'ZZZ de prueba', poi],
    );
    final reader = ActiveCatalogReader(db);
    final first = (await reader.places(scope, limit: 1))!;
    final second = (await reader.places(scope, limit: 1, offset: 1))!;
    expect(first.places, hasLength(1));
    expect(first.hasNext, isTrue);
    expect(second.places, hasLength(1));
    expect(second.hasNext, isFalse);
    expect(first.places.single.id, isNot(second.places.single.id));
  });
  test(
    'búsqueda literal normaliza vocales españolas y distingue ñ de n',
    () async {
      await install('v1');
      await db.customStatement('UPDATE pois SET name = ? WHERE id = ?', [
        'Árbol de Ñandú y pingüino',
        poi,
      ]);
      final reader = ActiveCatalogReader(db);
      for (final text in ['arbol', 'ÑANDU', 'PINGUINO', 'ÁRBOL']) {
        expect(
          (await reader.places(scope, query: text))!.places.single.id,
          poi,
        );
      }
      for (final text in ['nandu', '%', '_']) {
        expect((await reader.places(scope, query: text))!.places, isEmpty);
      }
    },
  );
  test(
    'selector usa municipios de la instantánea y consulta SQLite sin sesión',
    () async {
      await install('v1');
      final repository = repo();
      final initial = await repository.home(query: '', limit: 50, offset: 0);
      final controller = ExplorationPreviewController(
        repository: repository,
        initialHome: initial,
      );
      addTearDown(controller.dispose);
      final municipality = controller.territoryOptions.keys.single;
      controller.selectAvailableMunicipality('missing');
      expect(controller.municipality, isNull);
      controller.selectAvailableMunicipality(municipality);
      await controller.drained;
      expect(controller.municipality, municipality);
      expect(controller.territory, controller.territoryOptions[municipality]);
      expect(controller.home!.places.single.id, poi);
      expect(controller.error, isNull);
      expect(controller.isEditorial, isFalse);
      controller.selectAvailableMunicipality(null);
      await controller.drained;
      expect(controller.municipality, isNull);
      expect(controller.isEditorial, isTrue);
      expect(controller.home!.places.single.id, poi);
    },
  );
  test('repositorio abre ficha bajo demanda y distingue ausencia', () async {
    await install('v1');
    final repository = repo();
    expect((await repository.detail(poi))!.place.place.id, poi);
    expect(await repository.detail('missing'), isNull);
  });
  test('sesión fijada rechaza una activación nueva', () async {
    await install('v1');
    final repository = repo();
    await install('v2');
    await expectLater(
      repository.home(query: '', limit: 50, offset: 0),
      throwsA(isA<ActiveSnapshotChanged>()),
    );
    await expectLater(
      repository.detail(poi),
      throwsA(isA<ActiveSnapshotChanged>()),
    );
  });
  test(
    'adaptador espacial usa filtros y mantiene estaciones del tramo',
    () async {
      await install('v1');
      final map = LocalCatalogMapRepository(
        coordinator,
        scopeKey: scope,
        packageId: metadata('v1').id,
        sectionId: '00000000-0000-0000-0000-000000000002',
      );
      final bounds = GeoBounds(west: -91, south: 16, east: -89, north: 18);
      final full = await map.viewport(bounds);
      expect(full.places.places.single.id, poi);
      final filtered = await map.viewport(bounds, categoryId: 'missing');
      expect(filtered.places.places, isEmpty);
      expect(filtered.stations.items, hasLength(1));
      expect(filtered.section.packageId, full.places.packageId);
    },
  );
  test(
    'adaptador espacial rechaza versión activada después de abrir',
    () async {
      await install('v1');
      final map = LocalCatalogMapRepository(
        coordinator,
        scopeKey: scope,
        packageId: metadata('v1').id,
        sectionId: '00000000-0000-0000-0000-000000000002',
      );
      await install('v2');
      await expectLater(
        map.viewport(GeoBounds(west: -91, south: 16, east: -89, north: 18)),
        throwsA(isA<ActiveSnapshotChanged>()),
      );
    },
  );
}
