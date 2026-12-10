import '../../../sync/domain/entities/pending_favorite_operation.dart';

/// Confirmed snapshot and a separate local intent. No invented server record.
final class FavoriteEditState {
  const FavoriteEditState({
    required this.hasSnapshot,
    required this.confirmedSaved,
    required this.pending,
  });
  final bool hasSnapshot;
  final bool confirmedSaved;
  final PendingFavoriteOperation? pending;
  bool get saved => pending?.save ?? confirmedSaved;
}
