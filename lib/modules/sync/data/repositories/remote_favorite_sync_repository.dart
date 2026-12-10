import '../../../../core/network/api_failure.dart';
import '../../../../core/network/private_json_api_client.dart';
import '../../domain/entities/favorite_sync_receipt.dart';
import '../../domain/entities/pending_favorite_operation.dart';
import '../../domain/repositories/favorite_sync_repository.dart';

final class RemoteFavoriteSyncRepository implements FavoriteSyncRepository {
  RemoteFavoriteSyncRepository(this._client);
  final PrivateJsonApiClient _client;

  @override
  Future<FavoriteSyncReceipt> apply(
    String bearer,
    PendingFavoriteOperation operation,
  ) async {
    final value = await _client.requestPrivateJson(
      '/api/v1/me/sync',
      method: PrivateJsonMethod.post,
      expectedStatus: 200,
      bearer: bearer,
      body: operation.toJson(),
    );
    if (value is! Map<String, Object?> ||
        value.length != 3 ||
        !value.keys.every(
          const {'operationId', 'replayed', 'result'}.contains,
        )) {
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
    final deleted = result['deleted'];
    if (id is! String || version is! String || deleted is! bool) {
      throw const ApiFailure.invalidResponse();
    }
    try {
      final receipt = FavoriteSyncReceipt(
        operationId: operationId,
        id: id,
        version: version,
        deleted: deleted,
        replayed: replayed,
      );
      receipt.verify(operation);
      return receipt;
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }
  }
}
