import 'dart:convert';

import '../../domain/entities/itinerary_recovery_reference.dart';
import '../models/itinerary_detail_codec.dart';

/// Canonical initial read, including stop versions and original display labels.
abstract final class ItineraryRecoveryPayloadCodec {
  static String encode(ItineraryRecoveryReference reference) {
    final detail = reference.detail;
    final summary = detail.summary;
    return jsonEncode({
      'detail': {
        'id': summary.id,
        'name': summary.name,
        'startDate': summary.startDate,
        'endDate': summary.endDate,
        'version': summary.version,
        'stops': [
          for (final stop in detail.stops)
            {
              'id': stop.id,
              'stationId': stop.stationId,
              'poiId': stop.poiId,
              'eventId': stop.eventId,
              'eventDateId': stop.eventDateId,
              'visitDate': stop.visitDate,
              'notes': stop.notes,
              'version': stop.version,
            },
        ],
      },
      'placeNames': {
        for (final place in reference.draft.stops) place.id: place.name,
      },
    });
  }

  static ItineraryRecoveryReference decode({
    required String draftId,
    required String remoteId,
    required String version,
    required String payload,
  }) {
    if (utf8.encode(payload).length > 262144) {
      throw const FormatException('Referencia fuera del presupuesto local.');
    }
    final value = jsonDecode(payload);
    if (value is! Map<String, Object?> || value.length != 2) {
      throw const FormatException('Referencia recuperada no válida.');
    }
    final names = value['placeNames'];
    if (names is! Map<String, Object?> || names.length > 100) {
      throw const FormatException('Etiquetas recuperadas no válidas.');
    }
    final labels = <String, String>{};
    for (final entry in names.entries) {
      final name = entry.value;
      if (name is! String) {
        throw const FormatException('Etiqueta recuperada no válida.');
      }
      labels[entry.key] = name;
    }
    final detail = ItineraryDetailCodec.decode(value['detail'], remoteId);
    final reference = ItineraryRecoveryReference.fromDetail(
      detail: detail,
      draftId: draftId,
      placeNames: labels,
    );
    if (reference.version != version || encode(reference) != payload) {
      throw const FormatException('Referencia recuperada contradictoria.');
    }
    return reference;
  }
}
