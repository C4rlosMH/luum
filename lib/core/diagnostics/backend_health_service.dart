import '../network/api_client.dart';
import '../network/api_failure.dart';

/// Disponibilidad operativa de Aura beh.
enum BackendReadiness { ready, unavailable }

/// Servicio de diagnóstico del backend.
///
/// No depende de Dio, Flutter ni de la presentación.
final class BackendHealthService {
  final ApiClient _client;

  const BackendHealthService(this._client);

  /// Comprueba que el servidor HTTP está funcionando.
  Future<void> checkHealth() async {
    final response = await _client.getJson('/health');

    _validateStatus(response, 'ok');
  }

  /// Comprueba la disponibilidad operativa del backend.
  ///
  /// HTTP 503 representa indisponibilidad temporal.
  /// Los demás errores se propagan al consumidor.
  Future<BackendReadiness> checkReadiness() async {
    try {
      final response = await _client.getJson('/ready');

      _validateStatus(response, 'ready');

      return BackendReadiness.ready;
    } on ApiFailure catch (failure) {
      if (failure.statusCode == 503) {
        return BackendReadiness.unavailable;
      }

      rethrow;
    }
  }

  void _validateStatus(Object? response, String expected) {
    if (response is! Map<String, dynamic> ||
        response.length != 1 ||
        response['status'] != expected) {
      throw const ApiFailure.invalidResponse();
    }
  }
}
