import '../entities/itinerary_create_operation.dart';

/// Durable create intents, isolated by account. No network side effects.
abstract interface class ItineraryCreateQueue {
  Future<ItineraryCreateOperation> stage(
    String accountId,
    ItineraryCreateOperation operation,
  );

  Future<List<ItineraryCreateOperation>> list(String accountId);
}
