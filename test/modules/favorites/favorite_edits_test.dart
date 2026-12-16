import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import 'package:luum/modules/favorites/application/favorites_service.dart';
import 'package:luum/modules/favorites/data/local/private_favorites_store.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/sync/domain/entities/pending_favorite_operation.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';
import '../../../tool/fixtures/demo_favorites_repository.dart';

const account = '00000000-0000-4000-8000-000000000001';
const other = '00000000-0000-4000-8000-000000000002';
const poi = '00000000-0000-4000-8000-000000000003';
const recordId = '00000000-0000-4000-8000-000000000004';
FavoriteRecord record({bool deleted = false, String version = '2'}) =>
    FavoriteRecord(
      id: recordId,
      poiId: poi,
      eventId: null,
      version: version,
      deleted: deleted,
    );

void main() {
  late Directory root;
  late PrivateFavoritesStore store;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-edits-test-');
    store = PrivateFavoritesStore(root);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });
  test('sin snapshot no inventa versión de guardado', () async {
    expect((await store.inspect(account, poi)).hasSnapshot, isFalse);
    await expectLater(store.stage(account, poi, save: true), throwsStateError);
  });
  test(
    'guardado nuevo persiste y reintento conserva UUID y versión 0',
    () async {
      await store.replace(account, []);
      final first = (await store.stage(account, poi, save: true)).pending!;
      final reopened = PrivateFavoritesStore(root);
      final second = (await reopened.stage(account, poi, save: true)).pending!;
      expect(second.toJson(), first.toJson());
      expect(second.toJson(), {
        'operationId': first.operationId,
        'action': 'save',
        'payload': {'id': poi, 'version': '0'},
      });
      expect(first.operationId[14], '4');
      expect('89ab'.contains(first.operationId[19]), isTrue);
      expect(await reopened.read(account), isEmpty);
    },
  );
  test(
    'retirar utiliza versión confirmada, no ID del registro de servidor',
    () async {
      await store.replace(account, [record(version: '9223372036854775807')]);
      final state = await store.stage(account, poi, save: false);
      expect(state.saved, isFalse);
      expect(state.confirmedSaved, isTrue);
      expect(state.pending!.toJson()['payload'], {
        'id': poi,
        'version': '9223372036854775807',
      });
      expect((await store.read(account))!.single.deleted, isFalse);
    },
  );
  test(
    'reactivar tombstone conserva versión y refresh no altera cola',
    () async {
      await store.replace(account, [record(deleted: true)]);
      final pending = (await store.stage(account, poi, save: true)).pending!;
      await store.replace(account, [record(version: '3')]);
      expect(
        (await store.inspect(account, poi)).pending!.toJson(),
        pending.toJson(),
      );
    },
  );
  test('no duplica un estado confirmado ni muta operación pendiente', () async {
    await store.replace(account, [record()]);
    expect((await store.stage(account, poi, save: true)).pending, isNull);
    await store.stage(account, poi, save: false);
    await expectLater(store.stage(account, poi, save: true), throwsStateError);
    expect((await store.inspect(account, poi)).pending!.save, isFalse);
  });
  test('cola aislada entre cuentas', () async {
    await store.replace(account, []);
    await store.stage(account, poi, save: true);
    await store.replace(other, []);
    expect((await store.inspect(other, poi)).pending, isNull);
  });
  test(
    'servicio privado rechaza visitante y conserva cambios tras logout',
    () async {
      final session = SessionService(DemoAuthRepository());
      addTearDown(session.close);
      final service = FavoritesService(
        session,
        DemoFavoritesRepository(),
        store,
        edits: store,
      );
      await expectLater(
        service.edit(poi, save: true),
        throwsA(isA<ApiFailure>()),
      );
      await session.login('demo@example.test', 'LuumDemo2026!');
      await service.edit(poi, refresh: true);
      final saved = await service.edit(poi, save: true);
      await session.logout();
      await expectLater(service.edit(poi), throwsA(isA<ApiFailure>()));
      await session.login('demo@example.test', 'LuumDemo2026!');
      expect(
        (await service.edit(poi)).pending!.toJson(),
        saved.pending!.toJson(),
      );
    },
  );
  test(
    'migración v1 a v3 conserva propietario, snapshot y tombstone',
    () async {
      final file = File.fromUri(root.uri.resolve('account-$account.sqlite'));
      // Create v1 using the raw executor before Drift opens the v2 database.
      final executor = SqliteConnection.openFile(file);
      // Use the current schema, then remove tables introduced after v1 in this synthetic fixture.
      final db = PrivateAccountDatabase(executor);
      await db.customStatement(
        'INSERT INTO private_owner (slot, account_id, has_snapshot) VALUES (1, ?, 1)',
        [account],
      );
      await db.customStatement(
        'INSERT INTO favorite_records (id, poi_id, version, deleted) VALUES (?, ?, ?, 1)',
        [recordId, poi, '2'],
      );
      await db.customStatement('DROP TABLE recovered_itinerary_references');
      await db.customStatement('DROP TABLE confirmed_itinerary_replaces');
      await db.customStatement('DROP TABLE pending_itinerary_replaces');
      await db.customStatement('DROP TABLE confirmed_itinerary_creates');
      await db.customStatement('DROP TABLE pending_itinerary_creates');
      await db.customStatement('DROP TABLE itinerary_draft_stops');
      await db.customStatement('DROP TABLE itinerary_drafts');
      await db.customStatement('DROP TABLE itinerary_list_snapshot');
      await db.customStatement('DROP TABLE pending_favorite_operations');
      await db.customStatement('PRAGMA user_version = 1');
      await db.close();
      expect((await store.read(account))!.single.deleted, isTrue);
      expect(
        (await store.stage(account, poi, save: true)).pending!.baseVersion,
        '2',
      );
    },
  );
  test(
    'contrato de versión rechaza negativos, ceros no canónicos y desborde',
    () {
      for (final value in ['-1', '01', '9223372036854775808', '1\n']) {
        expect(
          () => PendingFavoriteOperation(
            operationId: recordId,
            targetId: poi,
            baseVersion: value,
            save: true,
          ),
          throwsFormatException,
        );
      }
    },
  );
}
