import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';

String id(int value) =>
    '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}';

ItineraryDraft draft({bool empty = false}) => ItineraryDraft(
  id: id(1),
  name: ' Viaje ',
  startDate: '2026-12-15',
  stops: empty
      ? const []
      : [DraftPlace(id: id(2), name: 'A'), DraftPlace(id: id(3), name: 'B')],
);

ItineraryStopSelection selection(int poi, int stop, {int station = 6}) =>
    ItineraryStopSelection(
      poiId: id(poi),
      stationId: id(station),
      stopId: id(stop),
    );

ItineraryCreateOperation prepare(Iterable<ItineraryStopSelection> selections) =>
    ItineraryCreateOperation(
      operationId: id(9),
      draft: draft(),
      selections: selections,
    );

void main() {
  test('usa el contrato create exacto y el orden del borrador', () {
    final operation = prepare([selection(3, 5), selection(2, 4)]);
    expect(operation.draftId, id(1));
    expect(operation.toJson(), {
      'operationId': id(9),
      'action': 'create',
      'payload': {
        'name': 'Viaje',
        'startDate': '2026-12-15',
        'endDate': null,
        'stops': [
          {
            'id': id(4),
            'stationId': id(6),
            'poiId': id(2),
            'visitDate': null,
            'notes': null,
          },
          {
            'id': id(5),
            'stationId': id(6),
            'poiId': id(3),
            'visitDate': null,
            'notes': null,
          },
        ],
      },
    });
  });
  test('no inventa una estación cuando falta una selección', () {
    expect(() => prepare([selection(2, 4)]), throwsFormatException);
  });
  test('rechaza POI extra, repetidos e identidades de parada repetidas', () {
    expect(
      () => prepare([selection(2, 4), selection(3, 5), selection(7, 8)]),
      throwsFormatException,
    );
    expect(
      () => prepare([selection(2, 4), selection(2, 5)]),
      throwsFormatException,
    );
    expect(
      () => prepare([selection(2, 4), selection(3, 4)]),
      throwsFormatException,
    );
  });
  test('rechaza identidad de estación inválida', () {
    expect(
      () => ItineraryStopSelection(poiId: id(2), stationId: '', stopId: id(4)),
      throwsFormatException,
    );
  });
  test('no reutiliza la identidad local ni la de operación como parada', () {
    expect(
      () => prepare([selection(2, 1), selection(3, 5)]),
      throwsFormatException,
    );
    expect(
      () => prepare([selection(2, 9), selection(3, 5)]),
      throwsFormatException,
    );
    expect(
      () => ItineraryCreateOperation(
        operationId: id(1),
        draft: draft(),
        selections: [selection(2, 4), selection(3, 5)],
      ),
      throwsFormatException,
    );
  });
  test('preparación inmutable y repetición del payload exacto', () {
    final selections = [selection(2, 4), selection(3, 5)];
    final operation = prepare(selections);
    final first = operation.toJson();
    selections.clear();
    expect(operation.stops.clear, throwsUnsupportedError);
    final changed = operation.toJson();
    (changed['payload'] as Map<String, Object?>)['name'] = 'Otro';
    expect(operation.toJson(), first);
  });
  test('admite un borrador sin paradas según el contrato existente', () {
    final operation = ItineraryCreateOperation(
      operationId: id(9),
      draft: draft(empty: true),
      selections: const [],
    );
    expect(operation.stops, isEmpty);
  });
}
