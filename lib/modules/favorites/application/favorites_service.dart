import 'dart:async';

import '../../../core/network/api_failure.dart';
import '../../sync/domain/repositories/favorite_sync_repository.dart';
import '../../sync/domain/entities/pending_favorite_operation.dart';

import '../../users/application/session_service.dart';
import '../../users/domain/entities/user_session.dart';
import '../domain/entities/favorite_record.dart';
import '../domain/entities/favorite_inventory.dart';
import '../domain/entities/favorite_edit_state.dart';
import '../domain/repositories/favorite_edits_store.dart';
import '../domain/repositories/favorites_repository.dart';
import '../domain/repositories/favorites_cache.dart';

/// Local cache is not a pending mutation queue. A failed refresh never replaces it.
final class FavoritesService {
  FavoritesService(
    this._session,
    this._remote,
    this._store, {
    this._edits,
    this._sync,
  });
  final FavoriteSyncRepository? _sync;
  final FavoriteEditsStore? _edits;
  final SessionService _session;
  final FavoritesRepository _remote;
  final FavoritesCache _store;
  Completer<void>? _operation;
  Future<void> get drained => _operation?.future ?? Future<void>.value();

  Future<T> _run<T>(Future<T> Function() action) async {
    if (_operation != null) {
      throw StateError('Consulta de favoritos en curso.');
    }
    final operation = Completer<void>();
    _operation = operation;
    try {
      return await action();
    } finally {
      _operation = null;
      operation.complete();
    }
  }

  Future<List<FavoriteRecord>?> load({required bool refresh}) => _run(() async {
    return await _session.readAccount<List<FavoriteRecord>?>((account) async {
      final id = account.user.id;
      if (!refresh) {
        return _store.read(id);
      }
      return _refresh(account);
    });
  });

  /// One bounded local inventory, serialized with edits and sync by this service.
  /// Both reads are scoped to the exact session. No refresh unless requested.
  Future<FavoriteInventory> inventory({required bool refresh}) =>
      _run(() async {
        final edits = _edits;
        if (edits == null) {
          throw StateError('Edición no disponible.');
        }
        return _session.readAccount((account) async {
          final records = refresh
              ? await _refresh(account)
              : await _store.read(account.user.id);
          final pending = await _forAccount(
            account,
            () => edits.pending(account.user.id),
          );
          return FavoriteInventory(records, pending);
        });
      });

  Future<List<FavoriteRecord>> _refresh(UserSession account) async {
    final records = FavoriteRecord.validatedList(
      await _remote.list(account.token),
    );
    await _session.readAccount<void>((current) async {
      if (!identical(current, account)) {
        throw StateError('La sesión cambió.');
      }
      await _store.replace(account.user.id, records);
    });
    return records;
  }

  /// Read or enqueue local intent. The explicit refresh never drops queued intent.
  Future<FavoriteEditState> edit(
    String poiId, {
    bool? save,
    bool refresh = false,
  }) => _run(() async {
    final edits = _edits;
    if (edits == null || (refresh && save != null)) {
      throw StateError('Edición no disponible.');
    }
    return _session.readAccount((account) async {
      final id = account.user.id;
      if (refresh) {
        await _refresh(account);
      }
      if (save == null) {
        return edits.inspect(id, poiId);
      }
      return edits.stage(id, poiId, save: save);
    });
  });

  /// Count and inspect durable operations without a network call.
  Future<List<PendingFavoriteOperation>> pending() => _run(() async {
    final edits = _edits;
    if (edits == null) {
      throw StateError('Edición no disponible.');
    }
    return _session.readAccount((account) => edits.pending(account.user.id));
  });

  /// Explicit bounded drain. A failure stops the batch; completed operations
  /// stay committed and the failing and unattempted operations stay durable.
  /// No retry, rebase or conflict resolution is implicit.
  Future<int> synchronizePending({int limit = 10}) => _run(() async {
    final edits = _edits;
    final sync = _sync;
    if (limit < 1 || limit > 10) {
      throw ArgumentError.value(limit, 'limit');
    }
    if (edits == null || sync == null) {
      throw StateError('Sincronización no disponible.');
    }
    return _session.readAccount((account) async {
      final operations = await edits.pending(account.user.id);
      var completed = 0;
      for (final operation in operations.take(limit)) {
        await _synchronizeOne(
          account,
          edits,
          sync,
          operation.targetId,
          expectedOperationId: operation.operationId,
        );
        completed++;
      }
      return completed;
    });
  });

  /// Explicit single-target dispatch. Shares the same confirmation path as drain.
  Future<FavoriteEditState> synchronize(String poiId) => _run(() async {
    final edits = _edits;
    final sync = _sync;
    if (edits == null || sync == null) {
      throw StateError('Sincronización no disponible.');
    }
    return _session.readAccount(
      (account) => _synchronizeOne(account, edits, sync, poiId),
    );
  });

  Future<T> _forAccount<T>(UserSession account, Future<T> Function() action) =>
      _session.readAccount((current) async {
        if (!identical(current, account)) {
          throw const ApiFailure.cancelled();
        }
        return action();
      });

  Future<FavoriteEditState> _synchronizeOne(
    UserSession account,
    FavoriteEditsStore edits,
    FavoriteSyncRepository sync,
    String poiId, {
    String? expectedOperationId,
  }) async {
    final state = await _forAccount(
      account,
      () => edits.inspect(account.user.id, poiId),
    );
    final operation = state.pending;
    if (expectedOperationId != null &&
        operation?.operationId != expectedOperationId) {
      throw StateError('La operación pendiente cambió.');
    }
    if (operation == null) {
      return state;
    }
    final receipt = await _forAccount(
      account,
      () => sync.apply(account.token, operation),
    );
    try {
      receipt.verify(operation);
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }
    final rows = FavoriteRecord.validatedList(
      await _forAccount(account, () => _remote.list(account.token)),
    );
    try {
      receipt.verifySnapshot(operation, rows);
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }
    return _forAccount(
      account,
      () => edits.complete(account.user.id, operation, receipt, rows),
    );
  }
}
