import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_link.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryDraft draft({
  int draftId = 1,
  String name = 'Viaje',
  String? startDate = '2026-12-15',
  List<int> pois = const [2, 3],
}) => ItineraryDraft(
  id: id(draftId),
  name: name,
  startDate: startDate,
  stops: [for (final poi in pois) DraftPlace(id: id(poi), name: 'POI $poi')],
);

ItineraryStopSelection selection(int poi, int stop) =>
    ItineraryStopSelection(poiId: id(poi), stationId: id(6), stopId: id(stop));

ItineraryCreateLink confirmed() => ItineraryCreateLink(
  draftId: id(1),
  operationId: id(9),
  remoteId: id(10),
  version: '1',
  submitted: ItineraryCreateOperation(
    operationId: id(9),
    draft: draft(),
    selections: [selection(2, 4), selection(3, 5)],
  ),
);

ItineraryReplaceOperation prepare(
  ItineraryDraft edited, {
  int opId = 11,
  Iterable<ItineraryStopSelection> additions = const [],
}) => ItineraryReplaceOperation.fromCreation(
  confirmed: confirmed(),
  operationId: id(opId),
  draft: edited,
  additions: additions,
);

ItineraryReplaceReceipt receipt({
  int opId = 11,
  int remoteId = 10,
  String version = '2',
  bool replayed = false,
}) => ItineraryReplaceReceipt(
  operationId: id(opId),
  id: id(remoteId),
  version: version,
  replayed: replayed,
);

void main() {
  test('replace usa ID remoto, versión confirmada y orden del borrador', () {
    final operation = prepare(
      draft(name: 'Otro viaje', startDate: null, pois: [3, 2]),
    );
    expect(operation.toJson(), {
      'operationId': id(11),
      'action': 'replace',
      'payload': {
        'id': id(10),
        'version': '1',
        'name': 'Otro viaje',
        'startDate': null,
        'endDate': null,
        'stops': [
          {
            'id': id(5),
            'stationId': id(6),
            'poiId': id(3),
            'visitDate': null,
            'notes': null,
          },
          {
            'id': id(4),
            'stationId': id(6),
            'poiId': id(2),
            'visitDate': null,
            'notes': null,
          },
        ],
      },
    });
  });

  test('admite eliminar paradas y agregar POI con selección explícita', () {
    final operation = prepare(
      draft(pois: [7, 3]),
      additions: [selection(7, 8)],
    );
    expect(operation.stops.map((stop) => stop.stopId), [id(8), id(5)]);
    expect(prepare(draft(pois: [])).stops, isEmpty);
  });

  test('no inventa estaciones ni permite cambiar una parada retenida', () {
    expect(() => prepare(draft(pois: [2, 7])), throwsFormatException);
    expect(
      () => prepare(draft(name: 'Editado'), additions: [selection(2, 8)]),
      throwsFormatException,
    );
  });

  test('rechaza reciclar una parada eliminada para otro POI', () {
    expect(
      () => prepare(draft(pois: [7, 3]), additions: [selection(7, 4)]),
      throwsFormatException,
    );
  });

  test('rechaza borrador ajeno, operación repetida y ausencia de cambios', () {
    expect(() => prepare(draft(draftId: 20)), throwsFormatException);
    expect(() => prepare(draft(name: 'Otro'), opId: 9), throwsFormatException);
    expect(() => prepare(draft(name: 'Otro'), opId: 10), throwsFormatException);
    expect(() => prepare(draft(name: 'Otro'), opId: 4), throwsFormatException);
    expect(() => prepare(draft()), throwsFormatException);
  });

  test('la preparación conserva la instantánea y el payload inmutable', () {
    final edited = draft(pois: [2, 7]);
    final additions = [selection(7, 8)];
    final operation = prepare(edited, additions: additions);
    final expected = operation.toJson();
    additions.clear();
    expect(operation.stops.clear, throwsUnsupportedError);
    final changed = operation.toJson();
    (changed['payload'] as Map<String, Object?>)['name'] = 'Alterado';
    expect(operation.toJson(), expected);
    expect(operation.matchesDraft(edited), isTrue);
    expect(
      operation.matchesDraft(draft(name: 'Posterior', pois: [2, 7])),
      isFalse,
    );
  });

  test(
    'recibo exige operación, identidad remota y versión siguiente exactas',
    () {
      final operation = prepare(draft(name: 'Otro'));
      receipt().verify(operation);
      receipt(replayed: true).verify(operation);
      expect(() => receipt(opId: 12).verify(operation), throwsFormatException);
      expect(
        () => receipt(remoteId: 12).verify(operation),
        throwsFormatException,
      );
      expect(
        () => receipt(version: '1').verify(operation),
        throwsFormatException,
      );
      expect(
        () => receipt(version: '3').verify(operation),
        throwsFormatException,
      );
      expect(() => receipt(version: '02'), throwsFormatException);
    },
  );

  test('la siguiente actualización usa el recibo anterior, no la creación', () {
    final previous = prepare(draft(name: 'Segundo', pois: [3, 2]));
    final next = ItineraryReplaceOperation.afterReplacement(
      previous: previous,
      receipt: receipt(replayed: true),
      operationId: id(12),
      draft: draft(name: 'Tercero', pois: [2, 3]),
    );
    expect(next.version, '2');
    expect(next.nextVersion, '3');
    expect(next.remoteId, previous.remoteId);
    expect(next.stops.map((stop) => stop.stopId), [id(4), id(5)]);
    receipt(opId: 12, version: '3').verify(next);
    expect(
      () => ItineraryReplaceOperation.afterReplacement(
        previous: previous,
        receipt: receipt(version: '3'),
        operationId: id(12),
        draft: draft(name: 'Tercero'),
      ),
      throwsFormatException,
    );
  });
}
