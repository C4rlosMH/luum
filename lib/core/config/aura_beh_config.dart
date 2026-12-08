/// Configuración centralizada de comunicación con Aura beh.
final class AuraBehConfig {
  final Uri baseUri;

  static const Duration connectTimeout = Duration(seconds: 5);
  static const Duration receiveTimeout = Duration(seconds: 15);

  const AuraBehConfig._({required this.baseUri});

  factory AuraBehConfig.fromEnvironment() {
    return AuraBehConfig.fromUrl(
      const String.fromEnvironment('AURA_BEH_BASE_URL'),
    );
  }

  factory AuraBehConfig.fromUrl(String value) {
    if (value.isEmpty) {
      throw const FormatException('AURA_BEH_BASE_URL no está configurada.');
    }

    final uri = Uri.tryParse(value);

    if (uri == null ||
        RegExp(r'[\s\\]').hasMatch(value) ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        value.contains('@') ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.port < 1 ||
        uri.port > 65535) {
      throw const FormatException('La URL base de Aura beh no es válida.');
    }

    return AuraBehConfig._(baseUri: uri.replace(path: '/'));
  }
}
