import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_detail.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_recovery_reference.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

ItineraryStop stop(
  int n, {
  int? poi,
  int? event,
  int? eventDate,
  String? visitDate,
  String? notes,
}) => ItineraryStop(
  id: id(n),
  stationId: id(20),
  poiId: poi == null ? null : id(poi),
  eventId: event == null ? null : id(event),
  eventDateId: eventDate == null ? null : id(eventDate),
  visitDate: visitDate,
  notes: notes,
  version: '8',
);

ItineraryDetail detail({
  List<ItineraryStop>? stops,
  String version = '5',
  String name = 'Viaje',
}) => ItineraryDetail(
  summary: ItinerarySummary(
    id: id(1),
    name: name,
    startDate: '2026-12-15',
    endDate: '2026-12-16',
    version: version,
  ),
  stops: stops ?? [stop(10, poi: 3), stop(11, poi: 2)],
);

ItineraryRecoveryReference recover(
  ItineraryDetail value, {
  String? local,
  Map<String, String>? names,
}) => ItineraryRecoveryReference.fromDetail(
  detail: value,
  draftId: local ?? id(30),
  placeNames: names ?? {id(2): 'A', id(3): 'B'},
);

void main() {
  test('conserva identidad remota, versión, orden y UUID de paradas', () {
    final source = detail();
    final reference = recover(source);
    expect(reference.detail, same(source));
    expect(reference.remoteId, id(1));
    expect(reference.version, '5');
    expect(reference.draft.id, id(30));
    expect(reference.draft.name, 'Viaje');
    expect(reference.draft.startDate, '2026-12-15');
    expect(reference.draft.endDate, '2026-12-16');
    expect(reference.draft.stops.map((p) => p.name), ['B', 'A']);
    expect(reference.stops.map((s) => s.stopId), [id(10), id(11)]);
    expect(reference.stops.map((s) => s.stationId), [id(20), id(20)]);
    expect(reference.stops.clear, throwsUnsupportedError);
    expect(reference.detail.stops.first.version, '8');
  });

  test('permite un itinerario remoto vacío', () {
    final reference = recover(detail(stops: []), names: {});
    expect(reference.draft.stops, isEmpty);
    expect(reference.matchesDraft(reference.draft), isTrue);
  });

  test('no confunde la identidad local con recurso ni parada remota', () {
    for (final local in [id(1), id(10), 'invalid']) {
      expect(() => recover(detail(), local: local), throwsFormatException);
    }
    expect(
      () => recover(detail(stops: [stop(1, poi: 2)])),
      throwsFormatException,
    );
  });

  test('rechaza paradas sin POI, repetidas o vinculadas a eventos', () {
    for (final stops in <List<ItineraryStop>>[
      [stop(10)],
      [stop(10, poi: 2), stop(11, poi: 2)],
      [stop(10, poi: 2, event: 40)],
      [stop(10, poi: 2, eventDate: 41)],
    ]) {
      expect(() => recover(detail(stops: stops)), throwsFormatException);
    }
  });

  test('no descarta notas ni fechas de visita al recuperar', () {
    for (final value in [
      stop(10, poi: 2, notes: 'Nota privada'),
      stop(10, poi: 2, notes: ''),
      stop(10, poi: 2, visitDate: '2026-12-15'),
    ]) {
      final source = detail(stops: [value]);
      expect(() => recover(source), throwsFormatException);
      expect(source.stops.single, same(value));
    }
  });

  test('exige etiquetas disponibles sin inventar lugares', () {
    expect(() => recover(detail(), names: {id(2): 'A'}), throwsFormatException);
    expect(
      () => recover(detail(), names: {id(2): 'A', id(3): ' '}),
      throwsFormatException,
    );
  });

  test('no normaliza nombre remoto ni desborda la versión bigint', () {
    expect(() => recover(detail(name: ' Viaje ')), throwsFormatException);
    expect(
      () => recover(detail(version: '9223372036854775807')),
      throwsFormatException,
    );
    expect(
      recover(detail(version: '9223372036854775806')).version,
      '9223372036854775806',
    );
  });

  test('detecta cambios de contenido e ignora etiquetas de catálogo', () {
    final ref = recover(detail());
    ItineraryDraft candidate({
      String? local,
      String name = 'Viaje',
      String? end = '2026-12-16',
      List<int> pois = const [3, 2],
    }) => ItineraryDraft(
      id: local ?? id(30),
      name: name,
      startDate: '2026-12-15',
      endDate: end,
      stops: [for (final poi in pois) DraftPlace(id: id(poi), name: 'New')],
    );
    expect(ref.matchesDraft(candidate()), isTrue);
    expect(ref.matchesDraft(candidate(name: 'Otro')), isFalse);
    expect(ref.matchesDraft(candidate(end: null)), isFalse);
    expect(ref.matchesDraft(candidate(local: id(31))), isFalse);
    expect(ref.matchesDraft(candidate(pois: [2, 3])), isFalse);
    expect(ref.matchesDraft(candidate(pois: [3])), isFalse);
    expect(ref.matchesDraft(candidate(pois: [3, 2, 4])), isFalse);
  });
}
