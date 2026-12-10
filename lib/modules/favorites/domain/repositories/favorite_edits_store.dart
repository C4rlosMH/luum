import '../../../sync/domain/entities/favorite_sync_receipt.dart';
import '../../../sync/domain/entities/pending_favorite_operation.dart';
import '../entities/favorite_record.dart';
import '../entities/favorite_edit_state.dart';

abstract interface class FavoriteEditsStore {
  Future<List<PendingFavoriteOperation>> pending(String accountId);
  Future<FavoriteEditState> inspect(String accountId, String poiId);
  Future<FavoriteEditState> stage(
    String accountId,
    String poiId, {
    required bool save,
  });
  Future<FavoriteEditState> complete(
    String accountId,
    PendingFavoriteOperation operation,
    FavoriteSyncReceipt receipt,
    List<FavoriteRecord> snapshot,
  );
}
