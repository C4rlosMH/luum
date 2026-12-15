import '../../../../core/identity/record_identity.dart';
import 'itinerary_summary.dart';

/// Snapshot of a public POI reference, not a route or an access guarantee.
final class DraftPlace {
  DraftPlace({required this.id, required String name}) : name = name.trim() {
    if (!RecordIdentity.validId(id) ||
        this.name.isEmpty ||
        this.name.runes.length > 300) {
      throw const FormatException('Lugar del borrador no válido.');
    }
  }
  final String id, name;
}

/// Local-only identity. Never interpreted as a server itinerary or version.
final class ItineraryDraft {
  ItineraryDraft({
    required this.id,
    required String name,
    this.startDate,
    this.endDate,
    Iterable<DraftPlace> stops = const [],
  }) : name = name.trim(),
       stops = List.unmodifiable(stops) {
    final ids = <String>{};
    if (this.stops.length > 100 || this.stops.any((p) => !ids.add(p.id))) {
      throw const FormatException('Paradas del borrador no válidas.');
    }
    if (!RecordIdentity.validId(id) ||
        this.name.isEmpty ||
        this.name.length > 160 ||
        !ItinerarySummary.validDate(startDate) ||
        !ItinerarySummary.validDate(endDate) ||
        (startDate != null &&
            endDate != null &&
            startDate!.compareTo(endDate!) > 0)) {
      throw const FormatException(
        'Revisa el nombre y las fechas del itinerario.',
      );
    }
  }
  final String id, name;
  final String? startDate, endDate;
  final List<DraftPlace> stops;
}
