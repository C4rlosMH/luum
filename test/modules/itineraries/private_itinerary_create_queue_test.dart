import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
ItineraryDraft draft({String name = 'Viaje'}) => ItineraryDraft(
  id: id(3),
  name: name,
  stops: [DraftPlace(id: id(4), name: 'Lugar')],
);
ItineraryCreateOperation operation({int op = 7, String name = 'Viaje'}) =>
    ItineraryCreateOperation(
      operationId: id(op),
      draft: draft(name: name),
      selections: [
        ItineraryStopSelection(poiId: id(4), stationId: id(5), stopId: id(6)),
      ],
    );

void main() {
  late Directory root;
  late PrivateAccountStore accounts;
  late PrivateItineraryDrafts drafts;
  late PrivateItineraryCreateQueue queue;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-itinerary-outbox-');
    accounts = PrivateAccountStore(root);
    drafts = PrivateItineraryDrafts(accounts);
    queue = PrivateItineraryCreateQueue(accounts);
    await drafts.save(id(1), draft(), create: true);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('persistencia exacta al reabrir y aislamiento por cuenta', () async {
    final op = operation();
    await queue.stage(id(1), op);
    final reopened = PrivateItineraryCreateQueue(PrivateAccountStore(root));
    final result = (await reopened.list(id(1))).single;
    expect(result.draftId, op.draftId);
    expect(result.toJson(), op.toJson());
    expect(await reopened.list(id(2)), isEmpty);
  });
  test(
    'repeticiÃ³n exacta no duplica y otra identidad no sobrescribe',
    () async {
      final op = operation();
      await queue.stage(id(1), op);
      await queue.stage(id(1), operation());
      await expectLater(queue.stage(id(1), operation(op: 8)), throwsStateError);
      expect((await queue.list(id(1))).single.toJson(), op.toJson());
    },
  );
  test('rechaza borrador ausente o modificado antes de preparar', () async {
    await expectLater(queue.stage(id(2), operation()), throwsStateError);
    await drafts.save(id(1), draft(name: 'Modificado'), create: false);
    await expectLater(queue.stage(id(1), operation()), throwsStateError);
    expect(await queue.list(id(1)), isEmpty);
  });
  test(
    'ediciÃ³n posterior conserva instantÃ¡nea y permite reintento idÃ©ntico',
    () async {
      final op = operation();
      await queue.stage(id(1), op);
      await drafts.save(id(1), draft(name: 'Nuevo'), create: false);
      await queue.stage(id(1), op);
      await expectLater(
        queue.stage(id(1), operation(name: 'Nuevo')),
        throwsStateError,
      );
      expect((await queue.list(id(1))).single.name, 'Viaje');
      expect((await drafts.list(id(1))).single.name, 'Nuevo');
    },
  );
  test('migraciÃ³n v5 a v6 preserva borrador y paradas', () async {
    final db = PrivateAccountDatabase(
      SqliteConnection.openFile(
        File.fromUri(root.uri.resolve('account-${id(1)}.sqlite')),
      ),
    );
    try {
      await db.customStatement('DROP TABLE recovered_itinerary_references');
      await db.customStatement('DROP TABLE confirmed_itinerary_replaces');
      await db.customStatement('DROP TABLE pending_itinerary_replaces');
      await db.customStatement('DROP TABLE confirmed_itinerary_creates');
      await db.customStatement('DROP TABLE pending_itinerary_creates');
      await db.customStatement('PRAGMA user_version = 5');
    } finally {
      await db.close();
    }
    expect(await queue.list(id(1)), isEmpty);
    expect((await drafts.list(id(1))).single.stops.single.id, id(4));
    await queue.stage(id(1), operation());
    expect(await queue.list(id(1)), hasLength(1));
  });
  test('rechaza payload alterado al leer, sin descartar el borrador', () async {
    await queue.stage(id(1), operation());
    await accounts.use(id(1), (db) async {
      await db.customStatement(
        "UPDATE pending_itinerary_creates SET payload = '{}' ",
      );
    });
    await expectLater(queue.list(id(1)), throwsFormatException);
    expect((await drafts.list(id(1))).single.name, 'Viaje');
  });
}
