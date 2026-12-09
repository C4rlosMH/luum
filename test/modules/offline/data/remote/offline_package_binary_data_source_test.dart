import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/dio_api_client.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';
import 'package:luum/modules/offline/data/remote/offline_package_binary_data_source.dart';

final _metadata = OfflinePackageMetadata.fromJson({
  'id': '33333333-3333-4333-8333-333333333333',
  'systemId': '11111111-1111-4111-8111-111111111111',
  'systemSlug': 'tren-maya',
  'sectionId': null,
  'version': '1',
  'schemaVersion': 1,
  'sha256': List.filled(64, 'a').join(),
  'bytes': '4',
  'publishedAt': '2026-12-08T18:00:00Z',
});

Map<String, List<String>> _headers() => {
  'content-type': ['application/zip'],
  'content-length': ['4'],
  'x-content-sha256': [_metadata.sha256],
};

Stream<Uint8List> _chunks(List<List<int>> chunks) =>
    Stream.fromIterable(chunks.map(Uint8List.fromList));

Future<List<int>> _read(Stream<Uint8List> body) async => [
  await for (final chunk in body) ...chunk,
];

Matcher _failure(ApiFailureKind kind) =>
    isA<ApiFailure>().having((error) => error.kind, 'kind', kind);

final class _Adapter implements HttpClientAdapter {
  final Stream<Uint8List> Function() body;
  final Map<String, List<String>> headers;
  final int status;
  final DioExceptionType? failure;
  RequestOptions? request;
  int requests = 0;
  final cancelled = Completer<void>();

  _Adapter({
    Stream<Uint8List> Function()? body,
    Map<String, List<String>>? headers,
    this.status = 200,
    this.failure,
  }) : body =
           body ??
           (() => _chunks([
             [1, 2],
             [3, 4],
           ])),
       headers = headers ?? _headers();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    requests++;
    if (cancelFuture != null) {
      unawaited(
        cancelFuture.then((_) {
          if (!cancelled.isCompleted) cancelled.complete();
        }),
      );
    }
    if (failure != null) {
      throw DioException(requestOptions: options, type: failure!);
    }
    return ResponseBody(body(), status, headers: headers);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  DioApiClient clientFor(
    _Adapter adapter, {
    String url = 'https://example.test',
  }) {
    final client = DioApiClient(AuraBehConfig.fromUrl(url), adapter: adapter);
    addTearDown(client.close);
    return client;
  }

  Future<List<int>> download(DioApiClient client) =>
      OfflinePackageBinaryDataSource(client)
          .download(_metadata, consume: _read);

  test('usa GET HTTPS, ruta del paquete, stream e identity', () async {
    final adapter = _Adapter();
    expect(await download(clientFor(adapter)), [1, 2, 3, 4]);
    final request = adapter.request!;
    expect(request.method, 'GET');
    expect(
      request.uri.toString(),
      'https://example.test/api/v1/offline/packages/${_metadata.id}/download',
    );
    expect(request.responseType, ResponseType.stream);
    final headers = {
      for (final entry in request.headers.entries)
        entry.key.toLowerCase(): entry.value,
    };
    expect(headers['accept'], 'application/zip');
    expect(headers['accept-encoding'], 'identity');
    expect(request.followRedirects, isFalse);
    expect(request.receiveTimeout, AuraBehConfig.receiveTimeout);
    expect(adapter.requests, 1);
  });

  test('impide streaming HTTP incluso en diagnóstico', () async {
    final adapter = _Adapter();
    final client = clientFor(adapter, url: 'http://127.0.0.1:4000');
    await expectLater(
      download(client),
      throwsA(_failure(ApiFailureKind.security)),
    );
    await expectLater(
      client.consumeBinary('/health', consume: (_, body) => _read(body)),
      throwsA(_failure(ApiFailureKind.security)),
    );
    expect(adapter.requests, 0);
  });

  test('rechaza rutas absolutas y rutas manipuladas', () async {
    final adapter = _Adapter();
    final client = clientFor(adapter);
    for (final path in [
      'https://other.test/file',
      '//other.test/file',
      '/../file',
      '/file?x=1',
    ]) {
      await expectLater(
        client.consumeBinary(path, consume: (_, body) => _read(body)),
        throwsArgumentError,
      );
    }
    expect(adapter.requests, 0);
  });

  for (final entry in {
    302: ApiFailureKind.unexpectedStatus,
    404: ApiFailureKind.notFound,
    429: ApiFailureKind.rateLimited,
    500: ApiFailureKind.server,
    206: ApiFailureKind.invalidResponse,
    204: ApiFailureKind.invalidResponse,
  }.entries) {
    test('rechaza HTTP ${entry.key} y cancela petición', () async {
      final adapter = _Adapter(status: entry.key);
      await expectLater(
        download(clientFor(adapter)),
        throwsA(_failure(entry.value)),
      );
      await adapter.cancelled.future.timeout(const Duration(seconds: 2));
    });
  }

  test('rechaza cabeceras incompatibles antes de invocar consumidor', () async {
    final adapter = _Adapter(headers: _headers()..['content-length'] = ['5']);
    var invoked = false;
    await expectLater(
      OfflinePackageBinaryDataSource(clientFor(adapter)).download(
        _metadata,
        consume: (body) async {
          invoked = true;
          return _read(body);
        },
      ),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    expect(invoked, isFalse);
    await adapter.cancelled.future.timeout(const Duration(seconds: 2));
  });

  test('rechaza cuerpo truncado', () async {
    final adapter = _Adapter(
      body: () => _chunks([
        [1, 2],
      ]),
    );
    await expectLater(
      download(clientFor(adapter)),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
  });

  test('rechaza exceso sin entregar bloque inválido', () async {
    final adapter = _Adapter(
      body: () => _chunks([
        [1, 2],
        [3, 4, 5],
      ]),
    );
    final received = <int>[];
    await expectLater(
      OfflinePackageBinaryDataSource(clientFor(adapter)).download(
        _metadata,
        consume: (body) async {
          await for (final chunk in body) {
            received.addAll(chunk);
          }
        },
      ),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    expect(received, [1, 2]);
  });

  test('rechaza consumidor que no lee hasta el final', () async {
    final adapter = _Adapter();
    await expectLater(
      OfflinePackageBinaryDataSource(clientFor(adapter))
          .download(_metadata, consume: (body) => body.first),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    await adapter.cancelled.future.timeout(const Duration(seconds: 2));
  });

  test('preserva errores del consumidor y cancela petición', () async {
    final adapter = _Adapter();
    final error = FileSystemException('fallo sintético');
    await expectLater(
      OfflinePackageBinaryDataSource(clientFor(adapter))
          .download<void>(_metadata, consume: (_) async => throw error),
      throwsA(same(error)),
    );
    await adapter.cancelled.future.timeout(const Duration(seconds: 2));
  });

  test('clasifica error de conexión antes de recibir cabeceras', () async {
    final adapter = _Adapter(failure: DioExceptionType.connectionError);
    await expectLater(
      download(clientFor(adapter)),
      throwsA(_failure(ApiFailureKind.connection)),
    );
  });

  test('clasifica error de socket durante lectura', () async {
    final adapter = _Adapter(
      body: () async* {
        yield Uint8List.fromList([1, 2]);
        throw const SocketException('fallo sintético');
      },
    );
    await expectLater(
      download(clientFor(adapter)),
      throwsA(_failure(ApiFailureKind.connection)),
    );
  });

  test('clasifica error TLS durante lectura', () async {
    final adapter = _Adapter(
      body: () =>
          Stream<Uint8List>.error(const HandshakeException('TLS sintético')),
    );
    await expectLater(
      download(clientFor(adapter)),
      throwsA(_failure(ApiFailureKind.security)),
    );
  });

  test('clasifica timeout Dio durante lectura', () async {
    final adapter = _Adapter(
      body: () => Stream<Uint8List>.error(
        DioException(
          requestOptions: RequestOptions(path: '/synthetic'),
          type: DioExceptionType.receiveTimeout,
        ),
      ),
    );
    await expectLater(
      download(clientFor(adapter)),
      throwsA(_failure(ApiFailureKind.timeout)),
    );
  });
}
