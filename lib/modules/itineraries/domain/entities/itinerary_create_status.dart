import 'itinerary_create_link.dart';
import 'itinerary_create_operation.dart';
import 'itinerary_replace_operation.dart';
import '../repositories/itinerary_replace_store.dart';

/// Local acknowledgement, not a live remote snapshot.
typedef ItineraryReplaceStatus = ({
  ItineraryReplaceOperation? pending,
  ConfirmedItineraryReplacement? confirmed,
});

/// A creation acknowledgement is not evidence of current remote contents.
typedef ItineraryCreateStatus = ({
  ItineraryCreateOperation? pending,
  ItineraryCreateLink? confirmed,
});

typedef ItineraryStationChoice = ({String id, String name});
typedef ItineraryStationLoader = Future<List<ItineraryStationChoice>> Function(
  String poiId,
);
