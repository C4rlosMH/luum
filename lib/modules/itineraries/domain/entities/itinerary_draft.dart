import '../../../../core/identity/record_identity.dart';
import 'itinerary_summary.dart';

/// Local-only identity. Never interpreted as a server itinerary or version.
final class ItineraryDraft {
  ItineraryDraft({
    required this.id,
    required String name,
    this.startDate,
    this.endDate,
  }) : name = name.trim() {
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
}
