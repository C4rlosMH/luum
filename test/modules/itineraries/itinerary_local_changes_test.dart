import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_link.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/presentation/controllers/itinerary_creation_controller.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryDraft draft({
  int local = 1,
  String name = 'Viaje',
  String? start = '2026-12-15',
  String? end = '2026-12-16',
  List<int> pois = const [2, 3],
  String label = 'Lugar',
}) => ItineraryDraft(
  id: id(local),
  name: name,
  startDate: start,
  endDate: end,
  stops: [for (final poi in pois) DraftPlace(id: id(poi), name: label)],
);

ItineraryCreateOperation operation() => ItineraryCreateOperation(
  operationId: id(9),
  draft: draft(),
  selections: [
    for (final poi in [2, 3])
      ItineraryStopSelection(
        poiId: id(poi),
        stationId: id(6),
        stopId: id(poi + 10),
      ),
  ],
);

void main() {
  test(
    'compara contenido sin depender de etiquetas ni idioma del catálogo',
    () {
      final prepared = operation();
      expect(prepared.matchesDraft(draft()), isTrue);
      expect(prepared.matchesDraft(draft(label: 'Updated label')), isTrue);
      expect(prepared.matchesDraft(draft(local: 20)), isFalse);
    },
  );

  test('detecta nombre, fechas y la restauración del contenido original', () {
    final prepared = operation();
    expect(prepared.matchesDraft(draft(name: 'Otro viaje')), isFalse);
    expect(prepared.matchesDraft(draft(start: null)), isFalse);
    expect(prepared.matchesDraft(draft(end: '2026-12-17')), isFalse);
    expect(prepared.matchesDraft(draft()), isTrue);
  });

  test('detecta orden, altas, bajas y sustituciones de POI', () {
    final prepared = operation();
    for (final pois in <List<int>>[
      [3, 2],
      [2],
      [2, 3, 4],
      [2, 4],
      [],
    ]) {
      expect(prepared.matchesDraft(draft(pois: pois)), isFalse);
    }
  });

  test(
    'estado local distingue pendiente, confirmado y ausencia de referencia',
    () async {
      final prepared = operation();
      final confirmed = ItineraryCreateLink(
        draftId: prepared.draftId,
        operationId: prepared.operationId,
        remoteId: id(30),
        version: '1',
        submitted: prepared,
      );
      final controller = ItineraryCreationController(
        draft(name: 'Editado'),
        (_) async => (pending: prepared, confirmed: null),
        (_) async => throw StateError('No necesita catálogo'),
        (_, _) async => throw StateError('No debe preparar'),
        (_) async => throw StateError('No debe enviar'),
      );
      addTearDown(controller.dispose);
      expect(controller.hasLocalChanges, isNull);
      await controller.load();
      expect(controller.hasLocalChanges, isTrue);
      expect(controller.canPrepare, isFalse);
      controller.status = (pending: null, confirmed: confirmed);
      expect(controller.hasLocalChanges, isTrue);
      expect(controller.canPrepare, isFalse);
    },
  );
}
