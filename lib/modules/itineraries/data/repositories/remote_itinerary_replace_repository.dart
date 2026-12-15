import '../../../../core/network/api_failure.dart';
import '../../../../core/network/private_json_api_client.dart';
import '../../domain/entities/itinerary_replace_operation.dart';
import '../../domain/repositories/itinerary_replace_repository.dart';
import 'itinerary_sync_transport.dart';

final class RemoteItineraryReplaceRepository
    implements ItineraryReplaceRepository {
  const RemoteItineraryReplaceRepository(this._client);
  final PrivateJsonApiClient _client;

  @override
  Future<ItineraryReplaceReceipt> apply(
    String bearer,
    ItineraryReplaceOperation operation,
  ) async {
    final ack = await sendItinerarySubmission(
      _client,
      bearer,
      operation.toJson(),
    );
    try {
      final receipt = ItineraryReplaceReceipt(
        operationId: ack.operationId,
        id: ack.id,
        version: ack.version,
        replayed: ack.replayed,
      );
      receipt.verify(operation);
      return receipt;
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }
  }
}
