import '../entities/itinerary_create_link.dart';
import '../entities/itinerary_create_operation.dart';
import '../entities/itinerary_create_receipt.dart';

abstract interface class ItineraryCreateConfirmation {
  Future<ItineraryCreateLink> confirm(
    String accountId,
    ItineraryCreateOperation operation,
    ItineraryCreateReceipt receipt,
  );

  Future<ItineraryCreateLink?> find(String accountId, String draftId);
}
