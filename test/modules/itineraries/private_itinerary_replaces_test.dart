import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_replaces.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_link.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryDraft draft(String name) => ItineraryDraft(
  id: id(2),
  name: name,
  stops: [DraftPlace(id: id(3), name: 'Lugar')],
);

ItineraryReplaceReceipt receipt(
  ItineraryReplaceOperation op, {
  bool replayed = false,
}) => ItineraryReplaceReceipt(
  operationId: op.operationId,
  id: op.remoteId,
  version: op.nextVersion,
  replayed: replayed,
);

void main() {
  late Directory root;
  late PrivateAccountStore accounts;
  late PrivateItineraryDrafts drafts;
  late PrivateItineraryCreateConfirmation creations;
  late PrivateItineraryReplaces updates;
  late ItineraryCreateLink creation;
  final account = id(1);

  ItineraryReplaceOperation operation({int key = 8, String name = 'Editado'}) =>
      ItineraryReplaceOperation.fromCreation(
        confirmed: creation,
        operationId: id(key),
        draft: draft(name),
      );

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-replace-');
    accounts = PrivateAccountStore(root);
    drafts = PrivateItineraryDrafts(accounts);
    creations = PrivateItineraryCreateConfirmation(accounts);
    updates = PrivateItineraryReplaces(accounts);
    final initial = draft('Original');
    await drafts.save(account, initial, create: true);
    final create = ItineraryCreateOperation(
      operationId: id(4),
      draft: initial,
      selections: [
        ItineraryStopSelection(poiId: id(3), stationId: id(5), stopId: id(6)),
      ],
    );
    await PrivateItineraryCreateQueue(accounts).stage(account, create);
    creation = await creations.confirm(
      account,
      create,
      ItineraryCreateReceipt(
        operationId: id(4),
        id: id(7),
        version: '1',
        replayed: false,
      ),
    );
    await drafts.save(account, draft('Editado'), create: false);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('persiste y reabre el payload exacto; aísla otra cuenta', () async {
    final op = operation();
    await updates.stage(account, op);
    final reopened = PrivateItineraryReplaces(PrivateAccountStore(root));
    expect((await reopened.list(account)).single.toJson(), op.toJson());
    expect(await reopened.list(id(99)), isEmpty);
    expect(await reopened.find(id(99), id(2)), isNull);
  });

  test(
    'reintento idéntico conserva payload después de editar el borrador',
    () async {
      final op = operation();
      await updates.stage(account, op);
      await drafts.save(account, draft('Edición posterior'), create: false);
      expect((await updates.stage(account, op)).toJson(), op.toJson());
      await expectLater(
        updates.stage(account, operation(key: 9, name: 'Edición posterior')),
        throwsStateError,
      );
      expect((await updates.list(account)).single.toJson(), op.toJson());
    },
  );

  test(
    'rechaza contenido que no coincide con el borrador y estación alterada',
    () async {
      await expectLater(
        updates.stage(account, operation(name: 'Otro')),
        throwsStateError,
      );
      final op = ItineraryReplaceOperation.restore(
        operationId: id(8),
        draft: draft('Editado'),
        selections: [
          ItineraryStopSelection(
            poiId: id(3),
            stationId: id(55),
            stopId: id(6),
          ),
        ],
        remoteId: id(7),
        version: '1',
      );
      await expectLater(updates.stage(account, op), throwsStateError);
      expect(await updates.list(account), isEmpty);
    },
  );

  test(
    'sin creación confirmada en la cuenta no se registra la operación',
    () async {
      await drafts.save(id(99), draft('Editado'), create: true);
      await expectLater(updates.stage(id(99), operation()), throwsStateError);
      expect(await updates.list(id(99)), isEmpty);
    },
  );

  test(
    'confirma atómicamente y preserva creación y edición posterior',
    () async {
      final op = operation();
      await updates.stage(account, op);
      await drafts.save(account, draft('Edición posterior'), create: false);
      await updates.confirm(account, op, receipt(op));
      expect(await updates.list(account), isEmpty);
      final reopened = PrivateItineraryReplaces(PrivateAccountStore(root));
      final latest = (await reopened.find(account, id(2)))!;
      expect(latest.receipt.version, '2');
      expect(latest.operation.toJson(), op.toJson());
      expect(
        (await creations.find(account, id(2)))!.submitted.name,
        'Original',
      );
      expect((await drafts.list(account)).single.name, 'Edición posterior');
      expect(
        latest.operation.matchesDraft((await drafts.list(account)).single),
        isFalse,
      );
    },
  );

  test('recibo inválido o de otra cuenta no retira el pendiente', () async {
    final op = operation();
    await updates.stage(account, op);
    final invalid = ItineraryReplaceReceipt(
      operationId: id(9),
      id: id(7),
      version: '2',
      replayed: false,
    );
    await expectLater(
      updates.confirm(account, op, invalid),
      throwsFormatException,
    );
    await expectLater(
      updates.confirm(id(99), op, receipt(op)),
      throwsStateError,
    );
    expect((await updates.list(account)).single.operationId, op.operationId);
    expect(await updates.find(account, id(2)), isNull);
  });

  test(
    'actualización sucesiva usa v2 y un recibo anterior no revierte v3',
    () async {
      final first = operation();
      await updates.stage(account, first);
      final confirmed = await updates.confirm(account, first, receipt(first));
      await updates.confirm(account, first, receipt(first, replayed: true));
      await drafts.save(account, draft('Tercera'), create: false);
      await expectLater(
        updates.stage(account, operation(key: 9, name: 'Tercera')),
        throwsStateError,
      );
      final next = ItineraryReplaceOperation.afterReplacement(
        previous: confirmed.operation,
        receipt: confirmed.receipt,
        operationId: id(9),
        draft: draft('Tercera'),
      );
      await updates.stage(account, next);
      await updates.confirm(account, next, receipt(next));
      await expectLater(
        updates.confirm(account, first, receipt(first, replayed: true)),
        throwsStateError,
      );
      expect((await updates.find(account, id(2)))!.receipt.version, '3');
    },
  );

  test('payload local corrupto no se interpreta ni elimina', () async {
    await updates.stage(account, operation());
    await accounts.use(account, (db) async {
      await db.customStatement(
        'UPDATE pending_itinerary_replaces SET payload = ?',
        ['{}'],
      );
    });
    await expectLater(updates.list(account), throwsFormatException);
    final count = await accounts.use(
      account,
      (db) async =>
          (await db
                  .customSelect(
                    'SELECT count(*) AS n FROM pending_itinerary_replaces',
                  )
                  .getSingle())
              .read<int>('n'),
    );
    expect(count, 1);
  });

  test('migración v7 a v8 conserva creación confirmada y borrador', () async {
    final db = PrivateAccountDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('account-$account.sqlite')),
      ),
    );
    try {
      await db.customStatement('DROP TABLE recovered_itinerary_references');
      await db.customStatement('DROP TABLE confirmed_itinerary_replaces');
      await db.customStatement('DROP TABLE pending_itinerary_replaces');
      await db.customStatement('PRAGMA user_version = 7');
    } finally {
      await db.close();
    }
    expect((await creations.find(account, id(2)))!.remoteId, id(7));
    expect((await drafts.list(account)).single.name, 'Editado');
    expect(await updates.list(account), isEmpty);
    await updates.stage(account, operation());
    expect(await updates.list(account), hasLength(1));
  });
}
