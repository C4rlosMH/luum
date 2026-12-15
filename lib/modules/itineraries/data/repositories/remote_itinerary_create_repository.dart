import '../../../../core/network/api_failure.dart';
import '../../../../core/network/private_json_api_client.dart';
import '../../domain/entities/itinerary_create_operation.dart';
import '../../domain/entities/itinerary_create_receipt.dart';
import '../../domain/repositories/itinerary_create_repository.dart';
import 'itinerary_sync_transport.dart';

final class RemoteItineraryCreateRepository
    implements ItineraryCreateRepository {
  const RemoteItineraryCreateRepository(this._client);
  final PrivateJsonApiClient _client;

  @override
  Future<ItineraryCreateReceipt> apply(
    String bearer,
    ItineraryCreateOperation operation,
  ) async {
    final ack = await sendItinerarySubmission(
      _client,
      bearer,
      operation.toJson(),
    );
    try {
      final receipt = ItineraryCreateReceipt(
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
