/// Contrato de comunicación HTTP de Lúum.
///
/// Los servicios de negocio no dependen directamente de Dio.
abstract interface class ApiClient {
  /// Consulta recursos públicos que devuelven JSON.
  ///
  /// Los parámetros no deben contener credenciales.
  Future<Object?> getJson(String path, {Map<String, String> query = const {}});

  /// Libera los recursos del cliente.
  void close();
}
