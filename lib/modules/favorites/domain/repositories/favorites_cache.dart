import '../entities/favorite_record.dart';

abstract interface class FavoritesCache {
  Future<List<FavoriteRecord>?> read(String accountId);
  Future<void> replace(String accountId, List<FavoriteRecord> records);
}
