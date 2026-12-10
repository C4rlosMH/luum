import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/private_json_api_client.dart';
import 'package:luum/modules/favorites/application/favorites_service.dart';
import 'package:luum/modules/favorites/data/local/private_favorites_store.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/favorites/domain/repositories/favorites_repository.dart';
import 'package:luum/modules/sync/data/repositories/remote_favorite_sync_repository.dart';
import 'package:luum/modules/sync/domain/entities/favorite_sync_receipt.dart';
import 'package:luum/modules/sync/domain/entities/pending_favorite_operation.dart';
import 'package:luum/modules/sync/domain/repositories/favorite_sync_repository.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';
import '../../../tool/fixtures/demo_favorites_repository.dart';

const account = '00000000-0000-4000-8000-000000000001';
const poi = '00000000-0000-4000-8000-000000000303';
const otherPoi = '00000000-0000-4000-8000-000000000304';
const operationId = '00000000-0000-4000-8000-000000000305';
const recordId = '00000000-0000-4000-8000-000000000306';
final operation = PendingFavoriteOperation(
  operationId: operationId,
  targetId: poi,
  baseVersion: '0',
  save: true,
);

final class _Client implements PrivateJsonApiClient {
  Object? response;
  @override
  Future<Object?> requestPrivateJson(
    String path, {
    required PrivateJsonMethod method,
    required int expectedStatus,
    Map<String, Object?>? body,
    String? bearer,
  }) async {
    expect(path, '/api/v1/me/sync');
    expect(method, PrivateJsonMethod.post);
    expect(expectedStatus, 200);
    expect(body, operation.toJson());
    expect(bearer, 'test-bearer');
    return response;
  }
}

final class _Server implements FavoritesRepository, FavoriteSyncRepository {
  final demo = DemoFavoritesRepository();
  final calls = <String>[];
  ApiFailure? postFailure;
  String? failOperationId;
  bool failRead = false;
  Completer<void>? gate;
  final entered = Completer<void>();
  List<FavoriteRecord>? overrideRows;
  @override
  Future<List<FavoriteRecord>> list(String bearer) async {
    if (failRead) {
      throw const ApiFailure.connection();
    }
    return overrideRows ?? await demo.list(bearer);
  }

  @override
  Future<FavoriteSyncReceipt> apply(
    String bearer,
    PendingFavoriteOperation operation,
  ) async {
    calls.add(operation.operationId);
    if (!entered.isCompleted) {
      entered.complete();
    }
    await gate?.future;
    final failure =
        failOperationId == null || failOperationId == operation.operationId
        ? postFailure
        : null;
    if (failure != null) {
      throw failure;
    }
    return demo.apply(bearer, operation);
  }
}

Map<String, Object?> response({
  String id = operationId,
  Object version = '1',
  bool deleted = false,
}) => {
  'operationId': id,
  'replayed': false,
  'result': {'id': recordId, 'version': version, 'deleted': deleted},
};

void main() {
  test(
    'POST sync conserva UUID, destino, versión y lee recibo estricto',
    () async {
      final client = _Client()..response = response();
      final receipt = await RemoteFavoriteSyncRepository(client)
          .apply('test-bearer', operation);
      expect(receipt.id, recordId);
      expect(receipt.version, '1');
      expect(receipt.replayed, isFalse);
    },
  );
  test('rechaza recibos de otra operación, versiones no canónicas y estado incorrecto', () async {
    final client = _Client();
    final remote = RemoteFavoriteSyncRepository(client);
    for (final invalid in [
      response(id: otherPoi),
      response(version: 1),
      response(version: '2'),
      response(version: '01'),
      response(deleted: true),
      {...response(), 'unexpected': 1},
    ]) {
      client.response = invalid;
      await expectLater(
        remote.apply('test-bearer', operation),
        throwsA(isA<ApiFailure>()),
      );
    }
  });
  group('sincronización durable', () {
    late Directory root;
    late PrivateFavoritesStore store;
    late SessionService session;
    late _Server server;
    late FavoritesService service;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('luum-sync-test-');
      store = PrivateFavoritesStore(root);
      session = SessionService(DemoAuthRepository());
      server = _Server();
      service = FavoritesService(
        session,
        server,
        store,
        edits: store,
        sync: server,
      );
      await session.login('demo@example.test', 'LuumDemo2026!');
      await service.load(refresh: true);
    });
    tearDown(() async {
      session.close();
      await service.drained;
      await root.delete(recursive: true);
    });
    test(
      'guarda y retira con confirmación y conserva otras operaciones',
      () async {
        await service.edit(otherPoi, save: true);
        await service.edit(poi, save: true);
        final saved = await service.synchronize(poi);
        expect(saved.pending, isNull);
        expect(saved.confirmedSaved, isTrue);
        expect((await store.inspect(account, otherPoi)).pending, isNotNull);
        await service.edit(poi, save: false);
        final removed = await service.synchronize(poi);
        expect(removed.pending, isNull);
        expect(removed.confirmedSaved, isFalse);
        expect(
          (await store.read(account))!
              .singleWhere((row) => row.poiId == poi)
              .version,
          '2',
        );
        expect(server.calls.length, 2);
      },
    );
    test('POST exitoso y GET fallido conserva UUID; repetición aplica una sola vez', () async {
      final pending = (await service.edit(poi, save: true)).pending!;
      server.failRead = true;
      await expectLater(service.synchronize(poi), throwsA(isA<ApiFailure>()));
      final reopened = PrivateFavoritesStore(root);
      expect(
        (await reopened.inspect(account, poi)).pending!.operationId,
        pending.operationId,
      );
      server.failRead = false;
      final state = await service.synchronize(poi);
      expect(state.pending, isNull);
      expect(server.calls, [pending.operationId, pending.operationId]);
      expect(
        (await reopened.read(account))!
            .singleWhere((row) => row.poiId == poi)
            .version,
        '1',
      );
    });
    test(
      'conflicto mantiene copia y operación sin sobrescribir servidor',
      () async {
        final pending = (await service.edit(poi, save: true)).pending!;
        server.postFailure = ApiFailure.fromHttpStatus(409);
        await expectLater(service.synchronize(poi), throwsA(isA<ApiFailure>()));
        expect(
          (await store.inspect(account, poi)).pending!.toJson(),
          pending.toJson(),
        );
        expect(
          (await store.read(account))!.any((row) => row.poiId == poi),
          isFalse,
        );
      },
    );
    test('recibo anterior no revierte snapshot más reciente', () async {
      final pending = (await service.edit(poi, save: true)).pending!;
      final receipt = await server.demo.apply('demo', pending);
      final next = PendingFavoriteOperation(
        operationId: operationId,
        targetId: poi,
        baseVersion: receipt.version,
        save: false,
      );
      await server.demo.apply('demo', next);
      final state = await service.synchronize(poi);
      expect(state.pending, isNull);
      expect(state.saved, isFalse);
      expect(
        (await store.read(account))!
            .singleWhere((row) => row.poiId == poi)
            .version,
        '2',
      );
    });
    test('inventario sin destino confirmado no elimina intención', () async {
      final pending = (await service.edit(poi, save: true)).pending!;
      server.overrideRows = [];
      await expectLater(service.synchronize(poi), throwsA(isA<ApiFailure>()));
      expect(
        (await store.inspect(account, poi)).pending!.toJson(),
        pending.toJson(),
      );
    });
    test('enumera pendientes durables y separadas por cuenta', () async {
      final a = (await service.edit(poi, save: true)).pending!;
      final b = (await service.edit(otherPoi, save: true)).pending!;
      final reopened = PrivateFavoritesStore(root);
      final list = await reopened.pending(account);
      expect(
        list.map((row) => row.operationId),
        unorderedEquals([a.operationId, b.operationId]),
      );
      expect(await reopened.pending(otherPoi), isEmpty);
      expect(await service.pending(), hasLength(2));
    });
    test(
      'lote acotado reutiliza confirmación y no duplica al repetir',
      () async {
        await service.edit(poi, save: true);
        await service.edit(otherPoi, save: true);
        expect(await service.synchronizePending(limit: 1), 1);
        expect(await service.pending(), hasLength(1));
        expect(await service.synchronizePending(), 1);
        expect(await service.pending(), isEmpty);
        expect(await service.synchronizePending(), 0);
        expect(server.calls.toSet(), hasLength(2));
        expect(server.calls, hasLength(2));
      },
    );
    test(
      'conflicto detiene lote y conserva UUID de operación fallida',
      () async {
        await service.edit(poi, save: true);
        await service.edit(otherPoi, save: true);
        final queue = await service.pending();
        server.failOperationId = queue.last.operationId;
        server.postFailure = ApiFailure.fromHttpStatus(409);
        await expectLater(
          service.synchronizePending(),
          throwsA(isA<ApiFailure>()),
        );
        expect(
          (await service.pending()).single.operationId,
          queue.last.operationId,
        );
        expect(server.calls, queue.map((row) => row.operationId).toList());
        server.postFailure = null;
        expect(await service.synchronizePending(), 1);
        expect(server.calls.last, queue.last.operationId);
      },
    );
    test('lote rechaza límites y no envía sin sesión', () async {
      await service.edit(poi, save: true);
      await expectLater(
        service.synchronizePending(limit: 0),
        throwsArgumentError,
      );
      await expectLater(
        service.synchronizePending(limit: 11),
        throwsArgumentError,
      );
      await session.logout();
      await expectLater(
        service.synchronizePending(),
        throwsA(isA<ApiFailure>()),
      );
      expect(server.calls, isEmpty);
      expect(await store.pending(account), hasLength(1));
    });
    test(
      'logout durante lote detiene otros envíos y conserva pendientes',
      () async {
        await service.edit(poi, save: true);
        await service.edit(otherPoi, save: true);
        server.gate = Completer<void>();
        final running = service.synchronizePending();
        final rejected = expectLater(running, throwsA(isA<ApiFailure>()));
        await server.entered.future;
        await session.logout();
        server.gate!.complete();
        await rejected;
        expect(server.calls, hasLength(1));
        expect(await store.pending(account), hasLength(2));
      },
    );
    test(
      'logout durante POST impide publicar resultado y permite reintento',
      () async {
        final pending = (await service.edit(poi, save: true)).pending!;
        server.gate = Completer<void>();
        final running = service.synchronize(poi);
        final rejected = expectLater(running, throwsA(isA<ApiFailure>()));
        await server.entered.future;
        await session.logout();
        server.gate!.complete();
        await rejected;
        expect(
          (await store.inspect(account, poi)).pending!.operationId,
          pending.operationId,
        );
        await session.login('demo@example.test', 'LuumDemo2026!');
        expect((await service.synchronize(poi)).pending, isNull);
        expect(server.calls, [pending.operationId, pending.operationId]);
      },
    );
  });
}
