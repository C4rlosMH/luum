import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/private_json_api_client.dart';
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_replace_dispatcher.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_replaces.dart';
import 'package:luum/modules/itineraries/data/repositories/remote_itinerary_replace_repository.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryDraft draft(String name) => ItineraryDraft(
  id: id(2),
  name: name,
  stops: [DraftPlace(id: id(3), name: 'Lugar')],
);

Map<String, Object?> acknowledgement({
  String? operationId,
  String? remoteId,
  Object version = '2',
  bool deleted = false,
  bool replayed = false,
}) => {
  'operationId': operationId ?? id(8),
  'replayed': replayed,
  'result': {'id': remoteId ?? id(7), 'version': version, 'deleted': deleted},
};

final class _Api implements PrivateJsonApiClient {
  final requests = <String>[];
  Object? response = acknowledgement();
  ApiFailure? error;
  Completer<Object?>? hold;
  final entered = Completer<void>();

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
    expect(bearer, List.filled(64, 'a').join());
    requests.add(jsonEncode(body));
    if (!entered.isCompleted) {
      entered.complete();
    }
    if (error != null) {
      throw error!;
    }
    if (hold != null) {
      return hold!.future;
    }
    return response;
  }
}

Matcher failure(ApiFailureKind kind) =>
    isA<ApiFailure>().having((error) => error.kind, 'kind', kind);

void main() {
  late Directory root;
  late PrivateAccountStore accounts;
  late PrivateItineraryDrafts drafts;
  late PrivateItineraryCreateConfirmation creations;
  late PrivateItineraryReplaces updates;
  late SessionService session;
  late ItineraryReplaceOperation operation;
  late _Api api;
  late ItineraryReplaceDispatcher dispatcher;
  final account = DemoAuthRepository.account.id;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-replace-dispatch-');
    addTearDown(() async {
      await root.delete(recursive: true);
    });
    accounts = PrivateAccountStore(root);
    drafts = PrivateItineraryDrafts(accounts);
    creations = PrivateItineraryCreateConfirmation(accounts);
    updates = PrivateItineraryReplaces(accounts);
    final original = draft('Original');
    await drafts.save(account, original, create: true);
    final create = ItineraryCreateOperation(
      operationId: id(4),
      draft: original,
      selections: [
        ItineraryStopSelection(poiId: id(3), stationId: id(5), stopId: id(6)),
      ],
    );
    await PrivateItineraryCreateQueue(accounts).stage(account, create);
    final link = await creations.confirm(
      account,
      create,
      ItineraryCreateReceipt(
        operationId: id(4),
        id: id(7),
        version: '1',
        replayed: false,
      ),
    );
    final changed = draft('Editado');
    await drafts.save(account, changed, create: false);
    operation = ItineraryReplaceOperation.fromCreation(
      confirmed: link,
      operationId: id(8),
      draft: changed,
    );
    await updates.stage(account, operation);
    session = SessionService(DemoAuthRepository());
    addTearDown(session.close);
    await session.login('demo@example.test', 'LuumDemo2026!');
    api = _Api();
    dispatcher = ItineraryReplaceDispatcher(
      session,
      updates,
      RemoteItineraryReplaceRepository(api),
    );
  });

  test('envía el payload persistido y confirma antes de retornar', () async {
    final receipt = await dispatcher.dispatch(operation.operationId);
    expect(receipt.version, '2');
    expect(jsonDecode(api.requests.single), operation.toJson());
    final reopened = PrivateItineraryReplaces(PrivateAccountStore(root));
    expect(await reopened.list(account), isEmpty);
    final confirmed = (await reopened.find(account, operation.draftId))!;
    expect(confirmed.receipt.version, '2');
    expect(confirmed.operation.toJson(), operation.toJson());
    expect((await creations.find(account, operation.draftId))!.version, '1');
  });

  test('timeout y replay reenvían exactamente la misma operación', () async {
    api.error = const ApiFailure.timeout();
    await expectLater(
      dispatcher.dispatch(id(8)),
      throwsA(failure(ApiFailureKind.timeout)),
    );
    expect((await updates.list(account)).single.toJson(), operation.toJson());
    expect(await updates.find(account, id(2)), isNull);
    api.error = null;
    api.response = acknowledgement(replayed: true);
    expect((await dispatcher.dispatch(id(8))).replayed, isTrue);
    expect(api.requests, hasLength(2));
    expect(api.requests.first, api.requests.last);
    expect(await updates.list(account), isEmpty);
  });

  test('409 y fallos de conexión conservan cola y borrador', () async {
    for (final error in [
      ApiFailure.fromHttpStatus(409),
      const ApiFailure.connection(),
    ]) {
      api.error = error;
      await expectLater(
        dispatcher.dispatch(id(8)),
        throwsA(failure(error.kind)),
      );
      expect((await updates.list(account)).single.toJson(), operation.toJson());
      expect(await updates.find(account, id(2)), isNull);
      expect((await drafts.list(account)).single.name, 'Editado');
    }
  });

  test('rechaza recibos contradictorios y estructuras no canónicas', () async {
    for (final response in [
      acknowledgement(operationId: id(99)),
      acknowledgement(remoteId: id(99)),
      acknowledgement(version: '1'),
      acknowledgement(version: '3'),
      acknowledgement(version: 2),
      acknowledgement(deleted: true),
      {...acknowledgement(), 'extra': true},
      {...acknowledgement(), 'replayed': 'true'},
      null,
    ]) {
      api.response = response;
      await expectLater(
        dispatcher.dispatch(id(8)),
        throwsA(failure(ApiFailureKind.invalidResponse)),
      );
      expect((await updates.list(account)).single.toJson(), operation.toJson());
      expect(await updates.find(account, id(2)), isNull);
    }
  });

  test('no envía identidades ausentes o inválidas', () async {
    await expectLater(dispatcher.dispatch(id(99)), throwsStateError);
    await expectLater(dispatcher.dispatch('invalid'), throwsArgumentError);
    expect(api.requests, isEmpty);
  });

  test('logout previo y 401 conservan pendiente sin confirmar', () async {
    api.error = ApiFailure.fromHttpStatus(401);
    await expectLater(
      dispatcher.dispatch(id(8)),
      throwsA(failure(ApiFailureKind.unauthorized)),
    );
    expect(session.profile, isNull);
    await expectLater(
      dispatcher.dispatch(id(8)),
      throwsA(failure(ApiFailureKind.unauthorized)),
    );
    expect(api.requests, hasLength(1));
    expect(await updates.list(account), hasLength(1));
    expect(await updates.find(account, id(2)), isNull);
  });

  test('impide doble envío y no confirma respuesta tras logout', () async {
    api.hold = Completer<Object?>();
    final sending = dispatcher.dispatch(id(8));
    final assertion = expectLater(
      sending,
      throwsA(failure(ApiFailureKind.cancelled)),
    );
    await api.entered.future;
    await expectLater(dispatcher.dispatch(id(8)), throwsStateError);
    await session.logout();
    api.hold!.complete(acknowledgement());
    await assertion;
    expect(api.requests, hasLength(1));
    expect(await updates.list(account), hasLength(1));
    expect(await updates.find(account, id(2)), isNull);
  });

  test('conserva la edición realizada durante el envío', () async {
    api.hold = Completer<Object?>();
    final sending = dispatcher.dispatch(id(8));
    await api.entered.future;
    await drafts.save(account, draft('Posterior'), create: false);
    api.hold!.complete(acknowledgement());
    await sending;
    final confirmed = (await updates.find(account, id(2)))!;
    final current = (await drafts.list(account)).single;
    expect(current.name, 'Posterior');
    expect(confirmed.operation.name, 'Editado');
    expect(confirmed.operation.matchesDraft(current), isFalse);
    expect(await updates.list(account), isEmpty);
  });

  test('segunda actualización usa v2 y confirma v3', () async {
    final first = await dispatcher.dispatch(id(8));
    final changed = draft('Tercera');
    await drafts.save(account, changed, create: false);
    final next = ItineraryReplaceOperation.afterReplacement(
      previous: operation,
      receipt: first,
      operationId: id(9),
      draft: changed,
    );
    await updates.stage(account, next);
    api.response = acknowledgement(operationId: id(9), version: '3');
    expect((await dispatcher.dispatch(id(9))).version, '3');
    expect(jsonDecode(api.requests.last), next.toJson());
    expect((await updates.find(account, id(2)))!.receipt.version, '3');
    expect(await updates.list(account), isEmpty);
  });
}
