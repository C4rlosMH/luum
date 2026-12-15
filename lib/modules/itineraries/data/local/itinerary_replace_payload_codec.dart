import 'dart:convert';

import '../../domain/entities/itinerary_draft.dart';
import '../../domain/entities/itinerary_replace_operation.dart';
import 'itinerary_create_payload_codec.dart';

/// Reuse the creation codec for the shared trip payload. Require exact
/// canonical replacement bytes, including remote identity and base version.
abstract final class ItineraryReplacePayloadCodec {
  static ItineraryReplaceOperation decode(
    String operationId,
    String draftId,
    String payload,
  ) {
    final value = jsonDecode(payload);
    if (value is! Map<String, Object?> ||
        value['payload'] is! Map<String, Object?>) {
      throw const FormatException('Actualización guardada no válida.');
    }
    final trip = Map<String, Object?>.of(
      value['payload'] as Map<String, Object?>,
    );
    final remoteId = trip.remove('id');
    final version = trip.remove('version');
    if (remoteId is! String || version is! String) {
      throw const FormatException('Identidad remota guardada no válida.');
    }
    final shared = ItineraryCreatePayloadCodec.decode(
      operationId,
      draftId,
      jsonEncode({
        'operationId': operationId,
        'action': 'create',
        'payload': trip,
      }),
    );
    final operation = ItineraryReplaceOperation.restore(
      operationId: operationId,
      draft: ItineraryDraft(
        id: draftId,
        name: shared.name,
        startDate: shared.startDate,
        endDate: shared.endDate,
        stops: shared.stops.map(
          (stop) => DraftPlace(id: stop.poiId, name: stop.poiId),
        ),
      ),
      selections: shared.stops,
      remoteId: remoteId,
      version: version,
    );
    if (jsonEncode(operation.toJson()) != payload) {
      throw const FormatException('Actualización guardada no canónica.');
    }
    return operation;
  }
}
