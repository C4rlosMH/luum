import 'itinerary_create_link.dart';
import 'itinerary_create_operation.dart';

/// A creation acknowledgement is not evidence of current remote contents.
typedef ItineraryCreateStatus = ({
  ItineraryCreateOperation? pending,
  ItineraryCreateLink? confirmed,
});

typedef ItineraryStationChoice = ({String id, String name});
typedef ItineraryStationLoader = Future<List<ItineraryStationChoice>> Function(
  String poiId,
);
