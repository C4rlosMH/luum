import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/diagnostics/backend_health_service.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/dio_api_client.dart';

void main() {
  Future<BackendHealthService> createService({
    int readinessStatus = 200,
    String healthBody = '{"status":"ok"}',
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

    addTearDown(() async {
      await server.close(force: true);
    });

    server.listen((request) async {
      final response = request.response;

      response.headers.contentType = ContentType.json;

      switch (request.uri.path) {
        case '/health':
          response.statusCode = 200;
          response.write(healthBody);

        case '/ready':
          response.statusCode = readinessStatus;
          response.write(
            readinessStatus == 200
                ? '{"status":"ready"}'
                : '{"error":{"code":"SERVICE_UNAVAILABLE"}}',
          );

        default:
          response.statusCode = 404;
          response.write('{}');
      }

      await response.close();
    });

    final config = AuraBehConfig.fromUrl('http://127.0.0.1:${server.port}');

    final client = DioApiClient(config);

    addTearDown(client.close);

    return BackendHealthService(client);
  }

  group('Integración HTTP de diagnóstico', () {
    test('consulta health y ready mediante HTTP real', () async {
      final service = await createService();

      await service.checkHealth();

      expect(await service.checkReadiness(), BackendReadiness.ready);
    });

    test('detecta indisponibilidad HTTP 503', () async {
      final service = await createService(readinessStatus: 503);

      await service.checkHealth();

      expect(await service.checkReadiness(), BackendReadiness.unavailable);
    });

    test('rechaza una respuesta HTTP incompatible', () async {
      final service = await createService(healthBody: '{"status":"invalid"}');

      await expectLater(
        service.checkHealth(),
        throwsA(
          isA<ApiFailure>().having(
            (failure) => failure.kind,
            'kind',
            ApiFailureKind.invalidResponse,
          ),
        ),
      );
    });
  });
}
