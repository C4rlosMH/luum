import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/config/aura_beh_config.dart';

void main() {
  group('AuraBehConfig', () {
    test('acepta una URL HTTPS válida', () {
      final config = AuraBehConfig.fromUrl('https://example.test');

      expect(config.baseUri, Uri.parse('https://example.test/'));
    });

    test('acepta HTTP para diagnóstico local', () {
      final config = AuraBehConfig.fromUrl('http://127.0.0.1:4000');

      expect(config.baseUri.scheme, 'http');
      expect(config.baseUri.host, '127.0.0.1');
      expect(config.baseUri.port, 4000);
    });

    test('normaliza la URL base', () {
      final config = AuraBehConfig.fromUrl('https://example.test');

      expect(config.baseUri.path, '/');
    });

    test('centraliza los tiempos de espera', () {
      expect(AuraBehConfig.connectTimeout, const Duration(seconds: 5));

      expect(AuraBehConfig.receiveTimeout, const Duration(seconds: 15));
    });

    final invalidUrls = [
      '',
      'example.test',
      'ftp://example.test',
      'http://',
      'https://usuario:clave@example.test',
      'https://example.test?parametro=1',
      'https://example.test#fragmento',
      'https://example.test/api/v1',
      'http://localhost:0',
      'http://localhost:65536',
      'https://example .test',
    ];

    for (final entry in invalidUrls.indexed) {
      test('rechaza URL inválida ${entry.$1 + 1}', () {
        expect(
          () => AuraBehConfig.fromUrl(entry.$2),
          throwsA(isA<FormatException>()),
        );
      });
    }
  });
}
