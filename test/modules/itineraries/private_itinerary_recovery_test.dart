import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_recovery.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_detail.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_recovery_reference.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryRecoveryReference reference({
  int local = 2,
  int remote = 3,
  String version = '5',
  String name = 'Viaje',
}) => ItineraryRecoveryReference.fromDetail(
  detail: ItineraryDetail(
    summary: ItinerarySummary(
      id: id(remote),
      name: name,
      startDate: null,
      endDate: null,
      version: version,
    ),
    stops: [
      ItineraryStop(
        id: id(4),
        stationId: id(5),
        poiId: id(6),
        eventId: null,
        eventDateId: null,
        visitDate: null,
        notes: null,
        version: '2',
      ),
    ],
  ),
  draftId: id(local),
  placeNames: {id(6): 'Lugar'},
);

ItineraryCreateOperation creation(int local) => ItineraryCreateOperation(
  operationId: id(10),
  draft: reference(local: local).draft,
  selections: [
    ItineraryStopSelection(poiId: id(6), stationId: id(5), stopId: id(11)),
  ],
);

void main() {
  late Directory root;
  late PrivateAccountStore accounts;
  late PrivateItineraryRecovery recovery;
  late PrivateItineraryDrafts drafts;
  late PrivateItineraryCreateQueue queue;
  late PrivateItineraryCreateConfirmation confirmations;
  final account = id(1);
  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-recovery-');
    accounts = PrivateAccountStore(root);
    recovery = PrivateItineraryRecovery(accounts);
    drafts = PrivateItineraryDrafts(accounts);
    queue = PrivateItineraryCreateQueue(accounts);
    confirmations = PrivateItineraryCreateConfirmation(accounts);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test(
    'importa y reabre detalle, borrador y versiones sin fabricar recibo',
    () async {
      final result = await recovery.recover(account, reference());
      expect(result, (draftId: id(2), imported: true));
      final reopened = PrivateItineraryRecovery(PrivateAccountStore(root));
      final saved = (await reopened.find(account, id(2)))!;
      expect(saved.remoteId, id(3));
      expect(saved.version, '5');
      expect(saved.detail.stops.single.version, '2');
      expect(saved.stops.single.stopId, id(4));
      expect(saved.stops.single.stationId, id(5));
      expect(saved.matchesDraft((await drafts.list(account)).single), isTrue);
      expect(await confirmations.find(account, id(2)), isNull);
      expect(await queue.list(account), isEmpty);
    },
  );

  test(
    'repetir y consultar una versión distinta no sobrescribe cambios',
    () async {
      await recovery.recover(account, reference());
      await drafts.save(
        account,
        reference(name: 'Editado').draft,
        create: false,
      );
      final result = await recovery.recover(
        account,
        reference(local: 7, version: '6', name: 'Otro dispositivo'),
      );
      expect(result, (draftId: id(2), imported: false));
      expect((await drafts.list(account)).single.name, 'Editado');
      expect((await recovery.find(account, id(2)))!.version, '5');
      expect(await recovery.find(account, id(7)), isNull);
    },
  );

  test('otra cuenta tiene su propio vínculo', () async {
    await recovery.recover(account, reference());
    expect(await recovery.find(id(99), id(2)), isNull);
    expect(
      (await recovery.recover(id(99), reference(local: 7))).imported,
      isTrue,
    );
    expect((await drafts.list(account)).single.id, id(2));
    expect((await drafts.list(id(99))).single.id, id(7));
  });

  test(
    'reutiliza la creación local confirmada aunque se lea otra versión',
    () async {
      final op = creation(7);
      await drafts.save(account, reference(local: 7).draft, create: true);
      await queue.stage(account, op);
      await confirmations.confirm(
        account,
        op,
        ItineraryCreateReceipt(
          operationId: op.operationId,
          id: id(3),
          version: '1',
          replayed: false,
        ),
      );
      expect(await recovery.recover(account, reference()), (
        draftId: id(7),
        imported: false,
      ));
      expect((await drafts.list(account)).single.id, id(7));
      expect(await recovery.find(account, id(7)), isNull);
    },
  );

  test(
    'una creación pendiente bloquea importación de identidad desconocida',
    () async {
      final op = creation(7);
      await drafts.save(account, reference(local: 7).draft, create: true);
      await queue.stage(account, op);
      await expectLater(
        recovery.recover(account, reference()),
        throwsStateError,
      );
      expect((await drafts.list(account)).single.id, id(7));
      expect((await queue.list(account)).single.operationId, op.operationId);
    },
  );

  test(
    'un recuperado no puede volver a crearse ni recibir otra creación',
    () async {
      await recovery.recover(account, reference());
      await expectLater(queue.stage(account, creation(2)), throwsStateError);
      final op = creation(7);
      await drafts.save(account, reference(local: 7).draft, create: true);
      await queue.stage(account, op);
      await expectLater(
        confirmations.confirm(
          account,
          op,
          ItineraryCreateReceipt(
            operationId: op.operationId,
            id: id(3),
            version: '1',
            replayed: false,
          ),
        ),
        throwsStateError,
      );
      expect((await queue.list(account)).single.operationId, op.operationId);
    },
  );

  test(
    'fallo de inserción de referencia revierte el borrador y sus paradas',
    () async {
      await accounts.use(account, (db) async {
        await db.customStatement(
          "CREATE TRIGGER reject_recovery BEFORE INSERT ON recovered_itinerary_references BEGIN SELECT RAISE(ABORT, 'test-recovery-abort'); END",
        );
      });
      await expectLater(
        recovery.recover(account, reference()),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('test-recovery-abort'),
          ),
        ),
      );
      expect(await drafts.list(account), isEmpty);
      expect(await recovery.find(account, id(2)), isNull);
    },
  );

  test('referencia corrupta se rechaza sin modificar el borrador', () async {
    await recovery.recover(account, reference());
    await accounts.use(account, (db) async {
      await db.customStatement(
        "UPDATE recovered_itinerary_references SET payload = '{}'",
      );
    });
    await expectLater(recovery.find(account, id(2)), throwsFormatException);
    await expectLater(
      recovery.recover(account, reference(local: 7)),
      throwsFormatException,
    );
    expect((await drafts.list(account)).single.id, id(2));
  });

  test('migración v8 a v9 preserva borrador y creación pendiente', () async {
    final op = creation(7);
    await drafts.save(account, reference(local: 7).draft, create: true);
    await queue.stage(account, op);
    final db = PrivateAccountDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('account-$account.sqlite')),
      ),
    );
    try {
      await db.customStatement('DROP TABLE recovered_itinerary_references');
      await db.customStatement('PRAGMA user_version = 8');
    } finally {
      await db.close();
    }
    expect((await drafts.list(account)).single.id, id(7));
    expect((await queue.list(account)).single.toJson(), op.toJson());
    expect(await recovery.find(account, id(7)), isNull);
    await confirmations.confirm(
      account,
      op,
      ItineraryCreateReceipt(
        operationId: op.operationId,
        id: id(8),
        version: '1',
        replayed: false,
      ),
    );
    expect((await recovery.recover(account, reference())).imported, isTrue);
  });
}
