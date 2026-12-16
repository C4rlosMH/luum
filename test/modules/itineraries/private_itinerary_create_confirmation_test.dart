import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_create_dispatcher.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_create_repository.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryDraft draft({int local = 21, String name = 'Viaje'}) => ItineraryDraft(
  id: id(local),
  name: name,
  stops: [DraftPlace(id: id(22), name: 'Lugar')],
);

ItineraryCreateOperation op({int local = 21, int operation = 25}) =>
    ItineraryCreateOperation(
      operationId: id(operation),
      draft: draft(local: local),
      selections: [
        ItineraryStopSelection(
          poiId: id(22),
          stationId: id(23),
          stopId: id(24),
        ),
      ],
    );

ItineraryCreateReceipt receipt({
  int operation = 25,
  int remote = 26,
  bool replayed = false,
}) => ItineraryCreateReceipt(
  operationId: id(operation),
  id: id(remote),
  version: '1',
  replayed: replayed,
);

final class _Remote implements ItineraryCreateRepository {
  final entered = Completer<void>();
  final response = Completer<ItineraryCreateReceipt>();

  @override
  Future<ItineraryCreateReceipt> apply(
    String bearer,
    ItineraryCreateOperation operation,
  ) {
    entered.complete();
    return response.future;
  }
}

void main() {
  late Directory root;
  late PrivateAccountStore accounts;
  late PrivateItineraryDrafts drafts;
  late PrivateItineraryCreateQueue queue;
  late PrivateItineraryCreateConfirmation confirmations;
  final account = DemoAuthRepository.account.id;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-create-confirmation-');
    accounts = PrivateAccountStore(root);
    drafts = PrivateItineraryDrafts(accounts);
    queue = PrivateItineraryCreateQueue(accounts);
    confirmations = PrivateItineraryCreateConfirmation(accounts);
    await drafts.save(account, draft(), create: true);
    await queue.stage(account, op());
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test(
    'confirma y retira la cola sin perder el borrador; reabre y aísla',
    () async {
      final link = await confirmations.confirm(account, op(), receipt());
      expect(link.remoteId, id(26));
      expect(link.draftId, id(21));
      expect(await queue.list(account), isEmpty);
      expect((await drafts.list(account)).single.stops.single.id, id(22));
      final reopened = PrivateItineraryCreateConfirmation(
        PrivateAccountStore(root),
      );
      expect((await reopened.find(account, id(21)))!.remoteId, id(26));
      expect(await reopened.find(id(99), id(21)), isNull);
      await expectLater(
        queue.stage(account, op(operation: 27)),
        throwsStateError,
      );
    },
  );

  test(
    'confirmación repetida conserva identidad; contradicción se rechaza',
    () async {
      await confirmations.confirm(account, op(), receipt());
      final repeated = await confirmations.confirm(
        account,
        op(),
        receipt(replayed: true),
      );
      expect(repeated.remoteId, id(26));
      await expectLater(
        confirmations.confirm(account, op(), receipt(remote: 27)),
        throwsStateError,
      );
      expect((await confirmations.find(account, id(21)))!.remoteId, id(26));
    },
  );

  test('recibo incorrecto o ajeno no retira operación', () async {
    await expectLater(
      confirmations.confirm(account, op(), receipt(operation: 27)),
      throwsFormatException,
    );
    await expectLater(
      confirmations.confirm(id(99), op(), receipt()),
      throwsStateError,
    );
    expect((await queue.list(account)).single.operationId, id(25));
    expect(await confirmations.find(account, id(21)), isNull);
  });

  test('edición posterior al envío se conserva al confirmar', () async {
    await drafts.save(account, draft(name: 'Cambios locales'), create: false);
    await confirmations.confirm(account, op(), receipt());
    expect((await drafts.list(account)).single.name, 'Cambios locales');
    final snapshot = await accounts.use(
      account,
      (db) async =>
          (await db
                  .customSelect(
                    'SELECT payload FROM confirmed_itinerary_creates',
                  )
                  .getSingle())
              .read<String>('payload'),
    );
    expect(snapshot, contains('"name":"Viaje"'));
  });

  test('reabre el contenido confirmado y detecta ediciones locales', () async {
    await confirmations.confirm(account, op(), receipt());
    final reopened = PrivateItineraryCreateConfirmation(
      PrivateAccountStore(root),
    );
    final link = (await reopened.find(account, id(21)))!;
    expect(link.submitted.toJson(), op().toJson());
    expect(link.submitted.matchesDraft(draft()), isTrue);
    await drafts.save(account, draft(name: 'Editado'), create: false);
    expect(
      link.submitted.matchesDraft((await drafts.list(account)).single),
      isFalse,
    );
    await drafts.save(account, draft(), create: false);
    expect(
      link.submitted.matchesDraft((await drafts.list(account)).single),
      isTrue,
    );
    expect(await queue.list(account), isEmpty);
  });

  test('rechaza contenido confirmado contradictorio sin crear otra operación', () async {
    await confirmations.confirm(account, op(), receipt());
    await accounts.use(account, (db) async {
      await db.customStatement(
        'UPDATE confirmed_itinerary_creates SET payload = ? WHERE draft_id = ?',
        ['{}', id(21)],
      );
    });
    await expectLater(
      confirmations.find(account, id(21)),
      throwsFormatException,
    );
    expect(await queue.list(account), isEmpty);
    await expectLater(
      queue.stage(account, op(operation: 27)),
      throwsStateError,
    );
  });

  test('una identidad remota no puede vincular dos borradores', () async {
    await confirmations.confirm(account, op(), receipt());
    await drafts.save(account, draft(local: 31), create: true);
    final second = op(local: 31, operation: 35);
    await queue.stage(account, second);
    await expectLater(
      confirmations.confirm(account, second, receipt(operation: 35)),
      throwsStateError,
    );
    expect((await queue.list(account)).single.operationId, id(35));
    expect(await confirmations.find(account, id(31)), isNull);
  });

  test('migración v6 a v7 conserva operación pendiente y paradas', () async {
    final db = PrivateAccountDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('account-$account.sqlite')),
      ),
    );
    try {
      await db.customStatement('DROP TABLE recovered_itinerary_references');
      await db.customStatement('DROP TABLE confirmed_itinerary_replaces');
      await db.customStatement('DROP TABLE pending_itinerary_replaces');
      await db.customStatement('DROP TABLE confirmed_itinerary_creates');
      await db.customStatement('PRAGMA user_version = 6');
    } finally {
      await db.close();
    }
    expect((await queue.list(account)).single.toJson(), op().toJson());
    expect((await drafts.list(account)).single.stops.single.id, id(22));
    expect(await confirmations.find(account, id(21)), isNull);
    await confirmations.confirm(account, op(), receipt());
    expect(await queue.list(account), isEmpty);
  });

  test('despachador confirma antes de devolver el recibo', () async {
    final session = SessionService(DemoAuthRepository());
    addTearDown(session.close);
    await session.login('demo@example.test', 'LuumDemo2026!');
    final remote = _Remote();
    final dispatcher = ItineraryCreateDispatcher(
      session,
      queue,
      remote,
      confirmation: confirmations,
    );
    final sending = dispatcher.dispatch(id(25));
    await remote.entered.future;
    remote.response.complete(receipt());
    expect((await sending).id, id(26));
    expect(await queue.list(account), isEmpty);
    expect((await confirmations.find(account, id(21)))!.remoteId, id(26));
  });

  test(
    'logout antes de recibir respuesta conserva la operación pendiente',
    () async {
      final session = SessionService(DemoAuthRepository());
      addTearDown(session.close);
      await session.login('demo@example.test', 'LuumDemo2026!');
      final remote = _Remote();
      final dispatcher = ItineraryCreateDispatcher(
        session,
        queue,
        remote,
        confirmation: confirmations,
      );
      final sending = dispatcher.dispatch(id(25));
      final assertion = expectLater(
        sending,
        throwsA(
          isA<ApiFailure>().having(
            (e) => e.kind,
            'kind',
            ApiFailureKind.cancelled,
          ),
        ),
      );
      await remote.entered.future;
      await session.logout();
      remote.response.complete(receipt());
      await assertion;
      expect(await queue.list(account), hasLength(1));
      expect(await confirmations.find(account, id(21)), isNull);
    },
  );
}
