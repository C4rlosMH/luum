import 'dart:convert';

import '../../domain/entities/itinerary_detail.dart';
import 'itinerary_list_codec.dart';

abstract final class ItineraryDetailCodec {
  static String? _optional(Object? value) {
    if (value == null || value is String) {
      return value as String?;
    }
    throw const FormatException('Campo de parada no válido.');
  }

  static String _required(Object? value) {
    if (value is String) {
      return value;
    }
    throw const FormatException('Campo de parada requerido.');
  }

  static ItineraryDetail decode(Object? value, String expectedId) {
    const keys = {'id', 'name', 'startDate', 'endDate', 'version', 'stops'};
    const stopKeys = {
      'id',
      'stationId',
      'poiId',
      'eventId',
      'eventDateId',
      'visitDate',
      'notes',
      'version',
    };
    if (value is! Map<String, Object?> ||
        value.length != keys.length ||
        !value.keys.every(keys.contains) ||
        value['id'] != expectedId) {
      throw const FormatException('Detalle de itinerario no válido.');
    }
    final raw = value['stops'];
    if (raw is! List || raw.length > 100) {
      throw const FormatException('Paradas no válidas.');
    }
    final summary = ItineraryListCodec.decode([
      Map<String, Object?>.of(value)..remove('stops'),
    ]).single;
    final stops = <ItineraryStop>[];
    for (final item in raw) {
      if (item is! Map<String, Object?> ||
          item.length != stopKeys.length ||
          !item.keys.every(stopKeys.contains)) {
        throw const FormatException('Parada no válida.');
      }
      stops.add(
        ItineraryStop(
          id: _required(item['id']),
          stationId: _required(item['stationId']),
          poiId: _optional(item['poiId']),
          eventId: _optional(item['eventId']),
          eventDateId: _optional(item['eventDateId']),
          visitDate: _optional(item['visitDate']),
          notes: _optional(item['notes']),
          version: _required(item['version']),
        ),
      );
    }
    if (utf8.encode(jsonEncode(value)).length > ItineraryListCodec.maxBytes) {
      throw const FormatException('Detalle fuera del presupuesto de lectura.');
    }
    return ItineraryDetail(summary: summary, stops: stops);
  }
}
