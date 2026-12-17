import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_detail.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_recovery_reference.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_replace_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryRecoveryReference recovered({String version = '5'}) =>
    ItineraryRecoveryReference.fromDetail(
      detail: ItineraryDetail(
        summary: ItinerarySummary(
          id: id(1),
          name: 'Original',
          startDate: null,
          endDate: null,
          version: version,
        ),
        stops: [
          for (final n in [2, 3])
            ItineraryStop(
              id: id(n + 10),
              stationId: id(n + 20),
              poiId: id(n),
              eventId: null,
              eventDateId: null,
              visitDate: null,
              notes: null,
              version: '7',
            ),
        ],
      ),
      draftId: id(30),
      placeNames: {id(2): 'A', id(3): 'B'},
    );

ItineraryDraft draft({
  int local = 30,
  String name = 'Editado',
  List<int> pois = const [2, 3],
}) => ItineraryDraft(
  id: id(local),
  name: name,
  stops: [for (final n in pois) DraftPlace(id: id(n), name: 'Lugar $n')],
);

ItineraryStopSelection added({int stop = 14}) =>
    ItineraryStopSelection(poiId: id(4), stationId: id(24), stopId: id(stop));

ItineraryReplaceOperation prepare(
  ItineraryRecoveryReference reference,
  ItineraryDraft value, {
  int key = 40,
  List<ItineraryStopSelection> additions = const [],
}) => ItineraryReplaceOperation.fromRecovery(
  recovered: reference,
  operationId: id(key),
  draft: value,
  additions: additions,
);

void main() {
  test('usa identidad y versión recuperadas sin fabricar un create', () {
    final reference = recovered();
    final op = prepare(reference, draft());
    expect(op.remoteId, id(1));
    expect(op.draftId, id(30));
    expect(op.version, '5');
    expect(op.nextVersion, '6');
    expect(op.toJson(), {
      'operationId': id(40),
      'action': 'replace',
      'payload': {
        'id': id(1),
        'version': '5',
        'name': 'Editado',
        'startDate': null,
        'endDate': null,
        'stops': [
          for (final n in [2, 3])
            {
              'id': id(n + 10),
              'stationId': id(n + 20),
              'poiId': id(n),
              'visitDate': null,
              'notes': null,
            },
        ],
      },
    });
    expect(reference.draft.name, 'Original');
    expect(reference.detail.stops.first.version, '7');
  });

  test(
    'reordena conserva elimina y agrega paradas sin alterar las retenidas',
    () {
      final reference = recovered();
      final reordered = prepare(reference, draft(pois: [3, 2]));
      expect(reordered.stops.map((s) => s.stopId), [id(13), id(12)]);
      final replaced = prepare(
        reference,
        draft(pois: [4, 3]),
        additions: [added()],
      );
      expect(replaced.stops.map((s) => s.stopId), [id(14), id(13)]);
      expect(replaced.stops.map((s) => s.stationId), [id(24), id(23)]);
      expect(prepare(reference, draft(pois: [])).stops, isEmpty);
    },
  );

  test('rechaza ausencia de cambios y un borrador ajeno', () {
    final reference = recovered();
    expect(
      () => prepare(reference, draft(name: 'Original')),
      throwsFormatException,
    );
    expect(() => prepare(reference, draft(local: 31)), throwsFormatException);
  });

  test('rechaza UUID de operación que coincide con una identidad previa', () {
    final reference = recovered();
    for (final key in [1, 12, 13, 30]) {
      expect(
        () => prepare(reference, draft(), key: key),
        throwsFormatException,
      );
    }
  });

  test('exige nuevas selecciones y prohíbe reutilizar UUID de paradas', () {
    final reference = recovered();
    final edited = draft(pois: [3, 4]);
    expect(() => prepare(reference, edited), throwsFormatException);
    expect(
      () => prepare(reference, edited, additions: [added(stop: 12)]),
      throwsFormatException,
    );
    expect(
      () => prepare(reference, edited, additions: [added(stop: 13)]),
      throwsFormatException,
    );
    expect(
      () => prepare(reference, draft(), additions: [added()]),
      throwsFormatException,
    );
  });

  test('un recibo real permite preparar la siguiente actualización', () {
    final first = prepare(recovered(), draft());
    final receipt = ItineraryReplaceReceipt(
      operationId: first.operationId,
      id: first.remoteId,
      version: first.nextVersion,
      replayed: true,
    );
    final next = ItineraryReplaceOperation.afterReplacement(
      previous: first,
      receipt: receipt,
      operationId: id(41),
      draft: draft(name: 'Siguiente'),
    );
    expect(next.version, '6');
    expect(next.nextVersion, '7');
    expect(next.remoteId, first.remoteId);
    expect(next.stops.map((s) => s.stopId), first.stops.map((s) => s.stopId));
    expect(
      () => ItineraryReplaceOperation.afterReplacement(
        previous: first,
        receipt: ItineraryReplaceReceipt(
          operationId: first.operationId,
          id: first.remoteId,
          version: '7',
          replayed: false,
        ),
        operationId: id(41),
        draft: draft(name: 'Siguiente'),
      ),
      throwsFormatException,
    );
  });
}
