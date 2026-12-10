import '../../../../core/identity/record_identity.dart';
import '../../../../core/network/api_failure.dart';
import '../../domain/entities/itinerary_detail.dart';
import '../../domain/repositories/itinerary_detail_repository.dart';
import '../models/itinerary_detail_codec.dart';
import '../../../../core/network/private_json_api_client.dart';
import '../../domain/entities/itinerary_summary.dart';
import '../../domain/repositories/itinerary_repository.dart';
import '../models/itinerary_list_codec.dart';

final class RemoteItineraryRepository
    implements ItineraryRepository, ItineraryDetailRepository {
  RemoteItineraryRepository(this._client);
  final PrivateJsonApiClient _client;
  @override
  Future<List<ItinerarySummary>> list(String bearer) async {
    final response = await _client.requestPrivateJson(
      '/api/v1/me/itineraries',
      method: PrivateJsonMethod.get,
      expectedStatus: 200,
      bearer: bearer,
    );
    try {
      return ItineraryListCodec.decode(response);
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }
  }

  @override
  Future<ItineraryDetail> detail(String bearer, String id) async {
    if (!RecordIdentity.validId(id)) {
      throw ArgumentError('Identidad no válida.');
    }
    final response = await _client.requestPrivateJson(
      '/api/v1/me/itineraries/$id',
      method: PrivateJsonMethod.get,
      expectedStatus: 200,
      bearer: bearer,
    );
    try {
      return ItineraryDetailCodec.decode(response, id);
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }
  }
}
