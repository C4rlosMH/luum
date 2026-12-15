import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_create_dispatcher.dart';
import 'package:luum/modules/itineraries/application/itinerary_service.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_cache.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_status.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_create_repository.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_repository.dart';
import 'package:luum/modules/itineraries/presentation/controllers/itinerary_creation_controller.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

const poi = '00000000-0000-4000-8000-000000000041';
const station = '00000000-0000-4000-8000-000000000042';
const remoteId = '00000000-0000-4000-8000-000000000043';
const other = '00000000-0000-4000-8000-000000000044';

final class _Remote implements ItineraryRepository, ItineraryCreateRepository {
  final requests = <ItineraryCreateOperation>[];
  bool fail = false;

  @override
  Future<List<ItinerarySummary>> list(String bearer) async => [];

  @override
  Future<ItineraryCreateReceipt> apply(
    String bearer,
    ItineraryCreateOperation operation,
  ) async {
    requests.add(operation);
    if (fail) throw const ApiFailure.timeout();
    return ItineraryCreateReceipt(
      operationId: operation.operationId,
      id: remoteId,
      version: '1',
      replayed: requests.length > 1,
    );
  }
}

void main() {
  late Directory root;
  late SessionService session;
  late ItineraryService service;
  late ItineraryDraft draft;
  late _Remote remote;
  late List<ItineraryStationChoice> options;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-creation-flow-');
    session = SessionService(DemoAuthRepository());
    await session.login('demo@example.test', 'LuumDemo2026!');
    final accounts = PrivateAccountStore(root);
    final queue = PrivateItineraryCreateQueue(accounts);
    final confirmation = PrivateItineraryCreateConfirmation(accounts);
    remote = _Remote();
    options = [(id: station, name: 'Estación publicada')];
    service = ItineraryService(
      session,
      remote,
      PrivateItineraryCache(accounts),
      drafts: PrivateItineraryDrafts(accounts),
      createQueue: queue,
      createConfirmation: confirmation,
      createDispatcher: ItineraryCreateDispatcher(
        session,
        queue,
        remote,
        confirmation: confirmation,
      ),
      stationOptions: (_) async => options,
    );
    draft = (await service.saveDraft(
      null,
      name: 'Viaje',
      stops: [DraftPlace(id: poi, name: 'Lugar')],
    )).single;
  });

  tearDown(() async {
    session.close();
    await service.drained;
    await root.delete(recursive: true);
  });

  test('prepara sin red y confirma solo tras envío explícito', () async {
    expect((await service.creationStatus(draft.id)).pending, isNull);
    final prepared = await service.prepareCreation(draft, {poi: station});
    expect(remote.requests, isEmpty);
    expect(
      (await service.creationStatus(draft.id)).pending!.operationId,
      prepared.operationId,
    );
    await service.sendCreation(prepared.operationId);
    final status = await service.creationStatus(draft.id);
    expect(status.pending, isNull);
    expect(status.confirmed!.remoteId, remoteId);
    expect((await service.listDrafts()).single.id, draft.id);
    await expectLater(
      service.prepareCreation(draft, {poi: station}),
      throwsStateError,
    );
    expect(remote.requests, hasLength(1));
  });

  test(
    'rechaza estación ajena, selección incompleta y asociación retirada',
    () async {
      await expectLater(
        service.prepareCreation(draft, {poi: other}),
        throwsFormatException,
      );
      await expectLater(
        service.prepareCreation(draft, {}),
        throwsFormatException,
      );
      options = [];
      await expectLater(
        service.prepareCreation(draft, {poi: station}),
        throwsFormatException,
      );
      expect((await service.creationStatus(draft.id)).pending, isNull);
      expect(remote.requests, isEmpty);
    },
  );

  test(
    'reintento usa exactamente el contenido preparado aunque cambie borrador',
    () async {
      final prepared = await service.prepareCreation(draft, {poi: station});
      remote.fail = true;
      await expectLater(
        service.sendCreation(prepared.operationId),
        throwsA(isA<ApiFailure>()),
      );
      await service.saveDraft(
        draft.id,
        name: 'Edición local',
        stops: draft.stops,
      );
      final pending = (await service.creationStatus(draft.id)).pending!;
      remote.fail = false;
      await service.sendCreation(pending.operationId);
      expect(remote.requests.first.toJson(), remote.requests.last.toJson());
      expect((await service.listDrafts()).single.name, 'Edición local');
    },
  );

  test('no prepara una copia obsoleta del borrador', () async {
    await service.saveDraft(
      draft.id,
      name: 'Edición local',
      stops: draft.stops,
    );
    await expectLater(
      service.prepareCreation(draft, {poi: station}),
      throwsStateError,
    );
    expect((await service.creationStatus(draft.id)).pending, isNull);
  });

  test('controlador requiere selección y no envía al preparar', () async {
    final controller = ItineraryCreationController(
      draft,
      service.creationStatus,
      (_) async => options,
      service.prepareCreation,
      service.sendCreation,
    );
    addTearDown(controller.dispose);
    await controller.load();
    expect(controller.canPrepare, isFalse);
    controller.select(poi, other);
    expect(controller.canPrepare, isFalse);
    controller.select(poi, station);
    expect(controller.canPrepare, isTrue);
    await controller.prepare();
    expect(controller.status!.pending, isNotNull);
    expect(remote.requests, isEmpty);
    await controller.send();
    expect(controller.status!.confirmed!.remoteId, remoteId);
    expect(controller.canPrepare, isFalse);
  });

  test(
    'reabre operación pendiente sin depender del catálogo y permite reintento',
    () async {
      final prepared = await service.prepareCreation(draft, {poi: station});
      final controller = ItineraryCreationController(
        draft,
        service.creationStatus,
        (_) async => throw StateError('Catálogo ausente'),
        service.prepareCreation,
        service.sendCreation,
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.status!.pending!.operationId, prepared.operationId);
      remote.fail = true;
      await controller.send();
      expect(controller.status, isNull);
      await controller.load();
      expect(controller.status!.pending!.operationId, prepared.operationId);
      remote.fail = false;
      await controller.send();
      expect(controller.status!.confirmed!.remoteId, remoteId);
    },
  );
}
