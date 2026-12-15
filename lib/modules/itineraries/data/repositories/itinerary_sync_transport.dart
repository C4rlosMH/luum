import '../../../../core/network/api_failure.dart';
import '../../../../core/network/private_json_api_client.dart';

typedef ItinerarySyncAck = ({
  String operationId,
  String id,
  String version,
  bool replayed,
});

/// Shared wire contract for create and replace. Not a remote snapshot.
Future<ItinerarySyncAck> sendItinerarySubmission(
  PrivateJsonApiClient client,
  String bearer,
  Map<String, Object?> body,
) async {
  final value = await client.requestPrivateJson(
    '/api/v1/me/sync',
    method: PrivateJsonMethod.post,
    expectedStatus: 200,
    bearer: bearer,
    body: body,
  );
  if (value is! Map<String, Object?> ||
      value.length != 3 ||
      !value.keys.every(const {'operationId', 'replayed', 'result'}.contains)) {
    throw const ApiFailure.invalidResponse();
  }
  final result = value['result'];
  final operationId = value['operationId'];
  final replayed = value['replayed'];
  if (result is! Map<String, Object?> ||
      result.length != 3 ||
      !result.keys.every(const {'id', 'version', 'deleted'}.contains) ||
      operationId is! String ||
      replayed is! bool) {
    throw const ApiFailure.invalidResponse();
  }
  final id = result['id'];
  final version = result['version'];
  if (id is! String || version is! String || result['deleted'] != false) {
    throw const ApiFailure.invalidResponse();
  }
  return (
    operationId: operationId,
    id: id,
    version: version,
    replayed: replayed,
  );
}
