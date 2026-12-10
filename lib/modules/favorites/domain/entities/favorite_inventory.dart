import '../../../sync/domain/entities/pending_favorite_operation.dart';
import 'favorite_edit_state.dart';
import 'favorite_record.dart';

/// One local inventory for all visible cards. No token or database row in UI.
final class FavoriteInventory {
  FavoriteInventory(
    List<FavoriteRecord>? records,
    List<PendingFavoriteOperation> pending,
  ) : hasSnapshot = records != null,
      _confirmed = Map.unmodifiable({
        for (final r in records ?? const <FavoriteRecord>[])
          if (r.poiId != null) r.poiId!: !r.deleted,
      }),
      _pending = Map.unmodifiable({
        for (final operation in pending) operation.targetId: operation,
      });

  final bool hasSnapshot;
  final Map<String, bool> _confirmed;
  final Map<String, PendingFavoriteOperation> _pending;

  FavoriteEditState forPlace(String id) => FavoriteEditState(
    hasSnapshot: hasSnapshot,
    confirmedSaved: _confirmed[id] ?? false,
    pending: _pending[id],
  );
}
