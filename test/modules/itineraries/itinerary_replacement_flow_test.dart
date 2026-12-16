import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_replace_dispatcher.dart';
import 'package:luum/modules/itineraries/application/itinerary_service.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_cache.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_create_queue.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_replaces.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_link.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_replace_repository.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_repository.dart';
import 'package:luum/modules/itineraries/presentation/controllers/itinerary_creation_controller.dart';
import 'package:luum/modules/itineraries/presentation/itinerary_account_preview.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
ItineraryDraft draft(String name, {bool extra = false}) => ItineraryDraft(
  id: id(1),
  name: name,
  stops: [
    DraftPlace(id: id(2), name: 'Anterior'),
    if (extra) DraftPlace(id: id(3), name: 'Nueva'),
  ],
);
ItineraryCreateOperation original() => ItineraryCreateOperation(
  operationId: id(4),
  draft: draft('Original'),
  selections: [
    ItineraryStopSelection(poiId: id(2), stationId: id(5), stopId: id(6)),
  ],
);
ItineraryCreateLink creation() => ItineraryCreateLink(
  draftId: id(1),
  operationId: id(4),
  remoteId: id(7),
  version: '1',
  submitted: original(),
);
ItineraryReplaceReceipt receipt(ItineraryReplaceOperation op) =>
    ItineraryReplaceReceipt(
      operationId: op.operationId,
      id: op.remoteId,
      version: op.nextVersion,
      replayed: false,
    );

final class _Remote implements ItineraryRepository, ItineraryReplaceRepository {
  final requests = <ItineraryReplaceOperation>[];
  ApiFailure? error;
  @override
  Future<List<ItinerarySummary>> list(String bearer) async => [];
  @override
  Future<ItineraryReplaceReceipt> apply(
    String bearer,
    ItineraryReplaceOperation operation,
  ) async {
    requests.add(operation);
    if (error != null) {
      throw error!;
    }
    return receipt(operation);
  }
}

void main() {
  group('actualizaciones desde el servicio', () {
    late Directory root;
    late SessionService session;
    late ItineraryService service;
    late PrivateItineraryDrafts drafts;
    late _Remote remote;
    late List<String> queried;
    final account = DemoAuthRepository.account.id;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('luum-replace-flow-');
      session = SessionService(DemoAuthRepository());
      await session.login('demo@example.test', 'LuumDemo2026!');
      final accounts = PrivateAccountStore(root);
      drafts = PrivateItineraryDrafts(accounts);
      final queue = PrivateItineraryCreateQueue(accounts);
      final confirmations = PrivateItineraryCreateConfirmation(accounts);
      final replacements = PrivateItineraryReplaces(accounts);
      remote = _Remote();
      queried = [];
      await drafts.save(account, draft('Original'), create: true);
      await queue.stage(account, original());
      await confirmations.confirm(
        account,
        original(),
        ItineraryCreateReceipt(
          operationId: id(4),
          id: id(7),
          version: '1',
          replayed: false,
        ),
      );
      service = ItineraryService(
        session,
        remote,
        PrivateItineraryCache(accounts),
        drafts: drafts,
        createQueue: queue,
        createConfirmation: confirmations,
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
    test('solo valida estaciones de altas y prepara sin HTTP', () async {
      final edited = draft('Editado', extra: true);
      await drafts.save(account, edited, create: false);
      final op = await service.prepareReplacement(edited, {id(3): id(8)});
      expect(queried, [id(3)]);
      expect(op.stops.first.stopId, id(6));
      expect(op.stops.first.stationId, id(5));
      expect(remote.requests, isEmpty);
      expect(
        (await service.replacementStatus(edited.id)).pending!.toJson(),
        op.toJson(),
      );
    });
    test('rechaza estación ajena o selección de parada conservada', () async {
      final edited = draft('Editado', extra: true);
      await drafts.save(account, edited, create: false);
      await expectLater(
        service.prepareReplacement(edited, {id(3): id(99)}),
        throwsFormatException,
      );
      await expectLater(
        service.prepareReplacement(edited, {id(2): id(8), id(3): id(8)}),
        throwsFormatException,
      );
      expect((await service.replacementStatus(edited.id)).pending, isNull);
      expect(remote.requests, isEmpty);
    });
    test(
      'conflicto conserva pendiente y reintento confirma referencia sucesiva',
      () async {
        final edited = draft('Editado');
        await drafts.save(account, edited, create: false);
        final op = await service.prepareReplacement(edited, {});
        remote.error = ApiFailure.fromHttpStatus(409);
        await expectLater(
          service.sendReplacement(op.operationId),
          throwsA(isA<ApiFailure>()),
        );
        expect(
          (await service.replacementStatus(edited.id)).pending!.toJson(),
          op.toJson(),
        );
        remote.error = null;
        await service.sendReplacement(op.operationId);
        expect(remote.requests.first.toJson(), remote.requests.last.toJson());
        final latest = (await service.replacementStatus(edited.id)).confirmed!;
        expect(latest.receipt.version, '2');
        final third = draft('Tercera');
        await drafts.save(account, third, create: false);
        expect((await service.prepareReplacement(third, {})).version, '2');
        expect(queried, isEmpty);
      },
    );
  });

  test(
    'controlador usa referencia posterior y no requiere estaciones conservadas',
    () async {
      final previous = ItineraryReplaceOperation.fromCreation(
        confirmed: creation(),
        operationId: id(10),
        draft: draft('Segunda'),
      );
      final controller = ItineraryCreationController(
        draft('Tercera'),
        (_) async => (pending: null, confirmed: creation()),
        (_) async => throw StateError('No hay altas'),
        (_, _) async => throw StateError('No debe crear'),
        (_) async => throw StateError('No debe crear'),
        replacement: (
          load: (_) async => (
            pending: null,
            confirmed: (operation: previous, receipt: receipt(previous)),
          ),
          prepare: (value, stations) async {
            expect(stations, isEmpty);
            return ItineraryReplaceOperation.afterReplacement(
              previous: previous,
              receipt: receipt(previous),
              operationId: id(11),
              draft: value,
            );
          },
          send: (_) async => throw StateError('No enviar al preparar'),
        ),
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.confirmedVersion, '2');
      expect(controller.canPrepare, isTrue);
      await controller.prepare();
      expect(controller.replacementStatus!.pending!.version, '2');
      expect(controller.canPrepare, isFalse);
    },
  );

  test(
    'controlador reabre pendiente sin catálogo y conserva edición posterior',
    () async {
      final pending = ItineraryReplaceOperation.fromCreation(
        confirmed: creation(),
        operationId: id(10),
        draft: draft('Segunda'),
      );
      final controller = ItineraryCreationController(
        draft('Tercera'),
        (_) async => (pending: null, confirmed: creation()),
        (_) async => throw StateError('No hay altas'),
        (_, _) async => throw StateError('No debe crear'),
        (_) async => throw StateError('No debe crear'),
        replacement: (
          load: (_) async => (pending: pending, confirmed: null),
          prepare: (_, _) async => throw StateError('No debe preparar'),
          send: (operationId) async {
            expect(operationId, pending.operationId);
            return receipt(pending);
          },
        ),
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.hasLocalChanges, isTrue);
      expect(controller.canPrepare, isFalse);
      await controller.sendReplacement();
      expect(controller.confirmedVersion, '2');
      expect(controller.hasLocalChanges, isTrue);
      expect(controller.canPrepare, isTrue);
    },
  );

  testWidgets('interfaz prepara y envía actualización de forma explícita', (
    tester,
  ) async {
    final edited = draft('Editado', extra: true);
    var prepares = 0;
    var sends = 0;
    ItineraryReplaceOperation? prepared;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xffffffff),
        builder: (context, _) => LuumTheme(
          palette: LuumPalette.light,
          child: SingleChildScrollView(
            child: ItineraryAccountPreview(
              loader: ({required bool refresh}) async => [],
              draftLoader: () async => [edited],
              draftSaver: (
                id, {
                required name,
                startDate,
                endDate,
                required stops,
              }) async => [edited],
              loadCreationStatus: (_) async =>
                  (pending: null, confirmed: creation()),
              stationOptions: (poi) async {
                expect(poi, id(3));
                return [(id: id(8), name: 'Estación nueva')];
              },
              prepareCreation: (_, _) async =>
                  throw StateError('No debe crear'),
              sendCreation: (_) async => throw StateError('No debe crear'),
              replacement: (
                load: (_) async => (pending: null, confirmed: null),
                prepare: (value, stations) async {
                  prepares++;
                  expect(stations, {id(3): id(8)});
                  final op = ItineraryReplaceOperation.fromCreation(
                    confirmed: creation(),
                    operationId: id(10),
                    draft: value,
                    additions: [
                      ItineraryStopSelection(
                        poiId: id(3),
                        stationId: id(8),
                        stopId: id(9),
                      ),
                    ],
                  );
                  prepared = op;
                  return op;
                },
                send: (operationId) async {
                  sends++;
                  expect(operationId, prepared!.operationId);
                  return receipt(prepared!);
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Estado y sincronización');
    expect(prepares, 0);
    expect(sends, 0);
    expect(find.text('Enviar actualización guardada'), findsNothing);
    await tap('Elegir: Estación nueva');
    await tap('Preparar actualización');
    expect(prepares, 1);
    expect(sends, 0);
    await tap('Enviar actualización guardada');
    expect(sends, 1);
    expect(find.text('Última versión confirmada: 2'), findsOneWidget);
    expect(find.text('Enviar actualización guardada'), findsNothing);
    expect(find.text('Preparar actualización'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
