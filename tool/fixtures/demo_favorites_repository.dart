import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/favorites/domain/repositories/favorites_repository.dart';

/// Synthetic response; no remote requests or real private records.
final class DemoFavoritesRepository implements FavoritesRepository {
  @override
  Future<List<FavoriteRecord>> list(String bearer) async => [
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
}
