import '../entities/itinerary_draft.dart';

abstract interface class ItineraryDraftStore {
  Future<List<ItineraryDraft>> list(String accountId);
  Future<List<ItineraryDraft>> save(
    String accountId,
    ItineraryDraft draft, {
    required bool create,
  });
}
