import '../entities/itinerary_replace_operation.dart';

/// Latest acknowledged local submission, not a live server snapshot.
typedef ConfirmedItineraryReplacement = ({
  ItineraryReplaceOperation operation,
  ItineraryReplaceReceipt receipt,
});

/// Durable account-bound replacement intents and latest local acknowledgement.
/// No network I/O or automatic dispatch.
abstract interface class ItineraryReplaceStore {
  Future<ItineraryReplaceOperation> stage(
    String accountId,
    ItineraryReplaceOperation operation,
  );

  Future<List<ItineraryReplaceOperation>> list(String accountId);

  Future<ConfirmedItineraryReplacement?> find(String accountId, String draftId);

  Future<ConfirmedItineraryReplacement> confirm(
    String accountId,
    ItineraryReplaceOperation operation,
    ItineraryReplaceReceipt receipt,
  );
}
