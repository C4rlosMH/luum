import '../entities/itinerary_summary.dart';

abstract interface class ItineraryRepository {
  Future<List<ItinerarySummary>> list(String bearer);
}

abstract interface class ItineraryCache {
  Future<List<ItinerarySummary>?> read(String accountId);
  Future<void> replace(String accountId, List<ItinerarySummary> rows);
}
