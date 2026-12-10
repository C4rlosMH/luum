import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_client.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/binary_api_client.dart';
import 'package:luum/core/network/binary_cancellation.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/offline_catalog_installer.dart';
import 'package:luum/modules/offline/data/local/offline_package_download_service.dart';
import 'package:luum/modules/offline/data/local/offline_package_hash_verifier.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';
import 'package:luum/modules/offline/data/remote/offline_package_binary_data_source.dart';
import 'package:luum/modules/offline/data/remote/offline_package_remote_data_source.dart';

final class _Remote implements ApiClient, BinaryApiClient {
  _Remote(this.json, this.bytes);
  final Map<String, dynamic> json;
  final Uint8List bytes;
  int lists = 0;
  int downloads = 0;
  bool withdrawn = false;
  bool withdrawAfterDownload = false;
  bool corrupt = false;
  bool changeMetadata = false;

  @override
  Future<Object?> getJson(
    String path, {
    Map<String, String> query = const {},
  }) async {
    expect(path, '/api/v1/offline/packages');
    expect(query, {'system': json['systemSlug']});
    lists++;
    if (withdrawn || (withdrawAfterDownload && downloads > 0)) {
      return <Object?>[];
    }
    return [
      if (changeMetadata)
        {...json, 'sha256': List.filled(64, 'a').join()}
      else
        json,
    ];
  }

  @override
  Future<T> consumeBinary<T>(
    String path, {
    required BinaryResponseConsumer<T> consume,
    BinaryCancellation? cancellation,
  }) async {
    expect(path, '/api/v1/offline/packages/${json['id']}/download');
    downloads++;
    final payload = Uint8List.fromList(bytes);
    if (corrupt) {
      payload[0] ^= 1;
    }
    return consume({
      'content-type': ['application/zip'],
      'content-length': [json['bytes'] as String],
      'x-content-sha256': [json['sha256'] as String],
    }, Stream<Uint8List>.fromIterable([payload]));
  }

  @override
  void close() {}
}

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
  _Remote remote(String key) => _Remote(
    fixtures[key]['metadata'] as Map<String, dynamic>,
    base64Decode(fixtures[key]['archive'] as String),
  );
  OfflinePackageMetadata metadata(_Remote r) =>
      OfflinePackageMetadata.fromJson(r.json);
  Future<PublishedInstallResult> install(
    _Remote r, {
    int maxDownloadBytes = 1024 * 1024,
    BinaryCancellation? cancellation,
    void Function(OfflineDownloadProgress)? progress,
  }) => coordinator.installPublished(
    metadata(r),
    inventory: OfflinePackageRemoteDataSource(r),
    downloader: OfflinePackageDownloadService(
      OfflinePackageBinaryDataSource(r),
      root: root,
    ),
    policy: policy,
    maxDownloadBytes: maxDownloadBytes,
    cancellation: cancellation,
    onProgress: progress,
  );
  Future<void> noDownloadWorkspace() async {
    expect(
      await root
          .list()
          .where(
            (e) => e.uri.pathSegments.any(
              (part) => part.startsWith('luum-download-'),
            ),
          )
          .toList(),
      isEmpty,
    );
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-published-test-');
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
  test('inventario, descarga, verificación e instalación; actualización e idempotencia', () async {
    final first = remote('v1');
    final result = await install(first);
    expect(result.activated, isTrue);
    expect(result.cleanupError, isNull);
    expect(first.lists, 2);
    expect(first.downloads, 1);
    expect(
      (await coordinator.home(metadata(first).scopeKey))!.places.packageId,
      metadata(first).id,
    );
    final second = remote('v2');
    expect((await install(second)).activated, isTrue);
    expect((await install(second)).activated, isFalse);
    expect(
      (await coordinator.home(metadata(second).scopeKey))!.places.packageId,
      metadata(second).id,
    );
    await noDownloadWorkspace();
  });
  test('rechaza publicación retirada antes de descargar', () async {
    final r = remote('v1')..withdrawn = true;
    await expectLater(install(r), throwsA(isA<PublishedPackageChanged>()));
    expect(r.downloads, 0);
    expect(await coordinator.home(metadata(r).scopeKey), isNull);
  });
  test('rechaza cambio de metadatos antes de descargar', () async {
    final r = remote('v1')..changeMetadata = true;
    await expectLater(install(r), throwsA(isA<PublishedPackageChanged>()));
    expect(r.downloads, 0);
  });
  test('retirada durante descarga conserva el catálogo anterior', () async {
    final first = remote('v1');
    await install(first);
    final second = remote('v2')..withdrawAfterDownload = true;
    await expectLater(install(second), throwsA(isA<PublishedPackageChanged>()));
    expect(
      (await coordinator.home(metadata(first).scopeKey))!.places.packageId,
      metadata(first).id,
    );
    await noDownloadWorkspace();
  });
  test('presupuesto por transferencia se aplica antes de consultar', () async {
    final r = remote('v1');
    await expectLater(
      install(r, maxDownloadBytes: 1),
      throwsA(isA<OfflineInstallFailure>()),
    );
    expect(r.lists, 0);
    expect(r.downloads, 0);
  });
  test(
    'cancelación previa y durante progreso deja libre el coordinador',
    () async {
      final r = remote('v1');
      final before = BinaryCancellation()..cancel();
      await expectLater(
        install(r, cancellation: before),
        throwsA(isA<ApiFailure>()),
      );
      expect(r.lists, 0);
      final during = BinaryCancellation();
      await expectLater(
        install(
          r,
          cancellation: during,
          progress: (p) {
            if (p.writtenBytes > 0) {
              during.cancel();
            }
          },
        ),
        throwsA(isA<ApiFailure>()),
      );
      await noDownloadWorkspace();
      expect((await install(r)).activated, isTrue);
    },
  );
  test('bytes corruptos no activan y se descartan', () async {
    final r = remote('v1')..corrupt = true;
    await expectLater(
      install(r),
      throwsA(
        isA<OfflinePackageIntegrityFailure>().having(
          (e) => e.kind,
          'kind',
          OfflinePackageIntegrityKind.hashMismatch,
        ),
      ),
    );
    expect(await coordinator.home(metadata(r).scopeKey), isNull);
    await noDownloadWorkspace();
  });
  test('la exclusión cubre inventario y descarga completos', () async {
    final r = remote('v1');
    final first = install(r);
    await expectLater(
      coordinator.home(metadata(r).scopeKey),
      throwsA(isA<CatalogAccessBusy>()),
    );
    expect((await first).activated, isTrue);
    expect(await coordinator.home(metadata(r).scopeKey), isNotNull);
  });
}
