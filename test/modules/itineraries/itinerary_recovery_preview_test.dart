import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_detail.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_recovery_reference.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/presentation/controllers/itinerary_creation_controller.dart';
import 'package:luum/modules/itineraries/presentation/itinerary_account_preview.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryDetail detail() => ItineraryDetail(
  summary: ItinerarySummary(
    id: id(7),
    name: 'Viaje',
    startDate: null,
    endDate: null,
    version: '5',
  ),
  stops: [
    ItineraryStop(
      id: id(6),
      stationId: id(5),
      poiId: id(2),
      eventId: null,
      eventDateId: null,
      visitDate: null,
      notes: null,
      version: '2',
    ),
  ],
);
ItineraryRecoveryReference reference({int local = 1}) =>
    ItineraryRecoveryReference.fromDetail(
      detail: detail(),
      draftId: id(local),
      placeNames: {id(2): 'Anterior'},
    );
ItineraryDraft edited(String name, {bool extra = false}) => ItineraryDraft(
  id: id(1),
  name: name,
  stops: [
    DraftPlace(id: id(2), name: 'Anterior'),
    if (extra) DraftPlace(id: id(3), name: 'Nueva'),
  ],
);
ItineraryReplaceReceipt receipt(ItineraryReplaceOperation operation) =>
    ItineraryReplaceReceipt(
      operationId: operation.operationId,
      id: operation.remoteId,
      version: operation.nextVersion,
      replayed: false,
    );

void main() {
  test(
    'referencia recuperada sin cambios no prepara creación ni actualización',
    () async {
      final origin = reference();
      final controller = ItineraryCreationController(
        origin.draft,
        (_) async => (pending: null, confirmed: null),
        (_) async => throw StateError('No necesita catálogo'),
        (_, _) async => throw StateError('No crear'),
        (_) async => throw StateError('No crear'),
        loadRecovery: (_) async => origin,
        replacement: (
          load: (_) async => (pending: null, confirmed: null),
          prepare: (_, _) async => throw StateError('No preparar'),
          send: (_) async => throw StateError('No enviar'),
        ),
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.status!.confirmed, isNull);
      expect(controller.recovered, same(origin));
      expect(controller.confirmedVersion, '5');
      expect(controller.hasLocalChanges, isFalse);
      expect(controller.canPrepare, isFalse);
      expect(controller.selectionPlaces, isEmpty);
    },
  );

  test(
    'recuperado prepara únicamente altas y mantiene identidad remota',
    () async {
      final origin = reference();
      final queried = <String>[];
      var prepares = 0;
      final controller = ItineraryCreationController(
        edited('Editado', extra: true),
        (_) async => (pending: null, confirmed: null),
        (poi) async {
          queried.add(poi);
          return [(id: id(8), name: 'Estación nueva')];
        },
        (_, _) async => throw StateError('No crear'),
        (_) async => throw StateError('No crear'),
        loadRecovery: (_) async => origin,
        replacement: (
          load: (_) async => (pending: null, confirmed: null),
          prepare: (draft, stations) async {
            prepares++;
            expect(stations, {id(3): id(8)});
            return ItineraryReplaceOperation.fromRecovery(
              recovered: origin,
              operationId: id(10),
              draft: draft,
              additions: [
                ItineraryStopSelection(
                  poiId: id(3),
                  stationId: id(8),
                  stopId: id(9),
                ),
              ],
            );
          },
          send: (_) async => throw StateError('No enviar al preparar'),
        ),
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(queried, [id(3)]);
      expect(controller.canPrepare, isFalse);
      controller.select(id(2), id(8));
      expect(controller.canPrepare, isFalse);
      controller.select(id(3), id(8));
      expect(controller.canPrepare, isTrue);
      await controller.prepare();
      expect(prepares, 1);
      final op = controller.replacementStatus!.pending!;
      expect(op.remoteId, id(7));
      expect(op.version, '5');
      expect(op.stops.first.stopId, id(6));
      expect(op.stops.first.stationId, id(5));
      expect(controller.canPrepare, isFalse);
    },
  );

  test(
    'pendiente recuperado se reabre, confirma y conserva cambios posteriores',
    () async {
      final origin = reference();
      final pending = ItineraryReplaceOperation.fromRecovery(
        recovered: origin,
        operationId: id(10),
        draft: edited('Segunda'),
      );
      var sends = 0;
      final controller = ItineraryCreationController(
        edited('Tercera'),
        (_) async => (pending: null, confirmed: null),
        (_) async => throw StateError('No necesita catálogo'),
        (_, _) async => throw StateError('No crear'),
        (_) async => throw StateError('No crear'),
        loadRecovery: (_) async => origin,
        replacement: (
          load: (_) async => (pending: pending, confirmed: null),
          prepare: (draft, stations) async =>
              ItineraryReplaceOperation.afterReplacement(
                previous: pending,
                receipt: receipt(pending),
                operationId: id(11),
                draft: draft,
              ),
          send: (operationId) async {
            sends++;
            expect(operationId, pending.operationId);
            return receipt(pending);
          },
        ),
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.hasLocalChanges, isTrue);
      expect(controller.canPrepare, isFalse);
      expect(sends, 0);
      await controller.sendReplacement();
      expect(sends, 1);
      expect(controller.confirmedVersion, '6');
      expect(controller.hasLocalChanges, isTrue);
      expect(controller.canPrepare, isTrue);
      await controller.prepare();
      expect(controller.replacementStatus!.pending!.version, '6');
    },
  );

  test('referencia de otro borrador bloquea la preparación', () async {
    final controller = ItineraryCreationController(
      edited('Editado'),
      (_) async => (pending: null, confirmed: null),
      (_) async => throw StateError('No catálogo'),
      (_, _) async => throw StateError('No crear'),
      (_) async => throw StateError('No crear'),
      loadRecovery: (_) async => reference(local: 99),
    );
    addTearDown(controller.dispose);
    await controller.load();
    expect(controller.status, isNull);
    expect(controller.recovered, isNull);
    expect(controller.message, isNotNull);
    expect(controller.canPrepare, isFalse);
  });

  testWidgets(
    'recuperación explícita abre copia local y habilita reemplazo, no creación',
    (tester) async {
      final origin = reference();
      final trip = edited('Editado');
      var attempts = 0;
      var prepares = 0;
      var sends = 0;
      var hasDraft = false;
      var reject = true;
      ItineraryReplaceOperation? prepared;
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xffffffff),
          builder: (context, _) => LuumTheme(
            palette: LuumPalette.light,
            child: SingleChildScrollView(
              child: ItineraryAccountPreview(
                loader: ({required bool refresh}) async => [
                  origin.detail.summary,
                ],
                detailLoader: (_) async => origin.detail,
                availablePlaces: origin.draft.stops,
                draftLoader: () async => hasDraft ? [trip] : [],
                draftSaver: (
                  id, {
                  required name,
                  startDate,
                  endDate,
                  required stops,
                }) async => [trip],
                loadCreationStatus: (_) async =>
                    (pending: null, confirmed: null),
                stationOptions: (_) async => throw StateError('No hay altas'),
                prepareCreation: (_, _) async => throw StateError('No crear'),
                sendCreation: (_) async => throw StateError('No crear'),
                loadRecovery: (_) async => origin,
                recoverItinerary: (remoteId, names) async {
                  attempts++;
                  expect(remoteId, origin.remoteId);
                  expect(names, {id(2): 'Anterior'});
                  if (reject) throw const FormatException('No representable');
                  hasDraft = true;
                  return (draftId: trip.id, imported: false);
                },
                replacement: (
                  load: (_) async => (pending: null, confirmed: null),
                  prepare: (value, stations) async {
                    prepares++;
                    expect(stations, isEmpty);
                    final op = ItineraryReplaceOperation.fromRecovery(
                      recovered: origin,
                      operationId: id(10),
                      draft: value,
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

      await tap('Ver itinerario');
      expect(attempts, 0);
      await tap('Recuperar itinerario');
      expect(attempts, 1);
      expect(
        find.textContaining('No se puede recuperar sin perder información'),
        findsOneWidget,
      );
      reject = false;
      await tap('Recuperar itinerario');
      expect(attempts, 2);
      expect(
        find.text('Copia local existente. Se conservan tus cambios.'),
        findsOneWidget,
      );
      expect(prepares, 0);
      expect(sends, 0);
      await tap('Volver a itinerarios');
      await tap('Estado y sincronización');
      expect(find.text('Itinerario recuperado de Aura beh.'), findsOneWidget);
      expect(find.text('Versión recuperada: 5'), findsOneWidget);
      expect(find.text('Preparar operación local'), findsNothing);
      await tap('Preparar actualización');
      expect(prepares, 1);
      expect(sends, 0);
      await tap('Enviar actualización guardada');
      expect(sends, 1);
      expect(find.text('Última versión confirmada: 6'), findsOneWidget);
      expect(find.text('Preparar actualización'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
