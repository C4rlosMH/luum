import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_replace_dispatcher.dart';
import 'package:luum/modules/itineraries/application/itinerary_service.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_cache.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_recovery.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_replaces.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_detail.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_detail_repository.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_replace_repository.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_repository.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryDetail snapshot({
  int remote = 2,
  String version = '5',
  String? notes,
}) => ItineraryDetail(
  summary: ItinerarySummary(
    id: id(remote),
    name: 'Viaje',
    startDate: null,
    endDate: null,
    version: version,
  ),
  stops: [
    ItineraryStop(
      id: id(3),
      stationId: id(4),
      poiId: id(5),
      eventId: null,
      eventDateId: null,
      visitDate: null,
      notes: notes,
      version: '2',
    ),
  ],
);

final class _Remote
    implements
        ItineraryRepository,
        ItineraryDetailRepository,
        ItineraryReplaceRepository {
  ItineraryDetail response = snapshot();
  Completer<ItineraryDetail>? gate;
  final entered = Completer<void>();
  final reads = <String>[];
  final requests = <ItineraryReplaceOperation>[];
  ApiFailure? error;

  @override
  Future<List<ItinerarySummary>> list(String bearer) async => [];

  @override
  Future<ItineraryDetail> detail(String bearer, String remoteId) async {
    expect(bearer, List.filled(64, 'a').join());
    reads.add(remoteId);
    if (!entered.isCompleted) {
      entered.complete();
    }
    final waiting = gate;
    if (waiting != null) {
      return waiting.future;
    }
    return response;
  }

  @override
  Future<ItineraryReplaceReceipt> apply(
    String bearer,
    ItineraryReplaceOperation op,
  ) async {
    requests.add(op);
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return ItineraryReplaceReceipt(
      operationId: op.operationId,
      id: op.remoteId,
      version: op.nextVersion,
      replayed: requests.length > 1,
    );
  }
}

void main() {
  late Directory root;
  late SessionService session;
  late ItineraryService service;
  late PrivateItineraryDrafts drafts;
  late PrivateItineraryRecovery recovery;
  late PrivateItineraryCreateConfirmation creations;
  late PrivateItineraryCreateQueue queue;
  late _Remote remote;
  late List<String> queried;
  final account = DemoAuthRepository.account.id;
  final names = {id(5): 'Lugar'};

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-recovery-service-');
    session = SessionService(DemoAuthRepository());
    await session.login('demo@example.test', 'LuumDemo2026!');
    final accounts = PrivateAccountStore(root);
    drafts = PrivateItineraryDrafts(accounts);
    recovery = PrivateItineraryRecovery(accounts);
    creations = PrivateItineraryCreateConfirmation(accounts);
    queue = PrivateItineraryCreateQueue(accounts);
    final replacements = PrivateItineraryReplaces(accounts);
    remote = _Remote();
    queried = [];
    service = ItineraryService(
      session,
      remote,
      PrivateItineraryCache(accounts),
      details: remote,
      drafts: drafts,
      createQueue: queue,
      createConfirmation: creations,
      recoveryStore: recovery,
      replaceStore: replacements,
      replaceDispatcher: ItineraryReplaceDispatcher(
        session,
        replacements,
        remote,
      ),
      stationOptions: (poi) async {
        queried.add(poi);
        return [(id: id(8), name: 'Estación nueva')];
      },
    );
  });
  tearDown(() async {
    session.close();
    await service.drained;
    await root.delete(recursive: true);
  });

  test(
    'recuperación explícita y repetida conserva el borrador y no crea recibos',
    () async {
      final result = await service.recoverItinerary(id(2), names);
      expect(result.imported, isTrue);
      expect(result.draftId, isNot(id(2)));
      final initial = (await service.listDrafts()).single;
      expect(initial.id, result.draftId);
      expect((await service.recoveryReference(initial.id))!.version, '5');
      await service.saveDraft(
        initial.id,
        name: 'Edición',
        stops: initial.stops,
      );
      remote.response = snapshot(version: '6');
      final repeated = await service.recoverItinerary(id(2), names);
      expect(repeated, (draftId: initial.id, imported: false));
      expect((await service.listDrafts()).single.name, 'Edición');
      expect((await service.recoveryReference(initial.id))!.version, '5');
      expect(await creations.find(account, initial.id), isNull);
      expect(await queue.list(account), isEmpty);
      expect(remote.reads, [id(2), id(2)]);
      expect(remote.requests, isEmpty);
    },
  );

  test('rechaza respuesta con otra identidad antes de escribir', () async {
    remote.response = snapshot(remote: 9);
    await expectLater(
      service.recoverItinerary(id(2), names),
      throwsA(isA<ApiFailure>()),
    );
    expect(await drafts.list(account), isEmpty);
  });

  test('detalle no representable o catálogo incompleto no importa', () async {
    remote.response = snapshot(notes: 'Conservar nota');
    await expectLater(
      service.recoverItinerary(id(2), names),
      throwsFormatException,
    );
    remote.response = snapshot();
    await expectLater(
      service.recoverItinerary(id(2), {}),
      throwsFormatException,
    );
    expect(await drafts.list(account), isEmpty);
    expect(remote.requests, isEmpty);
  });

  test('sin sesión no consulta ni escribe', () async {
    await session.logout();
    await expectLater(
      service.recoverItinerary(id(2), names),
      throwsA(isA<ApiFailure>()),
    );
    expect(remote.reads, isEmpty);
    expect(await drafts.list(account), isEmpty);
  });

  test('logout durante lectura remota impide persistir la respuesta', () async {
    remote.gate = Completer<ItineraryDetail>();
    final pending = service.recoverItinerary(id(2), names);
    final rejected = expectLater(pending, throwsA(isA<ApiFailure>()));
    await remote.entered.future;
    await session.logout();
    remote.gate!.complete(snapshot());
    await rejected;
    expect(await drafts.list(account), isEmpty);
  });

  test(
    'recuperado se actualiza sin creación, conserva pendiente y avanza versión',
    () async {
      final result = await service.recoverItinerary(id(2), names);
      final original = (await service.listDrafts()).single;
      final edited = (await service.saveDraft(
        result.draftId,
        name: 'Edición',
        stops: [
          ...original.stops,
          DraftPlace(id: id(7), name: 'Nueva'),
        ],
      )).single;
      await expectLater(service.prepareCreation(edited, {}), throwsStateError);
      await expectLater(
        service.prepareReplacement(edited, {id(7): id(9)}),
        throwsFormatException,
      );
      queried.clear();
      final op = await service.prepareReplacement(edited, {id(7): id(8)});
      expect(queried, [id(7)]);
      expect(op.remoteId, id(2));
      expect(op.version, '5');
      expect(op.stops.first.stopId, id(3));
      expect(op.stops.first.stationId, id(4));
      expect(remote.requests, isEmpty);
      remote.error = ApiFailure.fromHttpStatus(409);
      await expectLater(
        service.sendReplacement(op.operationId),
        throwsA(isA<ApiFailure>()),
      );
      expect(
        (await service.replacementStatus(edited.id)).pending!.toJson(),
        op.toJson(),
      );
      final later = (await service.saveDraft(
        edited.id,
        name: 'Posterior',
        stops: edited.stops,
      )).single;
      remote.error = null;
      await service.sendReplacement(op.operationId);
      expect(remote.requests.first.toJson(), remote.requests.last.toJson());
      expect(
        (await service.replacementStatus(edited.id)).confirmed!.receipt.version,
        '6',
      );
      expect((await service.listDrafts()).single.name, 'Posterior');
      final next = await service.prepareReplacement(later, {});
      expect(next.version, '6');
      expect(next.remoteId, id(2));
      expect((await service.recoveryReference(edited.id))!.version, '5');
      expect(await creations.find(account, edited.id), isNull);
      expect(await queue.list(account), isEmpty);
      expect(remote.reads, [id(2)]);
    },
  );
}
