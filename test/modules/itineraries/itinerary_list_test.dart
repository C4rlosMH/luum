import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/private_json_api_client.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/favorites/data/local/private_favorites_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_service.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_cache.dart';
import 'package:luum/modules/itineraries/data/models/itinerary_list_codec.dart';
import 'package:luum/modules/itineraries/data/repositories/remote_itinerary_repository.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_repository.dart';
import 'package:luum/modules/itineraries/presentation/controllers/itinerary_list_controller.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

const a = '00000000-0000-4000-8000-000000000001';
const b = '00000000-0000-4000-8000-000000000002';
const tripId = '00000000-0000-4000-8000-000000000080';
const poi = '00000000-0000-4000-8000-000000000003';
Map<String, Object?> row({
  String? start = '2026-12-10',
  String? end = '2026-12-12',
  String version = '9223372036854775807',
}) => {
  'id': tripId,
  'name': 'Viaje',
  'startDate': start,
  'endDate': end,
  'version': version,
};
List<ItinerarySummary> records() => ItineraryListCodec.decode([row()]);

final class FakeClient implements PrivateJsonApiClient {
  Object? result = [row()];
  @override
  Future<Object?> requestPrivateJson(
    String path, {
    required PrivateJsonMethod method,
    required int expectedStatus,
    Map<String, Object?>? body,
    String? bearer,
  }) async {
    expect(path, '/api/v1/me/itineraries');
    expect(method, PrivateJsonMethod.get);
    expect(expectedStatus, 200);
    expect(body, isNull);
    expect(bearer, 'token');
    return result;
  }
}

final class DelayedRepository implements ItineraryRepository {
  final requested = Completer<void>();
  final response = Completer<List<ItinerarySummary>>();
  @override
  Future<List<ItinerarySummary>> list(String bearer) {
    requested.complete();
    return response.future;
  }
}

void main() {
  test('contrato remoto exacto y versión sin pérdida', () async {
    final client = FakeClient();
    final remote = RemoteItineraryRepository(client);
    expect((await remote.list('token')).single.version, '9223372036854775807');
    client.result = [];
    expect(await remote.list('token'), isEmpty);
    client.result = [
      {'id': tripId},
    ];
    await expectLater(remote.list('token'), throwsA(isA<ApiFailure>()));
  });
  test(
    'rechaza fechas inexistentes, invertidas, versión no canónica y duplicados',
    () {
      for (final invalid in [
        [row(start: '2026-02-30')],
        [row(start: '2026-12-13')],
        [row(version: '01')],
        [row(), row()],
      ]) {
        expect(() => ItineraryListCodec.decode(invalid), throwsFormatException);
      }
      expect(
        ItineraryListCodec.decode([row(start: null, end: null)])
            .single
            .startDate,
        isNull,
      );
    },
  );
  test('rechaza copia que supera el presupuesto UTF-8', () {
    final many = List.generate(
      100,
      (i) => ItinerarySummary(
        id: '00000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
        name: List.filled(160, 'á').join(),
        startDate: null,
        endDate: null,
        version: '1',
      ),
    );
    expect(() => ItineraryListCodec.encode(many), throwsFormatException);
  });
  group('SQLite y cuenta', () {
    late Directory root;
    late PrivateAccountStore shared;
    late PrivateItineraryCache cache;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('luum-trip-test-');
      shared = PrivateAccountStore(root);
      cache = PrivateItineraryCache(shared);
    });
    tearDown(() async {
      await root.delete(recursive: true);
    });
    test('ausencia, vacío, reapertura y aislamiento por cuenta', () async {
      expect(await cache.read(a), isNull);
      await cache.replace(a, []);
      expect(await cache.read(a), isEmpty);
      await cache.replace(a, records());
      expect(await cache.read(b), isNull);
      final reopened = PrivateItineraryCache(PrivateAccountStore(root));
      expect((await reopened.read(a))!.single.name, 'Viaje');
    });
    test('inventario no modifica favoritos ni la cola pendiente', () async {
      final favorites = PrivateFavoritesStore.withAccounts(shared);
      await favorites.replace(a, []);
      final pending = (await favorites.stage(a, poi, save: true)).pending!;
      await cache.replace(a, records());
      expect(await favorites.read(a), isEmpty);
      expect(
        (await favorites.inspect(a, poi)).pending!.operationId,
        pending.operationId,
      );
      expect((await cache.read(a))!.single.id, tripId);
    });
    test(
      'migración v2 a v4 conserva cola, dueño y copia de favoritos',
      () async {
        final favorites = PrivateFavoritesStore.withAccounts(shared);
        await favorites.replace(a, []);
        final pending = (await favorites.stage(a, poi, save: true)).pending!;
        final db = PrivateAccountDatabase(
          SqliteConnection.openFile(
            File.fromUri(root.uri.resolve('account-$a.sqlite')),
          ),
        );
        await db.customStatement('DROP TABLE recovered_itinerary_references');
        await db.customStatement('DROP TABLE confirmed_itinerary_replaces');
        await db.customStatement('DROP TABLE pending_itinerary_replaces');
        await db.customStatement('DROP TABLE confirmed_itinerary_creates');
        await db.customStatement('DROP TABLE pending_itinerary_creates');
        await db.customStatement('DROP TABLE itinerary_draft_stops');
        await db.customStatement('DROP TABLE itinerary_drafts');
        await db.customStatement('DROP TABLE itinerary_list_snapshot');
        await db.customStatement('PRAGMA user_version = 2');
        await db.close();
        expect(await cache.read(a), isNull);
        expect(await favorites.read(a), isEmpty);
        expect(
          (await favorites.inspect(a, poi)).pending!.operationId,
          pending.operationId,
        );
      },
    );
    test('visitante no lee y logout invalida respuesta en vuelo', () async {
      final session = SessionService(DemoAuthRepository());
      addTearDown(session.close);
      final remote = DelayedRepository();
      final service = ItineraryService(session, remote, cache);
      await expectLater(
        service.load(refresh: false),
        throwsA(isA<ApiFailure>()),
      );
      await session.login('demo@example.test', 'LuumDemo2026!');
      final request = service.load(refresh: true);
      final rejected = expectLater(request, throwsA(isA<ApiFailure>()));
      await remote.requested.future;
      await session.logout();
      remote.response.complete(records());
      await rejected;
      expect(await cache.read(a), isNull);
    });
  });
  test('controlador descarta respuesta después de dispose', () async {
    final response = Completer<List<ItinerarySummary>?>();
    final controller = ItineraryListController(
      ({required bool refresh}) => response.future,
    );
    final request = controller.load(refresh: true);
    controller.dispose();
    response.complete(records());
    await request;
    expect(controller.rows, isNull);
  });
}
