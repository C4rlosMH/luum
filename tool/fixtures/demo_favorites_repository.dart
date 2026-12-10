import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/sync/domain/entities/favorite_sync_receipt.dart';
import 'package:luum/modules/sync/domain/entities/pending_favorite_operation.dart';
import 'package:luum/modules/sync/domain/repositories/favorite_sync_repository.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/favorites/domain/repositories/favorites_repository.dart';

/// Synthetic response; no remote requests or real private records.
final class DemoFavoritesRepository
    implements FavoritesRepository, FavoriteSyncRepository {
  final _receipts = <String, FavoriteSyncReceipt>{};
  final _requests = <String, String>{};
  final _records = <FavoriteRecord>[
    FavoriteRecord(
      id: '00000000-0000-4000-8000-000000000101',
      poiId: '00000000-0000-0000-0000-000000000006',
      eventId: null,
      version: '1',
      deleted: false,
    ),
    FavoriteRecord(
      id: '00000000-0000-4000-8000-000000000102',
      poiId: '00000000-0000-4000-8000-000000000202',
      eventId: null,
      version: '2',
      deleted: true,
    ),
  ];

  @override
  Future<List<FavoriteRecord>> list(String bearer) async =>
      List.unmodifiable(_records);

  @override
  Future<FavoriteSyncReceipt> apply(
    String bearer,
    PendingFavoriteOperation operation,
  ) async {
    final previous = _receipts[operation.operationId];
    if (previous != null) {
      if (_requests[operation.operationId] != operation.toJson().toString()) {
        throw ApiFailure.fromHttpStatus(409);
      }
      return FavoriteSyncReceipt(
        operationId: previous.operationId,
        id: previous.id,
        version: previous.version,
        deleted: previous.deleted,
        replayed: true,
      );
    }
    final index = _records.indexWhere((row) => row.poiId == operation.targetId);
    final old = index < 0 ? null : _records[index];
    if (!operation.save && (old == null || old.deleted)) {
      throw ApiFailure.fromHttpStatus(404);
    }
    if ((old?.version ?? '0') != operation.baseVersion) {
      throw ApiFailure.fromHttpStatus(409);
    }
    final row = FavoriteRecord(
      id: old?.id ?? PendingFavoriteOperation.newId(),
      poiId: operation.targetId,
      eventId: null,
      version: old != null && !old.deleted && operation.save
          ? old.version
          : (BigInt.parse(operation.baseVersion) + BigInt.one).toString(),
      deleted: !operation.save,
    );
    if (index < 0) {
      _records.add(row);
    } else {
      _records[index] = row;
    }
    final receipt = FavoriteSyncReceipt(
      operationId: operation.operationId,
      id: row.id,
      version: row.version,
      deleted: row.deleted,
      replayed: false,
    );
    _receipts[operation.operationId] = receipt;
    _requests[operation.operationId] = operation.toJson().toString();
    return receipt;
  }
}
