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
import 'package:luum/modules/itineraries/data/local/private_itinerary_replaces.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';

import 'private_itinerary_recovery_test.dart' as fixture;

String id(int n) => fixture.id(n);

ItineraryReplaceReceipt receipt(ItineraryReplaceOperation op) =>
    ItineraryReplaceReceipt(
      operationId: op.operationId,
      id: op.remoteId,
      version: op.nextVersion,
      replayed: false,
    );

void main() {
  late Directory root;
  late PrivateAccountStore accounts;
  late PrivateItineraryRecovery recovery;
  late PrivateItineraryDrafts drafts;
  late PrivateItineraryReplaces updates;
  final account = id(1);

  ItineraryReplaceOperation first() => ItineraryReplaceOperation.fromRecovery(
    recovered: fixture.reference(),
    operationId: id(20),
    draft: fixture.reference(name: 'Editado').draft,
  );

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-recovered-replace-');
    accounts = PrivateAccountStore(root);
    recovery = PrivateItineraryRecovery(accounts);
    drafts = PrivateItineraryDrafts(accounts);
    updates = PrivateItineraryReplaces(accounts);
    await recovery.recover(account, fixture.reference());
    await drafts.save(
      account,
      fixture.reference(name: 'Editado').draft,
      create: false,
    );
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test(
    'recuperado: persiste exactamente y reabre sin fabricar creación',
    () async {
      final op = first();
      await updates.stage(account, op);
      final reopened = PrivateItineraryReplaces(PrivateAccountStore(root));
      expect((await reopened.list(account)).single.toJson(), op.toJson());
      expect(await reopened.list(id(99)), isEmpty);
      expect(
        await PrivateItineraryCreateConfirmation(accounts)
            .find(account, op.draftId),
        isNull,
      );
    },
  );

  test('reintento y confirmación conservan ediciones posteriores', () async {
    final op = first();
    await updates.stage(account, op);
    await drafts.save(
      account,
      fixture.reference(name: 'Posterior').draft,
      create: false,
    );
    expect((await updates.stage(account, op)).toJson(), op.toJson());
    await updates.confirm(account, op, receipt(op));
    expect(await updates.list(account), isEmpty);
    expect((await updates.find(account, op.draftId))!.receipt.version, '6');
    expect((await drafts.list(account)).single.name, 'Posterior');
    expect((await recovery.find(account, op.draftId))!.version, '5');
  });

  test(
    'segunda actualización usa recibo real y no la versión inicial',
    () async {
      final op = first();
      await updates.stage(account, op);
      final confirmed = await updates.confirm(account, op, receipt(op));
      final changed = fixture.reference(name: 'Posterior').draft;
      await drafts.save(account, changed, create: false);
      final next = ItineraryReplaceOperation.afterReplacement(
        previous: confirmed.operation,
        receipt: confirmed.receipt,
        operationId: id(21),
        draft: changed,
      );
      await updates.stage(account, next);
      await updates.confirm(account, next, receipt(next));
      await expectLater(
        updates.confirm(account, op, receipt(op)),
        throwsStateError,
      );
      expect((await updates.find(account, op.draftId))!.receipt.version, '7');
    },
  );

  test('rechaza versión, estación y cuenta no vinculadas', () async {
    final op = first();
    final changed = fixture.reference(name: 'Editado').draft;
    for (final bad in [
      ItineraryReplaceOperation.restore(
        operationId: id(21),
        draft: changed,
        selections: op.stops,
        remoteId: op.remoteId,
        version: '4',
      ),
      ItineraryReplaceOperation.restore(
        operationId: id(22),
        draft: changed,
        selections: [
          ItineraryStopSelection(
            poiId: id(6),
            stationId: id(55),
            stopId: id(4),
          ),
        ],
        remoteId: op.remoteId,
        version: '5',
      ),
    ]) {
      await expectLater(updates.stage(account, bad), throwsStateError);
    }
    await drafts.save(id(99), changed, create: true);
    await expectLater(updates.stage(id(99), op), throwsStateError);
    expect(await updates.list(account), isEmpty);
  });

  test('recibo incorrecto no elimina pendiente recuperado', () async {
    final op = first();
    await updates.stage(account, op);
    await expectLater(
      updates.confirm(
        account,
        op,
        ItineraryReplaceReceipt(
          operationId: op.operationId,
          id: op.remoteId,
          version: '7',
          replayed: false,
        ),
      ),
      throwsFormatException,
    );
    expect((await updates.list(account)).single.toJson(), op.toJson());
  });

  test(
    'migración v9 a v10 conserva pendientes, recibos y recuperación',
    () async {
      final create = fixture.creation(7);
      await drafts.save(
        account,
        fixture.reference(local: 7).draft,
        create: true,
      );
      await PrivateItineraryCreateQueue(accounts).stage(account, create);
      final link = await PrivateItineraryCreateConfirmation(accounts).confirm(
        account,
        create,
        ItineraryCreateReceipt(
          operationId: create.operationId,
          id: id(8),
          version: '1',
          replayed: false,
        ),
      );
      final edited = fixture.reference(local: 7, name: 'Primera').draft;
      await drafts.save(account, edited, create: false);
      final op = ItineraryReplaceOperation.fromCreation(
        confirmed: link,
        operationId: id(30),
        draft: edited,
      );
      await updates.stage(account, op);
      final confirmed = await updates.confirm(account, op, receipt(op));
      final editedAgain = fixture.reference(local: 7, name: 'Segunda').draft;
      await drafts.save(account, editedAgain, create: false);
      final pending = ItineraryReplaceOperation.afterReplacement(
        previous: op,
        receipt: confirmed.receipt,
        operationId: id(31),
        draft: editedAgain,
      );
      await updates.stage(account, pending);
      final db = PrivateAccountDatabase(
        SqliteConnection.openFile(
          File.fromUri(root.uri.resolve('account-$account.sqlite')),
        ),
      );
      try {
        // Reconstruct the actual v9 foreign keys and constraints, not merely user_version.
        await db.transaction(() async {
          await db.customStatement(
            'ALTER TABLE pending_itinerary_replaces RENAME TO pending_fixture',
          );
          await db.customStatement(
            'ALTER TABLE confirmed_itinerary_replaces RENAME TO confirmed_fixture',
          );
          await db.customStatement(
            "CREATE TABLE pending_itinerary_replaces (operation_id TEXT NOT NULL PRIMARY KEY CHECK (length(operation_id) = 36), draft_id TEXT NOT NULL UNIQUE REFERENCES confirmed_itinerary_creates(draft_id) ON DELETE RESTRICT, payload TEXT NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 65536), CHECK (operation_id <> draft_id))",
          );
          await db.customStatement(
            "CREATE TABLE confirmed_itinerary_replaces (operation_id TEXT NOT NULL PRIMARY KEY CHECK (length(operation_id) = 36), draft_id TEXT NOT NULL UNIQUE REFERENCES confirmed_itinerary_creates(draft_id) ON DELETE RESTRICT, replayed INTEGER NOT NULL CHECK (replayed IN (0, 1)), version TEXT NOT NULL CHECK (length(version) BETWEEN 1 AND 19 AND version NOT GLOB '*[^0-9]*' AND substr(version, 1, 1) <> '0' AND version <> '1' AND (length(version) < 19 OR version <= '9223372036854775807')), payload TEXT NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 65536), CHECK (operation_id <> draft_id))",
          );
          await db.customStatement(
            'INSERT INTO pending_itinerary_replaces (operation_id, draft_id, payload) SELECT operation_id, draft_id, payload FROM pending_fixture',
          );
          await db.customStatement(
            'INSERT INTO confirmed_itinerary_replaces (operation_id, draft_id, replayed, version, payload) SELECT operation_id, draft_id, replayed, version, payload FROM confirmed_fixture',
          );
          await db.customStatement('DROP TABLE pending_fixture');
          await db.customStatement('DROP TABLE confirmed_fixture');
          await db.customStatement('PRAGMA user_version = 9');
        });
      } finally {
        await db.close();
      }
      expect((await updates.list(account)).single.toJson(), pending.toJson());
      expect(
        (await updates.find(account, id(7)))!.operation.toJson(),
        op.toJson(),
      );
      expect((await recovery.find(account, id(2)))!.version, '5');
      await updates.stage(account, first());
      expect(await updates.list(account), hasLength(2));
    },
  );
}
