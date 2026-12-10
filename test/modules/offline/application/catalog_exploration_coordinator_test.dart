import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/active_catalog_reader.dart';
import 'package:luum/modules/offline/data/local/offline_catalog_installer.dart'
    show OfflineInstallFailure;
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
  test('ausencia de catálogo diferenciada de una página vacía', () async {
    expect(await coordinator.home(scope), isNull);
    await install('v1');
    final result = (await coordinator.home(scope, query: 'sin coincidencia'))!;
    expect(result.places.places, isEmpty);
    expect(result.categories.items, isNotEmpty);
  });
  test('Inicio compuesto conserva un único snapshot', () async {
    await install('v1');
    final home = (await coordinator.home(scope))!;
    expect(home.places.packageId, metadata('v1').id);
    expect(home.categories.packageId, home.places.packageId);
    expect(home.municipalities.packageId, home.places.packageId);
    expect(home.places.places.single.name, 'Sitio de prueba');
  });
  test('ficha compuesta conserva fuentes, distancia y atribución', () async {
    await install('v1');
    final detail = (await coordinator.detail(
      scope,
      poi,
      expectedPackageId: metadata('v1').id,
    ))!;
    expect(detail.sources.packageId, detail.packageId);
    expect(detail.distances.packageId, detail.packageId);
    expect(detail.images.packageId, detail.packageId);
    expect(detail.distances.items.single.directMeters, 123.5);
    expect(detail.images.items.first.attribution, 'Prueba');
    expect(detail.place.place.accessStatus, 'pendiente');
  });
  test('selección anterior no se mezcla tras actualización', () async {
    await install('v1');
    await install('v2');
    await expectLater(
      coordinator.detail(scope, poi, expectedPackageId: metadata('v1').id),
      throwsA(isA<ActiveSnapshotChanged>()),
    );
    expect(
      (await coordinator.home(scope))!.places.places.single.name,
      'Sitio de prueba actualizado',
    );
  });
  test('rollback permite leer de nuevo la instantánea anterior', () async {
    await install('v1');
    await install('v2');
    await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
    expect(
      (await coordinator.home(scope))!.places.packageId,
      metadata('v1').id,
    );
  });
  test('rechaza operaciones solapadas y libera exclusión', () async {
    final first = coordinator.home(scope);
    await expectLater(
      coordinator.home(scope),
      throwsA(isA<CatalogAccessBusy>()),
    );
    expect(await first, isNull);
    expect(await coordinator.home(scope), isNull);
  });
  test('error de argumento no bloquea operaciones posteriores', () async {
    await install('v1');
    await expectLater(coordinator.home(scope, limit: 101), throwsRangeError);
    expect((await coordinator.home(scope))!.places.places, isNotEmpty);
  });
  test('ficha ausente no se confunde con snapshot obsoleto', () async {
    await install('v1');
    expect(
      await coordinator.detail(
        scope,
        'missing',
        expectedPackageId: metadata('v1').id,
      ),
      isNull,
    );
    await expectLater(
      coordinator.home(scope, expectedPackageId: 'missing'),
      throwsA(isA<ActiveSnapshotChanged>()),
    );
  });
  const section = '00000000-0000-0000-0000-000000000002';
  final full = GeoBounds(west: -91, south: 16, east: -89, north: 18);
  test('ventana sin catálogo devuelve null', () async {
    expect(
      await coordinator.viewport(scope, sectionId: section, bounds: full),
      isNull,
    );
  });
  test('capas espaciales comparten snapshot y conservan significado', () async {
    await install('v1');
    final view = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: full,
    ))!;
    expect(view.places.places.single.longitude, -90.1);
    expect(
      view.stations.items.single.pointRole,
      'referencia_cartografica_no_acceso',
    );
    expect(view.places.packageId, view.stations.packageId);
    expect(view.places.version, view.stations.version);
  });
  test('ventana cerrada incluye frontera y excluye puntos externos', () async {
    await install('v1');
    final view = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: GeoBounds(west: -90, south: 17, east: -90, north: 17),
    ))!;
    expect(view.places.places, isEmpty);
    expect(view.stations.items.single.longitude, -90);
  });
  test('cruce antimeridiano usa unión, no intervalo ordinario', () async {
    await install('v1');
    final included = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: GeoBounds(west: 170, south: 16, east: -89, north: 18),
    ))!;
    expect(included.places.places, hasLength(1));
    expect(included.stations.items, hasLength(1));
    final excluded = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: GeoBounds(west: 170, south: 16, east: -170, north: 18),
    ))!;
    expect(excluded.places.places, isEmpty);
    expect(excluded.stations.items, isEmpty);
  });
  test('filtro cultural y offsets independientes', () async {
    await install('v1');
    final filtered = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: full,
      categoryId: 'missing',
    ))!;
    expect(filtered.places.places, isEmpty);
    expect(filtered.stations.items, hasLength(1));
    final paged = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: full,
      stationOffset: 1,
    ))!;
    expect(paged.places.places, hasLength(1));
    expect(paged.stations.items, isEmpty);
  });
  test('ventana rechaza selección obsoleta tras actualización', () async {
    await install('v1');
    await install('v2');
    await expectLater(
      coordinator.viewport(
        scope,
        sectionId: section,
        bounds: full,
        expectedPackageId: metadata('v1').id,
      ),
      throwsA(isA<ActiveSnapshotChanged>()),
    );
  });
  test('ventana valida paginación y libera exclusión', () async {
    await expectLater(
      coordinator.viewport(scope, sectionId: section, bounds: full, limit: 101),
      throwsRangeError,
    );
    expect(
      await coordinator.viewport(scope, sectionId: section, bounds: full),
      isNull,
    );
  });
  test('geometría original y puntos comparten la instantánea', () async {
    await install('v1');
    final view = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: full,
    ))!;
    expect(view.section.packageId, view.places.packageId);
    expect(view.section.version, view.stations.version);
    expect(view.section.items.single.id, section);
    expect(view.section.items.single.operation, 'no_verificado');
    expect(jsonDecode(view.section.items.single.geometryJson), {
      'type': 'MultiLineString',
      'coordinates': [
        [
          [-90, 17],
          [-91, 18],
        ],
      ],
    });
  });
  test('la geometría completa no se recorta a la ventana de puntos', () async {
    await install('v1');
    final view = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: GeoBounds(west: 0, south: 0, east: 1, north: 1),
    ))!;
    expect(view.places.places, isEmpty);
    expect(view.stations.items, isEmpty);
    expect(view.section.items, hasLength(1));
  });
  test('tramo ausente no inventa geometría ni estaciones', () async {
    await install('v1');
    final view = (await coordinator.viewport(
      scope,
      sectionId: 'missing',
      bounds: full,
    ))!;
    expect(view.section.items, isEmpty);
    expect(view.stations.items, isEmpty);
    expect(view.section.packageId, view.places.packageId);
  });
  test('la geometría queda vinculada al snapshot recuperado', () async {
    await install('v1');
    await install('v2');
    final next = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: full,
    ))!;
    expect(next.section.packageId, metadata('v2').id);
    await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
    final previous = (await coordinator.viewport(
      scope,
      sectionId: section,
      bounds: full,
    ))!;
    expect(previous.section.packageId, metadata('v1').id);
  });

  test(
    'restaura máximo tras rollback, conserva anterior y alto histórico',
    () async {
      await install('v1');
      await install('v2');
      await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
      await coordinator.restoreHighest(
        scope,
        expectedActiveId: metadata('v1').id,
        expectedHighestId: metadata('v2').id,
      );
      final head = await db
          .customSelect('SELECT * FROM catalog_heads')
          .getSingle();
      expect(head.read<String>('active_package_id'), metadata('v2').id);
      expect(head.read<String>('previous_package_id'), metadata('v1').id);
      expect(head.read<String>('highest_activated_version'), '2');
      expect(
        head.read<String>('highest_activated_sha256'),
        metadata('v2').sha256,
      );
      expect(
        (await coordinator.home(scope))!.places.packageId,
        metadata('v2').id,
      );
      await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
      expect(
        (await coordinator.home(scope))!.places.packageId,
        metadata('v1').id,
      );
    },
  );
  test('restauración rechaza ambas identidades obsoletas', () async {
    await install('v1');
    await install('v2');
    await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
    await expectLater(
      coordinator.restoreHighest(
        scope,
        expectedActiveId: 'missing',
        expectedHighestId: metadata('v2').id,
      ),
      throwsA(
        isA<OfflineInstallFailure>().having(
          (e) => e.stage,
          'stage',
          'staleHead',
        ),
      ),
    );
    await expectLater(
      coordinator.restoreHighest(
        scope,
        expectedActiveId: metadata('v1').id,
        expectedHighestId: 'missing',
      ),
      throwsA(
        isA<OfflineInstallFailure>().having(
          (e) => e.stage,
          'stage',
          'staleHead',
        ),
      ),
    );
    expect(
      (await coordinator.home(scope))!.places.packageId,
      metadata('v1').id,
    );
  });
  test('restauración rechaza objeto corrupto sin modificar puntero', () async {
    await install('v1');
    await install('v2');
    await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
    final object =
        await Directory.fromUri(root.uri.resolve('media/objects/')).list().first
            as File;
    final bytes = await object.readAsBytes();
    bytes[0] ^= 1;
    await object.writeAsBytes(bytes, flush: true);
    await expectLater(
      coordinator.restoreHighest(
        scope,
        expectedActiveId: metadata('v1').id,
        expectedHighestId: metadata('v2').id,
      ),
      throwsA(
        isA<OfflineInstallFailure>().having(
          (e) => e.stage,
          'stage',
          'mediaObject',
        ),
      ),
    );
    final head = await db
        .customSelect('SELECT * FROM catalog_heads')
        .getSingle();
    expect(head.read<String>('active_package_id'), metadata('v1').id);
    expect(
      head.read<String>('highest_activated_package_id'),
      metadata('v2').id,
    );
  });
  test('restauración al máximo ya activo no modifica head', () async {
    await install('v1');
    await expectLater(
      coordinator.restoreHighest(
        scope,
        expectedActiveId: metadata('v1').id,
        expectedHighestId: metadata('v1').id,
      ),
      throwsA(
        isA<OfflineInstallFailure>().having(
          (e) => e.stage,
          'stage',
          'alreadyHighest',
        ),
      ),
    );
    expect(
      (await coordinator.home(scope))!.places.packageId,
      metadata('v1').id,
    );
  });
}
