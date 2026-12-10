import '../../../favorites/domain/entities/favorite_record.dart';
import 'pending_favorite_operation.dart';

/// Compact acknowledgement bound to the exact immutable request.
final class FavoriteSyncReceipt {
  FavoriteSyncReceipt({
    required this.operationId,
    required this.id,
    required this.version,
    required this.deleted,
    required this.replayed,
  }) {
    if (!FavoriteRecord.validId(operationId) ||
        !FavoriteRecord.validId(id) ||
        !FavoriteRecord.validVersion(version)) {
      throw const FormatException('Recibo de sincronización no válido.');
    }
  }
  final String operationId;
  final String id;
  final String version;
  final bool deleted;
  final bool replayed;

  void verify(PendingFavoriteOperation operation) {
    final actual = BigInt.parse(version);
    final base = BigInt.parse(operation.baseVersion);
    if (operationId != operation.operationId ||
        deleted == operation.save ||
        actual < base ||
        actual > base + BigInt.one ||
        (!operation.save && actual == base)) {
      throw const FormatException('Recibo de sincronización no válido.');
    }
  }

  /// A replay can be older than the current authoritative snapshot. Never
  /// overwrite a newer server state with an old receipt.
  void verifySnapshot(
    PendingFavoriteOperation operation,
    List<FavoriteRecord> rows,
  ) {
    verify(operation);
    final matches = rows
        .where((row) => row.poiId == operation.targetId)
        .toList();
    if (matches.length != 1) {
      throw const FormatException('Recibo de sincronización no válido.');
    }
    final row = matches.single;
    if (row.id != id ||
        BigInt.parse(row.version) < BigInt.parse(version) ||
        (row.version == version && row.deleted != deleted)) {
      throw const FormatException('Recibo de sincronización no válido.');
    }
  }
}
