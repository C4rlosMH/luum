import '../entities/favorite_record.dart';

/// Data-layer contract; bearer stays outside presentation.
abstract interface class FavoritesRepository {
  Future<List<FavoriteRecord>> list(String bearer);
}
