import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart'
    show CatalogDatabase;
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_reload.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/application/catalog_reload.dart';

import 'dart:async';

import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/binary_cancellation.dart';
import 'package:luum/modules/exploration/application/catalog_update_flow.dart';
import 'package:luum/modules/offline/data/local/offline_package_download_service.dart';
import 'package:luum/modules/offline/data/remote/offline_package_binary_data_source.dart';
import 'package:luum/modules/offline/data/remote/offline_package_remote_data_source.dart';

import '../../../../tool/fixtures/demo_offline_inventory_client.dart';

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
  Future<void> install(String key) async {
    final file = File.fromUri(root.uri.resolve('$key.zip'));
    await file.writeAsBytes(base64Decode(fixtures[key]['archive'] as String));
    await coordinator.install(file, metadata(key), policy: policy);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-status-test-');
    db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('catalog.sqlite')),
      ),
    );
    coordinator = CatalogExplorationCoordinator(db, root: root);
  });
  tearDown(() async {
    await coordinator.drained;
    await db.close();
    await root.delete(recursive: true);
  });

  final bounds = GeoBounds(west: -91, south: 16, east: -89, north: 18);
  LocalCatalogReload loader() => LocalCatalogReload(
    coordinator,
    scopeKey: scope,
    sectionId: metadata('v1').sectionId,
  );

  test('sin catálogo activo devuelve ausencia', () async {
    expect(await loader().read(bounds), isNull);
  });

  test(
    'reabre la versión activa y ambos repositorios quedan fijados',
    () async {
      await install('v1');
      final initial = (await loader().read(bounds))!;
      expect(initial.home.places.packageId, metadata('v1').id);
      await install('v2');
      final updated = (await loader().read(bounds))!;
      expect(updated.home.places.packageId, metadata('v2').id);
      expect(updated.viewport!.stations.packageId, metadata('v2').id);
      expect(updated.viewport!.section.packageId, metadata('v2').id);
      expect(
        (await updated.repository.home(
          query: '',
          limit: 50,
          offset: 0,
        )).places.packageId,
        metadata('v2').id,
      );
      expect(
        (await updated.mapRepository!.viewport(bounds)).places.packageId,
        metadata('v2').id,
      );
    },
  );

  test('alcance sistema abre mapa sin seleccionar un tramo', () async {
    await install('v1');
    await install('otherScope');
    final system = metadata('otherScope');
    final result = (await LocalCatalogReload(
      coordinator, scopeKey: system.scopeKey, sectionId: null,
    ).read(bounds))!;
    expect(result.home.places.packageId, system.id);
    expect(result.viewport!.section.packageId, system.id);
    expect(result.viewport!.stations.packageId, system.id);
    expect(result.viewport!.section.items, isNotEmpty);
    expect(result.mapRepository, isNotNull);
    expect((await loader().read(bounds))!.home.places.packageId, metadata('v1').id);
  });

  test('rollback reabre versión anterior sin mezclar proyecciones', () async {
    await install('v1');
    await install('v2');
    await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
    final result = (await loader().read(bounds))!;
    expect(result.home.places.version, '1');
    expect(result.viewport!.places.version, '1');
  });

  test('controlador recarga sin reiniciar y restablece los filtros', () async {
    await install('v1');
    final initial = (await loader().read(bounds))!;
    final c = ExplorationPreviewController(
      repository: initial.repository,
      mapRepository: initial.mapRepository,
      initialBounds: bounds,
      initialHome: initial.home,
      initialViewport: initial.viewport,
      reloader: loader().read,
    );
    addTearDown(c.dispose);
    c.selectCategory('missing');
    await c.drained;
    expect(c.home!.places, isEmpty);
    await install('v2');
    await c.reloadCatalog();
    expect(c.home!.version, '2');
    expect(c.viewport!.places.version, '2');
    expect(c.category, isNull);
    expect(c.canRead, isTrue);
    c.retry();
    await c.drained;
    expect(c.home!.version, '2');
  });

  test('un fallo elimina ambas proyecciones y permite reintentar', () async {
    await install('v1');
    final initial = (await loader().read(bounds))!;
    var fail = true;
    final c = ExplorationPreviewController(
      repository: initial.repository,
      mapRepository: initial.mapRepository,
      initialBounds: bounds,
      initialHome: initial.home,
      initialViewport: initial.viewport,
      reloader: (bounds) async {
        if (fail) {
          throw StateError('test');
        }
        return loader().read(bounds);
      },
    );
    addTearDown(c.dispose);
    await c.reloadCatalog();
    expect(c.home, isNull);
    expect(c.viewport, isNull);
    expect(c.canRead, isFalse);
    expect(c.canReload, isTrue);
    fail = false;
    await c.reloadCatalog();
    expect(c.canRead, isTrue);
    expect(c.home!.version, '1');
  });

  test(
    'recarga excluye otro intento y no aplica respuesta tras dispose',
    () async {
      final pending = Completer<CatalogReload?>();
      var calls = 0;
      final c = ExplorationPreviewController(
        reloader: (_) {
          calls++;
          return pending.future;
        },
      );
      final first = c.reloadCatalog();
      await c.reloadCatalog();
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
      expect(c.canRead, isFalse);
      c.dispose();
      pending.complete(null);
      await first;
    },
  );

  test(
    'actualización por transporte sintético instala v2 y recarga ambas vistas',
    () async {
      await install('v1');
      final initial = (await loader().read(bounds))!;
      final c = ExplorationPreviewController(
        repository: initial.repository,
        mapRepository: initial.mapRepository,
        initialBounds: bounds,
        initialHome: initial.home,
        initialViewport: initial.viewport,
        reloader: loader().read,
      );
      addTearDown(c.dispose);
      final remote = DemoOfflineUpdateClient(
        fixtures['v2']['metadata'] as Map<String, dynamic>,
        base64Decode(fixtures['v2']['archive'] as String),
      );
      final inventory = OfflinePackageRemoteDataSource(remote);
      final downloader = OfflinePackageDownloadService(
        OfflinePackageBinaryDataSource(remote),
        root: root,
      );
      final flow = CatalogUpdateFlow(
        install: (selected, cancellation, progress) {
          expect(c.canRead, isFalse);
          expect(c.home, isNull);
          return coordinator.installPublished(
            selected,
            inventory: inventory,
            downloader: downloader,
            policy: policy,
            maxDownloadBytes: 1024 * 1024,
            cancellation: cancellation,
            onProgress: progress,
          );
        },
        reload: (action) => c.reloadCatalog(beforeReload: action),
        isDisplayed: (selected) =>
            c.canRead && c.home?.packageId == selected.id,
      );
      final progress = <int>[];
      expect(
        await flow.apply(
          metadata('v2'),
          BinaryCancellation(),
          (p) => progress.add(p.writtenBytes),
        ),
        CatalogUpdateOutcome.refreshed,
      );
      expect(progress.last, metadata('v2').bytes);
      expect(c.home!.packageId, metadata('v2').id);
      expect(c.viewport!.places.packageId, metadata('v2').id);
    },
  );

  test('cancelación mantiene v1 y recupera las proyecciones', () async {
    await install('v1');
    final initial = (await loader().read(bounds))!;
    final c = ExplorationPreviewController(
      repository: initial.repository,
      mapRepository: initial.mapRepository,
      initialBounds: bounds,
      initialHome: initial.home,
      initialViewport: initial.viewport,
      reloader: loader().read,
    );
    addTearDown(c.dispose);
    final remote = DemoOfflineUpdateClient(
      fixtures['v2']['metadata'] as Map<String, dynamic>,
      base64Decode(fixtures['v2']['archive'] as String),
    );
    final flow = CatalogUpdateFlow(
      install: (selected, cancellation, progress) =>
          coordinator.installPublished(
            selected,
            inventory: OfflinePackageRemoteDataSource(remote),
            downloader: OfflinePackageDownloadService(
              OfflinePackageBinaryDataSource(remote),
              root: root,
            ),
            policy: policy,
            maxDownloadBytes: 1024 * 1024,
            cancellation: cancellation,
            onProgress: progress,
          ),
      reload: (action) => c.reloadCatalog(beforeReload: action),
      isDisplayed: (_) => false,
    );
    final cancellation = BinaryCancellation();
    await expectLater(
      flow.apply(metadata('v2'), cancellation, (p) {
        if (p.writtenBytes > 0) {
          cancellation.cancel();
        }
      }),
      throwsA(
        isA<ApiFailure>().having(
          (e) => e.kind,
          'kind',
          ApiFailureKind.cancelled,
        ),
      ),
    );
    expect(c.home!.packageId, metadata('v1').id);
    expect(c.viewport!.places.packageId, metadata('v1').id);
    expect(c.canRead, isTrue);
  });

  test(
    'instalación confirmada con fallo de recarga no se declara visible',
    () async {
      await install('v1');
      final initial = (await loader().read(bounds))!;
      final c = ExplorationPreviewController(
        repository: initial.repository,
        mapRepository: initial.mapRepository,
        initialBounds: bounds,
        initialHome: initial.home,
        initialViewport: initial.viewport,
        reloader: (_) async {
          throw StateError('test');
        },
      );
      addTearDown(c.dispose);
      final flow = CatalogUpdateFlow(
        install: (_, _, _) async {
          await install('v2');
          return (activated: true, cleanupError: null);
        },
        reload: (action) => c.reloadCatalog(beforeReload: action),
        isDisplayed: (_) => c.canRead,
      );
      expect(
        await flow.apply(metadata('v2'), BinaryCancellation(), (_) {}),
        CatalogUpdateOutcome.reloadRequired,
      );
      expect(c.home, isNull);
      expect(c.viewport, isNull);
      expect(
        (await coordinator.home(scope))!.places.packageId,
        metadata('v2').id,
      );
    },
  );
}
