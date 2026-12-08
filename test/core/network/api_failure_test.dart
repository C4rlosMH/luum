import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';

void main() {
  group('ApiFailure', () {
    const statusCases = {
      400: ApiFailureKind.invalidRequest,
      401: ApiFailureKind.unauthorized,
      403: ApiFailureKind.forbidden,
      404: ApiFailureKind.notFound,
      408: ApiFailureKind.timeout,
      409: ApiFailureKind.conflict,
      422: ApiFailureKind.invalidRequest,
      429: ApiFailureKind.rateLimited,
      500: ApiFailureKind.server,
      502: ApiFailureKind.server,
      503: ApiFailureKind.server,
      599: ApiFailureKind.server,
      418: ApiFailureKind.unexpectedStatus,
      302: ApiFailureKind.unexpectedStatus,
    };

    for (final entry in statusCases.entries) {
      test('clasifica correctamente HTTP ${entry.key}', () {
        final failure = ApiFailure.fromHttpStatus(entry.key);

        expect(failure.kind, entry.value);
        expect(failure.statusCode, entry.key);
      });
    }

    test('representa un fallo de conexión', () {
      const failure = ApiFailure.connection();

      expect(failure.kind, ApiFailureKind.connection);
      expect(failure.statusCode, isNull);
    });

    test('representa un tiempo de espera agotado', () {
      const failure = ApiFailure.timeout();

      expect(failure.kind, ApiFailureKind.timeout);
      expect(failure.statusCode, isNull);
    });

    test('representa una respuesta inválida', () {
      const failure = ApiFailure.invalidResponse();

      expect(failure.kind, ApiFailureKind.invalidResponse);
      expect(failure.statusCode, isNull);
    });

    for (final statusCode in [99, 200, 204, 299, 600]) {
      test('rechaza estado HTTP $statusCode', () {
        expect(
          () => ApiFailure.fromHttpStatus(statusCode),
          throwsArgumentError,
        );
      });
    }

    test('genera una representación de diagnóstico', () {
      final failure = ApiFailure.fromHttpStatus(401);

      expect(failure.toString(), 'ApiFailure(unauthorized, statusCode: 401)');
    });
  });
}
