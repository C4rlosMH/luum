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
  String getScope(String key) => metadata(key).scopeKey;
  Future<void> corruptMedia() async {
    final objects = Directory.fromUri(root.uri.resolve('media/objects/'));
    final file = await objects.list().first as File;
    final bytes = await file.readAsBytes();
    bytes[0] ^= 1;
    await file.writeAsBytes(bytes, flush: true);
  }

  test('sin head activo se distingue ausencia de catálogo', () async {
    expect(await installer.checkActive(getScope('v1')), isFalse);
    expect(await ActiveCatalogReader(db).places(getScope('v1')), isNull);
  });
  test('comprueba instantánea y medios activos', () async {
    await install('v1');
    expect(await installer.checkActive(getScope('v1')), isTrue);
  });
  test('detecta corrupción sin cambiar head', () async {
    await install('v1');
    await corruptMedia();
    await expectLater(
      installer.checkActive(getScope('v1')),
      throwsA(failure('mediaObject')),
    );
    expect(await active(), metadata('v1').id);
  });
  test('detecta medio ausente sin cambiar head', () async {
    await install('v1');
    final objects = Directory.fromUri(root.uri.resolve('media/objects/'));
    await (await objects.list().first).delete();
    await expectLater(
      installer.checkActive(getScope('v1')),
      throwsA(failure('mediaObject')),
    );
    expect(await active(), metadata('v1').id);
  });
  test('rollback explícito conserva máximo histórico y filas', () async {
    await install('v1');
    await install('v2');
    await installer.rollback(
      getScope('v2'),
      expectedActiveId: metadata('v2').id,
    );
    final row = await db
        .customSelect('SELECT * FROM catalog_heads')
        .getSingle();
    expect(row.read<String>('active_package_id'), metadata('v1').id);
    expect(row.readNullable<String>('previous_package_id'), isNull);
    expect(row.read<String>('highest_activated_version'), '2');
    expect(row.read<String>('highest_activated_package_id'), metadata('v2').id);
    expect(row.read<String>('highest_activated_sha256'), metadata('v2').sha256);
    expect(await count('catalog_packages'), 2);
    expect(await installer.checkActive(getScope('v1')), isTrue);
    await expectLater(install('v1'), throwsA(failure('downgrade')));
  });
  test('rollback rechaza un head obsoleto', () async {
    await install('v1');
    await install('v2');
    await expectLater(
      installer.rollback(getScope('v2'), expectedActiveId: metadata('v1').id),
      throwsA(failure('staleHead')),
    );
    expect(await active(), metadata('v2').id);
  });
  test('rollback sin anterior se rechaza', () async {
    await install('v1');
    await expectLater(
      installer.rollback(getScope('v1'), expectedActiveId: metadata('v1').id),
      throwsA(failure('noPrevious')),
    );
  });
  test('rollback rechaza medios anteriores corruptos', () async {
    await install('v1');
    await install('v2');
    await corruptMedia();
    await expectLater(
      installer.rollback(getScope('v2'), expectedActiveId: metadata('v2').id),
      throwsA(failure('mediaObject')),
    );
    expect(await active(), metadata('v2').id);
  });
  test('lector selecciona exclusivamente la versión activa', () async {
    await install('v1');
    await install('v2');
    final reader = ActiveCatalogReader(db);
    final page = (await reader.places(getScope('v2')))!;
    expect(page.packageId, metadata('v2').id);
    expect(page.version, '2');
    expect(page.places.single.name, 'Sitio de prueba actualizado');
    expect(page.places.single.latitude, 17);
    expect(page.places.single.accessStatus, 'pendiente');
    await installer.rollback(
      getScope('v2'),
      expectedActiveId: metadata('v2').id,
    );
    expect(
      (await reader.places(getScope('v1')))!.places.single.name,
      'Sitio de prueba',
    );
  });
  test('lector separa alcances', () async {
    await install('v1');
    await install('v2');
    await install('otherScope');
    final reader = ActiveCatalogReader(db);
    expect((await reader.places(getScope('v2')))!.packageId, metadata('v2').id);
    expect(
      (await reader.places(getScope('otherScope')))!.packageId,
      metadata('otherScope').id,
    );
  });
  test('paginación distingue página vacía y aplica límites', () async {
    await install('v1');
    final reader = ActiveCatalogReader(db);
    expect(
      (await reader.places(getScope('v1'), limit: 1, offset: 1))!.places,
      isEmpty,
    );
    await expectLater(
      reader.places(getScope('v1'), limit: 101),
      throwsRangeError,
    );
    await expectLater(
      reader.places(getScope('v1'), offset: -1),
      throwsRangeError,
    );
  });
}
