import 'dart:convert';

import '../../domain/entities/itinerary_summary.dart';

/// Shared mapping between transport, cached snapshot and domain entities.
abstract final class ItineraryListCodec {
  static const maxBytes = 16384;

  static String? _nullableString(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw const FormatException('Fecha no válida.');
  }

  static List<ItinerarySummary> decode(Object? value) {
    if (value is! List || value.length > 1000) {
      throw const FormatException('Inventario no válido.');
    }
    const keys = {'id', 'name', 'startDate', 'endDate', 'version'};
    final rows = <ItinerarySummary>[];
    for (final row in value) {
      if (row is! Map<String, Object?> ||
          row.length != keys.length ||
          !row.keys.every(keys.contains)) {
        throw const FormatException('Itinerario no válido.');
      }
      final id = row['id'];
      final name = row['name'];
      final start = _nullableString(row['startDate']);
      final end = _nullableString(row['endDate']);
      final version = row['version'];
      if (id is! String || name is! String || version is! String) {
        throw const FormatException('Tipos no válidos.');
      }
      rows.add(
        ItinerarySummary(
          id: id,
          name: name,
          startDate: start,
          endDate: end,
          version: version,
        ),
      );
    }
    final result = ItinerarySummary.validatedList(rows);
    encode(result);
    return result;
  }

  static String encode(List<ItinerarySummary> rows) {
    final checked = ItinerarySummary.validatedList(rows);
    final payload = jsonEncode([
      for (final row in checked)
        {
          'id': row.id,
          'name': row.name,
          'startDate': row.startDate,
          'endDate': row.endDate,
          'version': row.version,
        },
    ]);
    if (utf8.encode(payload).length > maxBytes) {
      throw const FormatException('Inventario fuera del presupuesto local.');
    }
    return payload;
  }
}
