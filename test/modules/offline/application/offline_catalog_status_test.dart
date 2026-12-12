import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart'
    show CatalogDatabase;
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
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

  test('sin instantánea activa no inventa inventario', () async {
    expect(await coordinator.checkStatus(scope), isNull);
  });
  test('resumen pertenece al activo y deduplica objetos multimedia', () async {
    await install('v1');
    final result = (await coordinator.checkStatus(scope))!;
    expect(result.packageId, metadata('v1').id);
    expect(result.systemName, 'Prueba');
    expect(result.sectionName, 'Tramo');
    expect(result.zipBytes, metadata('v1').bytes);
    expect(result.version, '1');
    expect(result.previousVersion, isNull);
    expect(result.highestVersion, '1');
    expect(result.atHighest, isTrue);
    expect(result.placeCount, 1);
    expect(result.stationCount, 1);
    expect(result.mediaCount, 1);
  });
  test(
    'distingue versión anterior del máximo histórico tras rollback',
    () async {
      await install('v1');
      await install('v2');
      final updated = (await coordinator.checkStatus(scope))!;
      expect(updated.previousVersion, '1');
      expect(updated.version, '2');
      await coordinator.rollback(scope, expectedActiveId: metadata('v2').id);
      final rolled = (await coordinator.checkStatus(scope))!;
      expect(rolled.version, '1');
      expect(rolled.previousVersion, isNull);
      expect(rolled.highestVersion, '2');
      expect(rolled.atHighest, isFalse);
    },
  );
  test('no declara verificado un objeto corrupto', () async {
    await install('v1');
    final object =
        await Directory.fromUri(root.uri.resolve('media/objects/')).list().first
            as File;
    final bytes = await object.readAsBytes();
    bytes[0] ^= 1;
    await object.writeAsBytes(bytes, flush: true);
    await expectLater(
      coordinator.checkStatus(scope),
      throwsA(isA<OfflineInstallFailure>()),
    );
    final head = await db
        .customSelect('SELECT active_package_id FROM catalog_heads')
        .getSingle();
    expect(head.read<String>('active_package_id'), metadata('v1').id);
  });
  test('exclusión compartida y drenaje de operación', () async {
    final first = coordinator.checkStatus(scope);
    final drained = coordinator.drained;
    await expectLater(
      coordinator.checkStatus(scope),
      throwsA(isA<CatalogAccessBusy>()),
    );
    expect(await first, isNull);
    await drained;
    expect(await coordinator.checkStatus(scope), isNull);
  });
}
