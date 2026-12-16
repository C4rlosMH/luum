import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/favorites/data/local/private_favorites_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_service.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_cache.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/presentation/controllers/itinerary_list_controller.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';
import '../../../tool/fixtures/demo_itinerary_repository.dart';

const a = '00000000-0000-4000-8000-000000000001';
const b = '00000000-0000-4000-8000-000000000002';
const id = '00000000-0000-4000-8000-000000000003';
ItineraryDraft draft({String name = 'Viaje', String? start, String? end}) =>
    ItineraryDraft(id: id, name: name, startDate: start, endDate: end);

void main() {
  test('valida nombre, fechas reales y orden; admite fechas opcionales', () {
    expect(draft(name: ' Viaje ').name, 'Viaje');
    expect(draft().startDate, isNull);
    expect(() => draft(name: '  '), throwsFormatException);
    expect(
      () => draft(name: List.filled(161, 'a').join()),
      throwsFormatException,
    );
    expect(() => draft(start: '2026-02-30'), throwsFormatException);
    expect(
      () => draft(start: '2026-12-12', end: '2026-12-11'),
      throwsFormatException,
    );
  });
  group('SQLite v5', () {
    late Directory root;
    late PrivateAccountStore accounts;
    late PrivateItineraryDrafts store;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('luum-drafts-');
      accounts = PrivateAccountStore(root);
      store = PrivateItineraryDrafts(accounts);
    });
    tearDown(() async {
      await root.delete(recursive: true);
    });
    test('crea, edita, reabre y aísla por cuenta', () async {
      expect(await store.list(a), isEmpty);
      await store.save(a, draft(), create: true);
      await store.save(
        a,
        draft(name: 'Editado', start: '2026-12-10'),
        create: false,
      );
      expect(await store.list(b), isEmpty);
      final reopened = PrivateItineraryDrafts(PrivateAccountStore(root));
      final row = (await reopened.list(a)).single;
      expect(row.id, id);
      expect(row.name, 'Editado');
      expect(row.startDate, '2026-12-10');
    });
    test(
      'no sobreescribe identidad existente ni edita una inexistente',
      () async {
        await expectLater(
          store.save(a, draft(), create: false),
          throwsStateError,
        );
        await store.save(a, draft(), create: true);
        await expectLater(
          store.save(a, draft(name: 'Duplicado'), create: true),
          throwsA(isA<Exception>()),
        );
        expect((await store.list(a)).single.name, 'Viaje');
      },
    );
    test('migración v3 a v5 conserva favoritos, cola e inventario', () async {
      final favorites = PrivateFavoritesStore.withAccounts(accounts);
      await favorites.replace(a, []);
      final pending = (await favorites.stage(a, id, save: true)).pending!;
      final cache = PrivateItineraryCache(accounts);
      final summary = ItinerarySummary(
        id: id,
        name: 'Confirmado',
        startDate: null,
        endDate: null,
        version: '1',
      );
      await cache.replace(a, [summary]);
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
      await db.customStatement('PRAGMA user_version = 3');
      await db.close();
      expect(await store.list(a), isEmpty);
      await store.save(a, draft(), create: true);
      expect((await cache.read(a))!.single.name, 'Confirmado');
      expect(
        (await favorites.inspect(a, id)).pending!.operationId,
        pending.operationId,
      );
      expect(await favorites.read(a), isEmpty);
    });
    test('v4 a v5 conserva borradores y guarda orden de paradas', () async {
      await store.save(a, draft(), create: true);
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
      await db.customStatement('PRAGMA user_version = 4');
      await db.close();
      expect((await store.list(a)).single.stops, isEmpty);
      final first = DraftPlace(id: a, name: 'Primera');
      final second = DraftPlace(id: b, name: 'Segunda');
      await store.save(
        a,
        ItineraryDraft(id: id, name: 'Viaje', stops: [second, first]),
        create: false,
      );
      final reopened = PrivateItineraryDrafts(PrivateAccountStore(root));
      expect((await reopened.list(a)).single.stops.map((p) => p.id), [b, a]);
      expect(await reopened.list(b), isEmpty);
      await store.save(
        a,
        ItineraryDraft(id: id, name: 'Viaje', stops: [first]),
        create: false,
      );
      expect((await reopened.list(a)).single.stops.single.id, a);
    });
    test('rechaza lugares repetidos y referencias inválidas', () {
      final place = DraftPlace(id: a, name: 'Lugar');
      expect(
        () => ItineraryDraft(id: id, name: 'Viaje', stops: [place, place]),
        throwsFormatException,
      );
      expect(() => DraftPlace(id: 'mal', name: 'Lugar'), throwsFormatException);
    });
    test('servicio requiere sesión y crea sin red ni versión remota', () async {
      final session = SessionService(DemoAuthRepository());
      addTearDown(session.close);
      final service = ItineraryService(
        session,
        DemoItineraryRepository(),
        PrivateItineraryCache(accounts),
        drafts: store,
      );
      await expectLater(service.listDrafts(), throwsA(isA<ApiFailure>()));
      await session.login('demo@example.test', 'LuumDemo2026!');
      final created = (await service.saveDraft(null, name: ' Viaje ')).single;
      expect(created.name, 'Viaje');
      final edited = (await service.saveDraft(
        created.id,
        name: 'Nuevo',
      )).single;
      expect(edited.id, created.id);
      await session.logout();
      await expectLater(
        service.saveDraft(null, name: 'Otro'),
        throwsA(isA<ApiFailure>()),
      );
      expect((await store.list(a)).single.name, 'Nuevo');
    });
  });
  test(
    'controlador carga borradores incluso cuando falla el inventario',
    () async {
      final controller = ItineraryListController(
        ({required bool refresh}) async => throw StateError('Sin red'),
        loadDrafts: () async => [draft()],
        saveDraft: (
          id, {
          required name,
          startDate,
          endDate,
          required stops,
        }) async => [draft(name: name)],
      );
      addTearDown(controller.dispose);
      await controller.load(refresh: true);
      expect(controller.message, isNotNull);
      expect(controller.drafts!.single.name, 'Viaje');
      expect(await controller.saveDraft(id, name: 'Editado'), isTrue);
      expect(controller.drafts!.single.name, 'Editado');
    },
  );
  test('controlador descarta guardado terminado después de dispose', () async {
    final result = Completer<List<ItineraryDraft>>();
    final controller = ItineraryListController(
      ({required bool refresh}) async => null,
      loadDrafts: () async => [],
      saveDraft: (id, {required name, startDate, endDate, required stops}) =>
          result.future,
    );
    final running = controller.saveDraft(null, name: 'Viaje');
    controller.dispose();
    result.complete([draft()]);
    expect(await running, isFalse);
    expect(controller.drafts, isNull);
  });
}
