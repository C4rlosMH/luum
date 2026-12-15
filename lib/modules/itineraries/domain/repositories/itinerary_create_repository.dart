import '../entities/itinerary_create_operation.dart';
import '../entities/itinerary_create_receipt.dart';

abstract interface class ItineraryCreateRepository {
  Future<ItineraryCreateReceipt> apply(
    String bearer,
    ItineraryCreateOperation operation,
  );
}
