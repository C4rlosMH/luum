import '../entities/itinerary_recovery_reference.dart';

/// A pre-existing creation or recovery is returned without rewriting its draft.
typedef ItineraryRecoveryResult = ({String draftId, bool imported});

/// Only the application layer may obtain the authenticated remote detail.
/// The store consumes a validated projection; no HTTP or automatic refresh.
abstract interface class ItineraryRecoveryStore {
  Future<ItineraryRecoveryResult> recover(
    String accountId,
    ItineraryRecoveryReference reference,
  );

  Future<ItineraryRecoveryReference?> find(String accountId, String draftId);
}
