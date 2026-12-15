import '../entities/itinerary_replace_operation.dart';

abstract interface class ItineraryReplaceRepository {
  Future<ItineraryReplaceReceipt> apply(
    String bearer,
    ItineraryReplaceOperation operation,
  );
}
