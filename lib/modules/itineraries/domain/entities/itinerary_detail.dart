import '../../../../core/identity/record_identity.dart';
import 'itinerary_summary.dart';

final class ItineraryStop {
  ItineraryStop({
    required this.id,
    required this.stationId,
    required this.poiId,
    required this.eventId,
    required this.eventDateId,
    required this.visitDate,
    required this.notes,
    required this.version,
  }) {
    if (!RecordIdentity.validId(id) ||
        !RecordIdentity.validId(stationId) ||
        [
          poiId,
          eventId,
          eventDateId,
        ].any((value) => value != null && !RecordIdentity.validId(value)) ||
        !RecordIdentity.validVersion(version) ||
        !ItinerarySummary.validDate(visitDate) ||
        (notes != null && notes!.runes.length > 2000)) {
      throw const FormatException('Parada no válida.');
    }
  }
  final String id, stationId, version;
  final String? poiId, eventId, eventDateId, visitDate, notes;
}

/// Confirmed detail; array order is the server's stop order, not a route.
final class ItineraryDetail {
  ItineraryDetail({
    required this.summary,
    required Iterable<ItineraryStop> stops,
  }) : stops = List.unmodifiable(stops) {
    final ids = <String>{};
    if (this.stops.length > 100 ||
        this.stops.any((stop) => !ids.add(stop.id))) {
      throw const FormatException('Paradas no válidas.');
    }
    for (final stop in this.stops) {
      final date = stop.visitDate;
      final start = summary.startDate;
      final end = summary.endDate;
      if (date != null &&
          ((start != null && date.compareTo(start) < 0) ||
              (end != null && date.compareTo(end) > 0))) {
        throw const FormatException('Fecha de parada fuera del itinerario.');
      }
    }
  }
  final ItinerarySummary summary;
  final List<ItineraryStop> stops;
}
