import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/favorites/application/favorites_service.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/favorites/domain/repositories/favorites_cache.dart';
import 'package:luum/modules/favorites/domain/repositories/favorites_repository.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

final row = FavoriteRecord(
  id: '00000000-0000-4000-8000-000000000101',
  poiId: '00000000-0000-4000-8000-000000000102',
  eventId: null,
  version: '1',
  deleted: false,
);

final class _Cache implements FavoritesCache {
  final records = <String, List<FavoriteRecord>>{};
  int writes = 0;
  @override
  Future<List<FavoriteRecord>?> read(String accountId) async =>
      records[accountId];
  @override
  Future<void> replace(String accountId, List<FavoriteRecord> rows) async {
    writes++;
    records[accountId] = rows;
  }
}

final class _Remote implements FavoritesRepository {
  Completer<List<FavoriteRecord>>? pending;
  ApiFailure? failure;
  int calls = 0;
  @override
  Future<List<FavoriteRecord>> list(String bearer) async {
    calls++;
    final error = failure;
    if (error != null) {
      throw error;
    }
    return pending == null ? [row] : await pending!.future;
  }
}

void main() {
  late SessionService session;
  late _Remote remote;
  late _Cache cache;
  late FavoritesService service;
  setUp(() {
    session = SessionService(DemoAuthRepository());
    remote = _Remote();
    cache = _Cache();
    service = FavoritesService(session, remote, cache);
  });
  tearDown(() => session.close());
  Future<void> login() => session.login('demo@example.test', 'LuumDemo2026!');
  test('visitante no lee caché privada ni red', () async {
    await expectLater(service.load(refresh: false), throwsA(isA<ApiFailure>()));
    await expectLater(service.load(refresh: true), throwsA(isA<ApiFailure>()));
    expect(remote.calls, 0);
    expect(cache.writes, 0);
  });
  test('lectura local no requiere red y fallo remoto conserva copia', () async {
    await login();
    expect(await service.load(refresh: false), isNull);
    expect(await service.load(refresh: true), [row]);
    remote.failure = const ApiFailure.connection();
    await expectLater(service.load(refresh: true), throwsA(isA<ApiFailure>()));
    expect(await service.load(refresh: false), [row]);
    expect(remote.calls, 2);
    expect(cache.writes, 1);
  });
  test('logout no espera consulta y respuesta obsoleta no se guarda', () async {
    await login();
    remote.pending = Completer<List<FavoriteRecord>>();
    final reading = service.load(refresh: true);
    final rejected = expectLater(reading, throwsA(isA<ApiFailure>()));
    await session.logout();
    expect(session.profile, isNull);
    remote.pending!.complete([row]);
    await rejected;
    await service.drained;
    expect(cache.writes, 0);
  });
  test('401 limpia sesión y no borra caché existente', () async {
    await login();
    await service.load(refresh: true);
    remote.failure = ApiFailure.fromHttpStatus(401);
    await expectLater(service.load(refresh: true), throwsA(isA<ApiFailure>()));
    expect(session.profile, isNull);
    expect(cache.writes, 1);
    await expectLater(service.load(refresh: false), throwsA(isA<ApiFailure>()));
  });
}
