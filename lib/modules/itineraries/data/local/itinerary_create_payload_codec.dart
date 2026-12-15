import 'dart:convert';

import '../../domain/entities/itinerary_create_operation.dart';
import '../../domain/entities/itinerary_draft.dart';

/// Validates the canonical persisted creation payload for both local stores.
abstract final class ItineraryCreatePayloadCodec {
  static Never _invalid() => throw const FormatException(
    'Operación de itinerario guardada no válida.',
  );

  static String? _optionalString(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    return _invalid();
  }

  // Rebuild the domain object and require an exact canonical payload. The
  // labels are not part of the wire contract; POI IDs serve only as internal
  // nonempty labels while rebuilding and are never presented to the user.
  static ItineraryCreateOperation decode(
    String operationId,
    String draftId,
    String payload,
  ) {
    final value = jsonDecode(payload);
    if (value is! Map<String, Object?>) {
      _invalid();
    }
    final trip = value['payload'];
    if (trip is! Map<String, Object?>) {
      _invalid();
    }
    final name = trip['name'];
    final start = _optionalString(trip['startDate']);
    final end = _optionalString(trip['endDate']);
    final stops = trip['stops'];
    if (name is! String || stops is! List<Object?> || stops.length > 100) {
      _invalid();
    }
    final selections = <ItineraryStopSelection>[];
    final places = <DraftPlace>[];
    for (final stop in stops) {
      if (stop is! Map<String, Object?>) {
        _invalid();
      }
      final poi = stop['poiId'];
      final station = stop['stationId'];
      final id = stop['id'];
      if (poi is! String || station is! String || id is! String) {
        _invalid();
      }
      selections.add(
        ItineraryStopSelection(poiId: poi, stationId: station, stopId: id),
      );
      places.add(DraftPlace(id: poi, name: poi));
    }
    final operation = ItineraryCreateOperation(
      operationId: operationId,
      draft: ItineraryDraft(
        id: draftId,
        name: name,
        startDate: start,
        endDate: end,
        stops: places,
      ),
      selections: selections,
    );
    if (jsonEncode(operation.toJson()) != payload) {
      _invalid();
    }
    return operation;
  }
}
