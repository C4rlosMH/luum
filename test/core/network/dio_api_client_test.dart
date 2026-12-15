import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/dio_api_client.dart';
import 'package:luum/core/network/private_json_api_client.dart';

final class FakeHttpAdapter implements HttpClientAdapter {
  final int status;
  final String body;
  final DioExceptionType? exceptionType;
  final Object? error;

  RequestOptions? lastRequest;
  int requests = 0;

  FakeHttpAdapter({
    this.status = 200,
    this.body = '{"ok":true}',
    this.exceptionType,
    this.error,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    requests++;

    if (exceptionType != null) {
      throw DioException(
        requestOptions: options,
        type: exceptionType!,
        error: error,
      );
    }

    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  DioApiClient createClient(
    FakeHttpAdapter adapter, {
    String url = 'https://example.test',
  }) {
    final client = DioApiClient(AuraBehConfig.fromUrl(url), adapter: adapter);

    addTearDown(client.close);

    return client;
  }

  TypeMatcher<ApiFailure> failureIs(ApiFailureKind kind) {
    return isA<ApiFailure>().having((failure) => failure.kind, 'kind', kind);
  }

  test('sync autenticada admite cuerpo superior a 4 KiB', () async {
    final adapter = FakeHttpAdapter();
    final client = createClient(adapter);
    final token = List.filled(64, 'a').join();
    await client.requestPrivateJson(
      '/api/v1/me/sync',
      method: PrivateJsonMethod.post,
      expectedStatus: 200,
      bearer: token,
      body: {'payload': List.filled(20000, 'x').join()},
    );
    expect(adapter.requests, 1);
    expect(adapter.lastRequest!.followRedirects, isFalse);
    expect(adapter.lastRequest!.uri.path, '/api/v1/me/sync');
  });

  test('mantiene límite de 4 KiB fuera de sync autenticada', () async {
    final adapter = FakeHttpAdapter();
    final client = createClient(adapter);
    final body = {'payload': List.filled(4096, 'x').join()};
    await expectLater(
      client.requestPrivateJson(
        '/api/v1/auth/login',
        method: PrivateJsonMethod.post,
        expectedStatus: 200,
        body: body,
      ),
      throwsA(failureIs(ApiFailureKind.invalidRequest)),
    );
    await expectLater(
      client.requestPrivateJson(
        '/api/v1/me/sync',
        method: PrivateJsonMethod.post,
        expectedStatus: 200,
        body: body,
      ),
      throwsA(failureIs(ApiFailureKind.invalidRequest)),
    );
    expect(adapter.requests, 0);
  });

  test('sync limita el tamaño en bytes incluso con bearer', () async {
    final adapter = FakeHttpAdapter();
    final client = createClient(adapter);
    await expectLater(
      client.requestPrivateJson(
        '/api/v1/me/sync',
        method: PrivateJsonMethod.post,
        expectedStatus: 200,
        bearer: List.filled(64, 'a').join(),
        body: {'payload': List.filled(33000, 'é').join()},
      ),
      throwsA(failureIs(ApiFailureKind.invalidRequest)),
    );
    expect(adapter.requests, 0);
  });

  group('DioApiClient', () {
    test('consulta y decodifica una respuesta JSON', () async {
      final adapter = FakeHttpAdapter();
      final client = createClient(adapter);

      final result = await client.getJson('/health');

      expect(result, {'ok': true});
      expect(adapter.lastRequest!.method, 'GET');
      expect(
        adapter.lastRequest!.uri.toString(),
        'https://example.test/health',
      );
      expect(adapter.lastRequest!.followRedirects, isFalse);
      expect(adapter.requests, 1);
    });

    test('incorpora parámetros de consulta', () async {
      final adapter = FakeHttpAdapter();
      final client = createClient(adapter);

      await client.getJson(
        '/api/v1/offline/packages',
        query: {'system': 'tren-maya'},
      );

      expect(adapter.lastRequest!.uri.queryParameters, {'system': 'tren-maya'});
    });

    for (final path in ['/health', '/ready']) {
      test('permite diagnóstico HTTP en $path', () async {
        final adapter = FakeHttpAdapter();
        final client = createClient(adapter, url: 'http://127.0.0.1:4000');

        await client.getJson(path);

        expect(adapter.requests, 1);
      });
    }

    test('impide consultas de negocio por HTTP', () async {
      final adapter = FakeHttpAdapter();
      final client = createClient(adapter, url: 'http://127.0.0.1:4000');

      await expectLater(
        client.getJson('/api/v1/rail/systems'),
        throwsA(failureIs(ApiFailureKind.security)),
      );

      expect(adapter.requests, 0);
    });

    test('impide parámetros en diagnóstico HTTP', () async {
      final adapter = FakeHttpAdapter();
      final client = createClient(adapter, url: 'http://127.0.0.1:4000');

      await expectLater(
        client.getJson('/health', query: {'key': 'value'}),
        throwsA(failureIs(ApiFailureKind.security)),
      );

      expect(adapter.requests, 0);
    });

    const invalidPaths = [
      'https://other.test/health',
      '//other.test/health',
      '/health?key=value',
      '/health#fragment',
      '/../health',
      '/%2e%2e/health',
    ];

    for (final entry in invalidPaths.indexed) {
      test('rechaza ruta inválida ${entry.$1 + 1}', () async {
        final adapter = FakeHttpAdapter();
        final client = createClient(adapter);

        await expectLater(client.getJson(entry.$2), throwsArgumentError);

        expect(adapter.requests, 0);
      });
    }

    const statusCases = {
      401: ApiFailureKind.unauthorized,
      409: ApiFailureKind.conflict,
      503: ApiFailureKind.server,
      302: ApiFailureKind.unexpectedStatus,
    };

    for (final entry in statusCases.entries) {
      test('clasifica HTTP ${entry.key}', () async {
        final adapter = FakeHttpAdapter(
          status: entry.key,
          body: 'Respuesta no JSON',
        );
        final client = createClient(adapter);

        await expectLater(
          client.getJson('/health'),
          throwsA(
            failureIs(
              entry.value,
            ).having((failure) => failure.statusCode, 'statusCode', entry.key),
          ),
        );

        expect(adapter.requests, 1);
      });
    }

    test('rechaza JSON malformado', () async {
      final client = createClient(FakeHttpAdapter(body: '{invalid'));

      await expectLater(
        client.getJson('/health'),
        throwsA(failureIs(ApiFailureKind.invalidResponse)),
      );
    });

    test('rechaza respuesta 200 vacía', () async {
      final client = createClient(FakeHttpAdapter(body: ''));

      await expectLater(
        client.getJson('/health'),
        throwsA(failureIs(ApiFailureKind.invalidResponse)),
      );
    });

    test('acepta respuesta 204 sin contenido', () async {
      final client = createClient(FakeHttpAdapter(status: 204, body: ''));

      expect(await client.getJson('/health'), isNull);
    });

    const exceptionCases = {
      DioExceptionType.connectionTimeout: ApiFailureKind.timeout,
      DioExceptionType.sendTimeout: ApiFailureKind.timeout,
      DioExceptionType.receiveTimeout: ApiFailureKind.timeout,
      DioExceptionType.transformTimeout: ApiFailureKind.timeout,
      DioExceptionType.connectionError: ApiFailureKind.connection,
      DioExceptionType.badCertificate: ApiFailureKind.security,
      DioExceptionType.cancel: ApiFailureKind.cancelled,
      DioExceptionType.unknown: ApiFailureKind.unexpectedTransport,
    };

    for (final entry in exceptionCases.entries) {
      test('clasifica ${entry.key.name}', () async {
        final client = createClient(FakeHttpAdapter(exceptionType: entry.key));

        await expectLater(
          client.getJson('/health'),
          throwsA(failureIs(entry.value)),
        );
      });
    }

    test('distingue errores TLS de otros fallos', () async {
      final client = createClient(
        FakeHttpAdapter(
          exceptionType: DioExceptionType.unknown,
          error: const HandshakeException('TLS failure'),
        ),
      );

      await expectLater(
        client.getJson('/health'),
        throwsA(failureIs(ApiFailureKind.security)),
      );
    });
  });
}
