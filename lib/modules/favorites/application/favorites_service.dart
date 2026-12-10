import 'dart:async';

import '../../users/application/session_service.dart';
import '../domain/entities/favorite_record.dart';
import '../domain/repositories/favorites_repository.dart';
import '../domain/repositories/favorites_cache.dart';

/// Local cache is not a pending mutation queue. A failed refresh never replaces it.
final class FavoritesService {
  FavoritesService(this._session, this._remote, this._store);
  final SessionService _session;
  final FavoritesRepository _remote;
  final FavoritesCache _store;
  Completer<void>? _operation;
  Future<void> get drained => _operation?.future ?? Future<void>.value();

  Future<List<FavoriteRecord>?> load({required bool refresh}) async {
    if (_operation != null) {
      throw StateError('Consulta de favoritos en curso.');
    }
    final operation = Completer<void>();
    _operation = operation;
    try {
      return await _session.readAccount<List<FavoriteRecord>?>((account) async {
        final id = account.user.id;
        if (!refresh) {
          return _store.read(id);
        }
        final records = FavoriteRecord.validatedList(
          await _remote.list(account.token),
        );
        // Recheck after network wait; never write to a different account.
        await _session.readAccount<void>((current) async {
          if (!identical(current, account)) {
            throw StateError('La sesión cambió.');
          }
          await _store.replace(id, records);
        });
        return records;
      });
    } finally {
      _operation = null;
      operation.complete();
    }
  }
}
