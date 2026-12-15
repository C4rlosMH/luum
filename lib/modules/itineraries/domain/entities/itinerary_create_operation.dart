import '../../../../core/identity/record_identity.dart';
import 'itinerary_draft.dart';

/// A station explicitly selected for a POI and a stable ID for its stop.
/// The caller must obtain the station from the published catalog. This value
/// does not assert access, routing, or that an association is recommended.
final class ItineraryStopSelection {
  ItineraryStopSelection({
    required this.poiId,
    required this.stationId,
    required this.stopId,
  }) {
    if (![poiId, stationId, stopId].every(RecordIdentity.validId)) {
      throw const FormatException('Identidad de parada no válida.');
    }
  }

  final String poiId, stationId, stopId;
}

/// Immutable preparation of the existing sync create contract.
/// Not an outbox: the operation must be durably stored before its first send.
/// Retries must reuse the same operation ID and entire payload.
final class ItineraryCreateOperation {
  ItineraryCreateOperation({
    required this.operationId,
    required ItineraryDraft draft,
    required Iterable<ItineraryStopSelection> selections,
  }) : draftId = draft.id,
       name = draft.name,
       startDate = draft.startDate,
       endDate = draft.endDate,
       stops = _ordered(draft, selections) {
    if (!RecordIdentity.validId(operationId) ||
        operationId == draftId ||
        stops.any(
          (stop) => stop.stopId == operationId || stop.stopId == draftId,
        )) {
      throw const FormatException('Identidad de operación no válida.');
    }
  }

  final String operationId, draftId, name;
  final String? startDate, endDate;
  final List<ItineraryStopSelection> stops;

  static List<ItineraryStopSelection> _ordered(
    ItineraryDraft draft,
    Iterable<ItineraryStopSelection> selections,
  ) {
    final byPoi = <String, ItineraryStopSelection>{};
    final stopIds = <String>{};
    final draftIds = draft.stops.map((place) => place.id).toSet();
    for (final selection in selections) {
      if (!draftIds.contains(selection.poiId) ||
          byPoi.containsKey(selection.poiId) ||
          !stopIds.add(selection.stopId)) {
        throw const FormatException('Selecciones de paradas no válidas.');
      }
      byPoi[selection.poiId] = selection;
    }
    if (byPoi.length != draft.stops.length) {
      throw const FormatException('Selecciona una estación para cada parada.');
    }
    return List.unmodifiable(draft.stops.map((place) => byPoi[place.id]!));
  }

  /// Compare only editable draft content, not public display labels or the
  /// selected stations/stop IDs that are absent from the local draft model.
  /// Equality says nothing about the current state of the remote itinerary.
  bool matchesDraft(ItineraryDraft draft) {
    if (draft.id != draftId ||
        draft.name != name ||
        draft.startDate != startDate ||
        draft.endDate != endDate ||
        draft.stops.length != stops.length) {
      return false;
    }
    for (var i = 0; i < stops.length; i++) {
      if (draft.stops[i].id != stops[i].poiId) return false;
    }
    return true;
  }

  /// Local draft ID and account identity must not enter the wire payload.
  Map<String, Object?> toJson() => {
    'operationId': operationId,
    'action': 'create',
    'payload': {
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'stops': [
        for (final stop in stops)
          {
            'id': stop.stopId,
            'stationId': stop.stationId,
            'poiId': stop.poiId,
            'visitDate': null,
            'notes': null,
          },
      ],
    },
  };
}
