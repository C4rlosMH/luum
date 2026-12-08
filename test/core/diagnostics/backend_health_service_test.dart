import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/diagnostics/backend_health_service.dart';
import 'package:luum/core/network/api_client.dart';
import 'package:luum/core/network/api_failure.dart';

final class FakeApiClient implements ApiClient {
  final Object? response;
  final ApiFailure? failure;

  final List<String> requestedPaths = [];

  FakeApiClient({this.response, this.failure});

  @override
  Future<Object?> getJson(
    String path, {
    Map<String, String> query = const {},
  }) async {
    requestedPaths.add(path);

    final currentFailure = failure;

    if (currentFailure != null) {
      throw currentFailure;
    }

    return response;
  }

  @override
  void close() {}
}

void main() {
  group('BackendHealthService', () {
    test('valida la vitalidad del servidor', () async {
      final client = FakeApiClient(response: {'status': 'ok'});
      final service = BackendHealthService(client);

      await service.checkHealth();

      expect(client.requestedPaths, ['/health']);
    });

    test('confirma disponibilidad operativa', () async {
      final client = FakeApiClient(response: {'status': 'ready'});
      final service = BackendHealthService(client);

      expect(await service.checkReadiness(), BackendReadiness.ready);

      expect(client.requestedPaths, ['/ready']);
    });

    test('interpreta HTTP 503 como indisponibilidad', () async {
      final client = FakeApiClient(failure: ApiFailure.fromHttpStatus(503));
      final service = BackendHealthService(client);

      expect(await service.checkReadiness(), BackendReadiness.unavailable);
    });

    final invalidResponses = <Object?>[
      null,
      [],
      <String, Object?>{},
      {'status': 'unknown'},
      {'status': 123},
      {'status': 'ok', 'extra': true},
    ];

    for (final entry in invalidResponses.indexed) {
      test('rechaza health inválido ${entry.$1 + 1}', () async {
        final service = BackendHealthService(FakeApiClient(response: entry.$2));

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

      test('rechaza ready inválido ${entry.$1 + 1}', () async {
        final service = BackendHealthService(FakeApiClient(response: entry.$2));

        await expectLater(
          service.checkReadiness(),
          throwsA(
            isA<ApiFailure>().having(
              (failure) => failure.kind,
              'kind',
              ApiFailureKind.invalidResponse,
            ),
          ),
        );
      });
    }

    test('propaga errores de conexión', () async {
      const failure = ApiFailure.connection();

      final service = BackendHealthService(FakeApiClient(failure: failure));

      await expectLater(service.checkHealth(), throwsA(same(failure)));
    });

    test('no confunde HTTP 500 con HTTP 503', () async {
      final failure = ApiFailure.fromHttpStatus(500);

      final service = BackendHealthService(FakeApiClient(failure: failure));

      await expectLater(service.checkReadiness(), throwsA(same(failure)));
    });
  });
}
