import '../entities/favorite_sync_receipt.dart';
import '../entities/pending_favorite_operation.dart';

abstract interface class FavoriteSyncRepository {
  Future<FavoriteSyncReceipt> apply(
    String bearer,
    PendingFavoriteOperation operation,
  );
}
