import '../../../../core/network/api_failure.dart';
import '../../../../core/network/private_json_api_client.dart';
import '../../domain/entities/favorite_record.dart';
import '../../domain/repositories/favorites_repository.dart';

final class RemoteFavoritesRepository implements FavoritesRepository {
  RemoteFavoritesRepository(this._client);
  final PrivateJsonApiClient _client;

  @override
  Future<List<FavoriteRecord>> list(String bearer) async {
    final value = await _client.requestPrivateJson(
      '/api/v1/me/favorites',
      method: PrivateJsonMethod.get,
      expectedStatus: 200,
      bearer: bearer,
    );
    return decode(value);
  }

  static String? _nullableString(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw const FormatException('Destino no válido.');
  }

  static List<FavoriteRecord> decode(Object? value) {
    try {
      if (value is! List || value.length > 1000) {
        throw const FormatException('Inventario no válido.');
      }
      final rows = <FavoriteRecord>[];
      const keys = {'id', 'poiId', 'eventId', 'version', 'deleted'};
      for (final row in value) {
        if (row is! Map<String, Object?> ||
            row.length != keys.length ||
            !row.keys.every(keys.contains)) {
          throw const FormatException('Registro no válido.');
        }
        final id = row['id'];
        final poi = _nullableString(row['poiId']);
        final event = _nullableString(row['eventId']);
        final version = row['version'];
        final deleted = row['deleted'];
        if (id is! String || version is! String || deleted is! bool) {
          throw const FormatException('Tipos no válidos.');
        }
        rows.add(
          FavoriteRecord(
            id: id,
            poiId: poi,
            eventId: event,
            version: version,
            deleted: deleted,
          ),
        );
      }
      return FavoriteRecord.validatedList(rows);
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }
  }
}
