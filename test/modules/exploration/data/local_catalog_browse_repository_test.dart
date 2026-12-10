import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_map_repository.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/active_catalog_reader.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_browse_repository.dart';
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
