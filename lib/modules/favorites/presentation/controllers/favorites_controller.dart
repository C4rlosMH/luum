import 'package:flutter/foundation.dart';

import '../../domain/entities/favorite_record.dart';
import '../../../sync/domain/entities/pending_favorite_operation.dart';

typedef FavoritesLoader = Future<List<FavoriteRecord>?> Function({
  required bool refresh,
});

typedef PendingFavoritesLoader =
    Future<List<PendingFavoriteOperation>> Function();
typedef PendingFavoritesDispatcher = Future<int> Function();

final class FavoritesController extends ChangeNotifier {
  FavoritesController(this._load, {this.loadPending, this.dispatchPending});
  final PendingFavoritesLoader? loadPending;
  final PendingFavoritesDispatcher? dispatchPending;
  bool get canLoadPending => loadPending != null;
  bool get canDispatchPending => dispatchPending != null;
  List<PendingFavoriteOperation>? pending;
  final FavoritesLoader _load;
  bool _disposed = false;
  bool busy = false;
  String? message;
  List<FavoriteRecord>? records;
  bool cached = false;

  Future<void> load({required bool refresh}) async {
    if (_disposed || busy) {
      return;
    }
    busy = true;
    message = null;
    notifyListeners();
    try {
      final result = await _load(refresh: refresh);
      final queue = await loadPending?.call();
      if (!_disposed) {
        pending = queue;
        records = result == null
            ? null
            : List.unmodifiable(result.where((row) => !row.deleted));
        cached = !refresh;
        if (result == null) {
          message = 'Todavía no hay una copia local de tus favoritos.';
        }
      }
    } catch (_) {
      if (!_disposed) {
        pending = null;
        records = null;
        message = 'No se pudo consultar. Puedes intentar leer la copia local.';
      }
    } finally {
      busy = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> processPending() async {
    final dispatch = dispatchPending;
    if (_disposed || busy || dispatch == null) {
      return;
    }
    busy = true;
    message = null;
    notifyListeners();
    try {
      final count = await dispatch();
      if (_disposed) {
        return;
      }
      final result = await _load(refresh: false);
      final queue = await loadPending?.call();
      if (!_disposed) {
        records = result == null
            ? null
            : List.unmodifiable(result.where((row) => !row.deleted));
        pending = queue;
        cached = true;
        message = '$count operaciones confirmadas en este lote.';
      }
    } catch (_) {
      if (!_disposed) {
        // Partial success is possible. Do not keep stale counts or promise rollback.
        records = null;
        pending = null;
        message = 'Lote interrumpido. Consulta la copia local para conocer los cambios restantes.';
      }
    } finally {
      busy = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    pending = null;
    records = null;
    super.dispose();
  }
}
