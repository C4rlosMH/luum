import 'dart:convert';
import 'dart:io';

import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/dio_api_client.dart';
import 'package:luum/modules/offline/data/local/offline_package_download_service.dart';
import 'package:luum/modules/offline/data/remote/offline_package_binary_data_source.dart';
import 'package:luum/modules/offline/data/remote/offline_package_remote_data_source.dart';

import 'fixtures/offline_tls_fixture.dart';

const _id = '11111111-1111-4111-8111-111111111111';
const _systemId = '22222222-2222-4222-8222-222222222222';
const _listPath = '/api/v1/offline/packages';
const _downloadPath = '$_listPath/$_id/download';

void main() {
  late HttpServer server;
  late Directory root;
  late List<String> requests;
  late List<int> zip;
  late bool emptyInventory;
  late bool withdrawn;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-offline-tls-test-');
    addTearDown(() => root.delete(recursive: true));
    requests = [];
    zip = base64Decode(testZipBase64);
    emptyInventory = false;
    withdrawn = false;
    final context = SecurityContext()
      ..useCertificateChainBytes(utf8.encode(testServerChainPem))
      ..usePrivateKeyBytes(utf8.encode(testServerKeyPem));
    server = await HttpServer.bindSecure(
      InternetAddress.loopbackIPv4,
      0,
      context,
    );
    addTearDown(() => server.close(force: true));
    server.listen(
      (request) async {
        requests.add(request.uri.toString());
        final response = request.response;
        response.headers.set('cache-control', 'no-store');
        if (request.method != 'GET') {
          response.statusCode = 405;
        } else if (request.uri.path == _listPath &&
            request.uri.queryParameters['system'] == 'tren-maya') {
          response.headers.contentType = ContentType.json;
          response.write(
            jsonEncode(
              emptyInventory
                  ? []
                  : [
                      {
                        'id': _id,
                        'systemId': _systemId,
                        'systemSlug': 'tren-maya',
                        'sectionId': null,
                        'version': '1',
                        'schemaVersion': 1,
                        'sha256': testZipSha256,
                        'bytes': zip.length.toString(),
                        'publishedAt': '2026-12-08T00:00:00Z',
                      },
                    ],
            ),
          );
        } else if (request.uri.path == _downloadPath && !withdrawn) {
          response.headers.contentType = ContentType('application', 'zip');
          response.headers.set('x-content-sha256', testZipSha256);
          response.headers.set(
            'content-disposition',
            'attachment; filename="fixture.zip"',
          );
          response.contentLength = zip.length;
          response.add(zip.sublist(0, 12));
          await response.flush();
          response.add(zip.sublist(12));
        } else {
          response.statusCode = 404;
          response.headers.contentType = ContentType.json;
          response.write(
            '{"error":{"code":"NOT_FOUND","message":"fixture"},"requestId":"test"}',
          );
        }
        await response.close();
      },
      onError: (Object error, StackTrace stack) {
        // Una negociación TLS rechazada no es una solicitud HTTP.
        if (error is! TlsException) Error.throwWithStackTrace(error, stack);
      },
    );
  });

  DioApiClient client({bool trustFixture = true}) {
    final context = SecurityContext(withTrustedRoots: false);
    if (trustFixture) {
      context.setTrustedCertificatesBytes(utf8.encode(testCaPem));
    }
    final result = DioApiClient(
      AuraBehConfig.fromUrl('https://127.0.0.1:${server.port}'),
      adapter: IOHttpClientAdapter(
        createHttpClient: () {
          return HttpClient(context: context)..findProxy = (_) => 'DIRECT';
        },
      ),
    );
    addTearDown(result.close);
    return result;
  }

  OfflinePackageDownloadService downloader(DioApiClient http) =>
      OfflinePackageDownloadService(
        OfflinePackageBinaryDataSource(http),
        root: root,
      );

  test('HTTPS real local: inventario, ZIP temporal y descarte', () async {
    final http = client();
    final inventory = await OfflinePackageRemoteDataSource(http)
        .listPublishedPackages('tren-maya');
    expect(inventory, hasLength(1));
    final progress = <int>[];
    final result = await downloader(http).download(
      inventory.single,
      onProgress: (value) => progress.add(value.writtenBytes),
    );
    expect(result.metadata, same(inventory.single));
    expect(await result.file.readAsBytes(), zip);
    expect(result.file.uri.pathSegments.last, 'package.zip');
    expect(progress.first, 0);
    expect(progress.last, zip.length);
    for (var i = 1; i < progress.length; i++) {
      expect(progress[i], greaterThanOrEqualTo(progress[i - 1]));
    }
    expect(requests, ['$_listPath?system=tren-maya', _downloadPath]);
    await result.discard();
    expect(await root.list().toList(), isEmpty);
  });

  test('HTTPS real local: inventario vacío no inicia descarga', () async {
    emptyInventory = true;
    final inventory = await OfflinePackageRemoteDataSource(client())
        .listPublishedPackages('tren-maya');
    expect(inventory, isEmpty);
    expect(requests, ['$_listPath?system=tren-maya']);
    expect(await root.list().toList(), isEmpty);
  });

  test(
    'HTTPS real local: publicación retirada responde 404 y limpia',
    () async {
      final http = client();
      final inventory = await OfflinePackageRemoteDataSource(http)
          .listPublishedPackages('tren-maya');
      withdrawn = true;
      await expectLater(
        downloader(http).download(inventory.single),
        throwsA(
          isA<ApiFailure>().having(
            (e) => e.kind,
            'kind',
            ApiFailureKind.notFound,
          ),
        ),
      );
      expect(requests, ['$_listPath?system=tren-maya', _downloadPath]);
      expect(await root.list().toList(), isEmpty);
    },
  );

  test('HTTPS real local: certificado sin confianza se rechaza', () async {
    final http = client(trustFixture: false);
    await expectLater(
      OfflinePackageRemoteDataSource(http).listPublishedPackages('tren-maya'),
      throwsA(
        isA<ApiFailure>().having(
          (e) => e.kind,
          'kind',
          ApiFailureKind.security,
        ),
      ),
    );
    expect(requests, isEmpty);
    expect(await root.list().toList(), isEmpty);
  });
}
