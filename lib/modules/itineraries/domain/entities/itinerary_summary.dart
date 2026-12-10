import '../../../../core/identity/record_identity.dart';

/// Confirmed list projection; no stops or provisional identities in this model.
final class ItinerarySummary {
  ItinerarySummary({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.version,
  }) {
    if (!RecordIdentity.validId(id) ||
        !RecordIdentity.validVersion(version) ||
        name.trim().isEmpty ||
        name.runes.length > 160 ||
        !validDate(startDate) ||
        !validDate(endDate) ||
        (startDate != null &&
            endDate != null &&
            startDate!.compareTo(endDate!) > 0)) {
      throw const FormatException('Itinerario no válido.');
    }
  }
  final String id, name, version;
  final String? startDate, endDate;

  static bool validDate(String? value) {
    if (value == null) {
      return true;
    }
    if (value.length != 10 ||
        !RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(value)) {
      return false;
    }
    final date = DateTime.tryParse(value);
    return date != null &&
        date.year > 0 &&
        date.toIso8601String().substring(0, 10) == value;
  }

  static List<ItinerarySummary> validatedList(Iterable<ItinerarySummary> rows) {
    final result = <ItinerarySummary>[];
    final ids = <String>{};
    for (final row in rows) {
      if (result.length >= 1000 || !ids.add(row.id)) {
        throw const FormatException('Inventario de itinerarios no válido.');
      }
      result.add(row);
    }
    return List.unmodifiable(result);
  }
}
