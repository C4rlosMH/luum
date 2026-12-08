/// Categorías de errores de comunicación con una API.
enum ApiFailureKind {
  connection,
  timeout,
  invalidRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  rateLimited,
  server,
  invalidResponse,
  unexpectedStatus,
  cancelled,
  security,
  unexpectedTransport,
}

/// Error tipado de comunicación con Aura beh.
///
/// No conserva credenciales, encabezados ni cuerpos de respuesta.
final class ApiFailure implements Exception {
  final ApiFailureKind kind;
  final int? statusCode;

  const ApiFailure._({required this.kind, this.statusCode});

  const ApiFailure.connection() : this._(kind: ApiFailureKind.connection);

  const ApiFailure.timeout() : this._(kind: ApiFailureKind.timeout);

  const ApiFailure.invalidResponse()
    : this._(kind: ApiFailureKind.invalidResponse);

  const ApiFailure.cancelled() : this._(kind: ApiFailureKind.cancelled);

  const ApiFailure.security() : this._(kind: ApiFailureKind.security);

  const ApiFailure.unexpectedTransport()
    : this._(kind: ApiFailureKind.unexpectedTransport);

  factory ApiFailure.fromHttpStatus(int statusCode) {
    if (statusCode < 100 ||
        statusCode > 599 ||
        (statusCode >= 200 && statusCode < 300)) {
      throw ArgumentError.value(
        statusCode,
        'statusCode',
        'Se esperaba un estado HTTP no exitoso.',
      );
    }

    final kind = switch (statusCode) {
      400 || 422 => ApiFailureKind.invalidRequest,
      401 => ApiFailureKind.unauthorized,
      403 => ApiFailureKind.forbidden,
      404 => ApiFailureKind.notFound,
      408 => ApiFailureKind.timeout,
      409 => ApiFailureKind.conflict,
      429 => ApiFailureKind.rateLimited,
      >= 500 && <= 599 => ApiFailureKind.server,
      _ => ApiFailureKind.unexpectedStatus,
    };

    return ApiFailure._(kind: kind, statusCode: statusCode);
  }

  @override
  String toString() {
    return 'ApiFailure(${kind.name}, statusCode: $statusCode)';
  }
}
