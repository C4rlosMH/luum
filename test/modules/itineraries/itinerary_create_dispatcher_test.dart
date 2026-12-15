import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/private_json_api_client.dart';
import 'package:luum/modules/itineraries/application/itinerary_create_dispatcher.dart';
import 'package:luum/modules/itineraries/data/repositories/remote_itinerary_create_repository.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_create_queue.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

const opId = '00000000-0000-4000-8000-000000000011';
const draftId = '00000000-0000-4000-8000-000000000012';
const remoteId = '00000000-0000-4000-8000-000000000013';
const poiId = '00000000-0000-4000-8000-000000000014';
const stationId = '00000000-0000-4000-8000-000000000015';
const stopId = '00000000-0000-4000-8000-000000000016';

ItineraryCreateOperation operation() => ItineraryCreateOperation(
  operationId: opId,
  draft: ItineraryDraft(
    id: draftId,
    name: 'Viaje',
    stops: [DraftPlace(id: poiId, name: 'Lugar')],
  ),
  selections: [
    ItineraryStopSelection(poiId: poiId, stationId: stationId, stopId: stopId),
  ],
);

Map<String, Object?> receipt({
  String operationId = opId,
  String id = remoteId,
  Object version = '1',
  bool deleted = false,
  bool replayed = false,
}) => {
  'operationId': operationId,
  'replayed': replayed,
  'result': {'id': id, 'version': version, 'deleted': deleted},
};

final class _Api implements PrivateJsonApiClient {
  final requests = <String>[];
  Object? response = receipt();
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
    if (!entered.isCompleted) entered.complete();
    if (error != null) throw error!;
    if (hold != null) return hold!.future;
    return response;
  }
}

final class _Queue implements ItineraryCreateQueue {
  final rows = <ItineraryCreateOperation>[operation()];
  final accounts = <String>[];
  @override
  Future<List<ItineraryCreateOperation>> list(String accountId) async {
    accounts.add(accountId);
    return List.unmodifiable(rows);
  }

  @override
  Future<ItineraryCreateOperation> stage(
    String accountId,
    ItineraryCreateOperation operation,
  ) => throw StateError('El despachador no crea operaciones nuevas.');
}

Matcher failure(ApiFailureKind kind) =>
    isA<ApiFailure>().having((error) => error.kind, 'kind', kind);

void main() {
  late SessionService session;
  late _Api api;
  late _Queue queue;
  late ItineraryCreateDispatcher dispatcher;
  setUp(() async {
    session = SessionService(DemoAuthRepository());
    addTearDown(session.close);
    api = _Api();
    queue = _Queue();
    dispatcher = ItineraryCreateDispatcher(
      session,
      queue,
      RemoteItineraryCreateRepository(api),
    );
    await session.login('demo@example.test', 'LuumDemo2026!');
  });

  test('envía solo el contenido persistido y valida el recibo', () async {
    final result = await dispatcher.dispatch(opId);
    expect(result.id, remoteId);
    expect(result.version, '1');
    expect(result.replayed, isFalse);
    expect(queue.accounts.single, DemoAuthRepository.account.id);
    expect(jsonDecode(api.requests.single), operation().toJson());
    expect(queue.rows.single.draftId, draftId);
  });

  test(
    'reintento tras pérdida de respuesta conserva UUID y contenido',
    () async {
      api.error = const ApiFailure.timeout();
      await expectLater(
        dispatcher.dispatch(opId),
        throwsA(failure(ApiFailureKind.timeout)),
      );
      api.error = null;
      api.response = receipt(replayed: true);
      expect((await dispatcher.dispatch(opId)).replayed, isTrue);
      expect(api.requests.length, 2);
      expect(api.requests.first, api.requests.last);
      expect(queue.rows.length, 1);
    },
  );

  test(
    'rechaza recibo ajeno, borrado, versión o identidad incorrectos',
    () async {
      for (final value in [
        receipt(operationId: draftId),
        receipt(id: draftId),
        receipt(id: stopId),
        receipt(version: '2'),
        receipt(version: 1),
        receipt(deleted: true),
        {...receipt(), 'extra': true},
      ]) {
        api.response = value;
        await expectLater(
          dispatcher.dispatch(opId),
          throwsA(failure(ApiFailureKind.invalidResponse)),
        );
      }
      expect(queue.rows.length, 1);
    },
  );

  test('conflicto remoto no elimina ni sustituye la operación', () async {
    api.error = ApiFailure.fromHttpStatus(409);
    await expectLater(
      dispatcher.dispatch(opId),
      throwsA(failure(ApiFailureKind.conflict)),
    );
    expect(queue.rows.single.operationId, opId);
  });

  test('no envía operaciones que no estén en la cola', () async {
    await expectLater(dispatcher.dispatch(draftId), throwsStateError);
    expect(api.requests, isEmpty);
  });

  test('sin sesión no consulta cola ni API', () async {
    await session.logout();
    await expectLater(
      dispatcher.dispatch(opId),
      throwsA(failure(ApiFailureKind.unauthorized)),
    );
    expect(queue.accounts, isEmpty);
    expect(api.requests, isEmpty);
  });

  test(
    'impide envío concurrente y descarta respuesta después de logout',
    () async {
      api.hold = Completer<Object?>();
      final sending = dispatcher.dispatch(opId);
      final assertion = expectLater(
        sending,
        throwsA(failure(ApiFailureKind.cancelled)),
      );
      await api.entered.future;
      await expectLater(dispatcher.dispatch(opId), throwsStateError);
      await session.logout();
      api.hold!.complete(receipt());
      await assertion;
      expect(queue.rows.length, 1);
    },
  );
}
