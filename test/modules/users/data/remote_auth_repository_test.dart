import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/dio_api_client.dart';
import 'package:luum/modules/users/data/repositories/remote_auth_repository.dart';

final _token = List.filled(64, 'a').join();
const _profile = {
  'id': '00000000-0000-4000-8000-000000000001',
  'email': 'demo@example.test',
  'language': 'es',
};
Map<String, Object?> _session() => {
  'user': _profile,
  'token': _token,
  'expiresAt': '2026-12-17T12:00:00.000Z',
};

final class _Adapter implements HttpClientAdapter {
  int status = 200;
  String response = '{}';
  String contentType = 'application/json; charset=utf-8';
  final requests = <RequestOptions>[];
  final bodies = <String>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final bytes = BytesBuilder();
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.add(chunk);
      }
    }
    bodies.add(utf8.decode(bytes.takeBytes()));
    return ResponseBody.fromString(
      response,
      status,
      headers: {
        'content-type': [contentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Matcher _failure(ApiFailureKind kind) =>
    isA<ApiFailure>().having((e) => e.kind, 'kind', kind);

void main() {
  late _Adapter adapter;
  late RemoteAuthRepository repo;
  RemoteAuthRepository create(String url) {
    final client = DioApiClient(AuraBehConfig.fromUrl(url), adapter: adapter);
    addTearDown(client.close);
    return RemoteAuthRepository(client);
  }

  setUp(() {
    adapter = _Adapter();
    repo = create('https://example.test');
  });

  test('registro 202, sin sesión automática ni credenciales en URL', () async {
    adapter.status = 202;
    adapter.response = '{"status":"accepted"}';
    await repo.register(
      'demo@example.test',
      '  password-example  ',
      language: 'es',
    );
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.toString(), 'https://example.test/api/v1/auth/register');
    expect(request.followRedirects, isFalse);
    expect(jsonDecode(adapter.bodies.single), {
      'email': 'demo@example.test',
      'password': '  password-example  ',
      'language': 'es',
    });
    expect(
      request.headers.keys.any((k) => k.toLowerCase() == 'authorization'),
      isFalse,
    );
  });
  test('login 200, perfil y expiración UTC exactos', () async {
    adapter.response = jsonEncode(_session());
    final session = await repo.login('demo@example.test', 'demo-password');
    expect(session.user.email, _profile['email']);
    expect(session.token, _token);
    expect(session.expiresAt, DateTime.utc(2026, 12, 17, 12));
    expect(adapter.requests.single.uri.path, '/api/v1/auth/login');
  });
  test('me y logout envían bearer solo por encabezado y no lo conservan globalmente', () async {
    adapter.response = jsonEncode(_profile);
    expect((await repo.profile(_token)).id, _profile['id']);
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.uri.path, '/api/v1/auth/me');
    expect(
      adapter.requests.last.headers.entries
          .singleWhere((e) => e.key.toLowerCase() == 'authorization')
          .value,
      'Bearer $_token',
    );
    adapter.status = 204;
    adapter.response = '';
    await repo.logout(_token);
    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.uri.path, '/api/v1/auth/logout');
    expect(jsonDecode(adapter.bodies.last), isEmpty);
    adapter.status = 202;
    adapter.response = '{"status":"accepted"}';
    await repo.register('demo@example.test', 'demo-password', language: 'es');
    expect(
      adapter.requests.last.headers.keys.any(
        (k) => k.toLowerCase() == 'authorization',
      ),
      isFalse,
    );
  });
  test('rechaza HTTP antes de enviar credenciales', () async {
    repo = create('http://127.0.0.1:4000');
    await expectLater(
      repo.login('demo@example.test', 'demo-password'),
      throwsA(_failure(ApiFailureKind.security)),
    );
    expect(adapter.requests, isEmpty);
  });
  test('rechaza redirecciones y estado exitoso incorrecto', () async {
    adapter.status = 302;
    await expectLater(
      repo.login('demo@example.test', 'demo-password'),
      throwsA(_failure(ApiFailureKind.unexpectedStatus)),
    );
    adapter.status = 201;
    await expectLater(
      repo.login('demo@example.test', 'demo-password'),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
  });
  test(
    'rechaza token inválido sin petición y expiración normalizada',
    () async {
      await expectLater(
        repo.profile('invalid'),
        throwsA(_failure(ApiFailureKind.security)),
      );
      expect(adapter.requests, isEmpty);
      adapter.response = jsonEncode({
        ..._session(),
        'expiresAt': '2026-02-31T12:00:00.000Z',
      });
      await expectLater(
        repo.login('demo@example.test', 'demo-password'),
        throwsA(_failure(ApiFailureKind.invalidResponse)),
      );
    },
  );
  test('rechaza perfil con campos no previstos y token malformado', () async {
    adapter.response = jsonEncode({..._session(), 'token': 'x'});
    await expectLater(
      repo.login('demo@example.test', 'demo-password'),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    adapter.response = jsonEncode({..._profile, 'password': 'unexpected'});
    await expectLater(
      repo.profile(_token),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
  });
  test('rechaza tipo no JSON y respuesta superior a 16 KiB', () async {
    adapter.contentType = 'text/html';
    await expectLater(
      repo.profile(_token),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    adapter.contentType = 'application/json';
    adapter.response = List.filled(16385, 'x').join();
    await expectLater(
      repo.profile(_token),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
  });
  test('mapea 401 y 429 sin conservar detalles del cuerpo', () async {
    adapter.response = '{"secret":"fixture"}';
    adapter.status = 401;
    await expectLater(
      repo.login('demo@example.test', 'demo-password'),
      throwsA(_failure(ApiFailureKind.unauthorized)),
    );
    adapter.status = 429;
    await expectLater(
      repo.login('demo@example.test', 'demo-password'),
      throwsA(_failure(ApiFailureKind.rateLimited)),
    );
  });
  test('login por username mantiene el perfil canónico', () async {
    adapter.response = jsonEncode(_session());
    final session = await repo.login('viajero', 'demo-password');
    expect(session.user.email, _profile['email']);
    expect(jsonDecode(adapter.bodies.single)['email'], 'viajero');
  });
  test('consulta username nulo y guarda un nombre normalizado', () async {
    adapter.response = '{"username":null}';
    expect(await repo.getUsername(_token), isNull);
    adapter.response = '{"username":"viajero_26"}';
    expect(await repo.setUsername(_token, ' Viajero_26 '), 'viajero_26');
    expect(adapter.requests.last.uri.path, '/api/v1/auth/username');
    expect(adapter.requests.last.method, 'POST');
    expect(jsonDecode(adapter.bodies.last), {'username': 'viajero_26'});
    expect(
      adapter.requests.last.headers.entries
          .singleWhere((e) => e.key.toLowerCase() == 'authorization')
          .value,
      'Bearer $_token',
    );
  });
  test(
    'username inválido no sale a la red y respuesta discordante se rechaza',
    () async {
      await expectLater(
        repo.setUsername(_token, '9viajero'),
        throwsA(_failure(ApiFailureKind.invalidRequest)),
      );
      expect(adapter.requests, isEmpty);
      adapter.response = '{"username":"otro"}';
      await expectLater(
        repo.setUsername(_token, 'viajero'),
        throwsA(_failure(ApiFailureKind.invalidResponse)),
      );
      adapter.response = '{"username":"Viajero"}';
      await expectLater(
        repo.getUsername(_token),
        throwsA(_failure(ApiFailureKind.invalidResponse)),
      );
      adapter.response = '{"username":"viajero","extra":true}';
      await expectLater(
        repo.getUsername(_token),
        throwsA(_failure(ApiFailureKind.invalidResponse)),
      );
    },
  );
  test('conflicto de username conserva el código 409', () async {
    adapter.status = 409;
    await expectLater(
      repo.setUsername(_token, 'viajero'),
      throwsA(_failure(ApiFailureKind.conflict)),
    );
  });
}
