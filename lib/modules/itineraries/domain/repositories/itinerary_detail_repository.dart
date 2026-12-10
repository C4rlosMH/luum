import '../entities/itinerary_detail.dart';

abstract interface class ItineraryDetailRepository {
  Future<ItineraryDetail> detail(String bearer, String id);
}
