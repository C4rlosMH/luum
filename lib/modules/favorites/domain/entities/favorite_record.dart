/// Stable server identity; public catalog availability is independent.
final class FavoriteRecord {
  FavoriteRecord({
    required this.id,
    required this.poiId,
    required this.eventId,
    required this.version,
    required this.deleted,
  }) {
    if (!validId(id) ||
        (poiId == null) == (eventId == null) ||
        (poiId != null && !validId(poiId!)) ||
        (eventId != null && !validId(eventId!)) ||
        !validVersion(version)) {
      throw const FormatException('Favorito no válido.');
    }
  }
  final String id;
  final String? poiId;
  final String? eventId;
  final String version;
  final bool deleted;

  static bool _matches(String pattern, String value) {
    final match = RegExp(pattern).matchAsPrefix(value);
    return match != null && match.end == value.length;
  }

  static bool validId(String value) => _matches(
    r'[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}',
    value,
  );
  static bool validVersion(String value) =>
      _matches(r'[1-9][0-9]{0,18}', value) &&
      BigInt.parse(value) <= BigInt.parse('9223372036854775807');

  static List<FavoriteRecord> validatedList(Iterable<FavoriteRecord> records) {
    final ids = <String>{};
    final targets = <String>{};
    final result = <FavoriteRecord>[];
    for (final record in records) {
      if (result.length >= 1000 ||
          !ids.add(record.id) ||
          !targets.add(
            record.poiId == null
                ? 'event:${record.eventId}'
                : 'poi:${record.poiId}',
          )) {
        throw const FormatException('Inventario de favoritos no válido.');
      }
      result.add(record);
    }
    return List.unmodifiable(result);
  }
}
