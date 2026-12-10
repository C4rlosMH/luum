import 'package:flutter/foundation.dart';

import '../../domain/entities/favorite_edit_state.dart';
import '../../domain/entities/favorite_inventory.dart';
import 'favorite_action_controller.dart';

typedef FavoriteInventoryLoader = Future<FavoriteInventory> Function({
  required bool refresh,
});

/// One controller for all cards; only one private operation at a time.
final class FavoriteCardsController extends ChangeNotifier {
  FavoriteCardsController(this._load, this._edit, {this.synchronize});
  final FavoriteInventoryLoader _load;
  final FavoriteEditor _edit;
  final FavoriteSynchronizer? synchronize;
  FavoriteInventory? _inventory;
  bool _disposed = false;
  bool busy = false;
  String? error;

  FavoriteEditState? stateFor(String id) => _inventory?.forPlace(id);

  Future<void> load({bool refresh = false}) => _run(() async {
    final result = await _load(refresh: refresh);
    if (!_disposed) {
      _inventory = result;
    }
  });

  Future<void> activate(String id) async {
    if (_disposed || busy) {
      return;
    }
    final state = stateFor(id);
    if (state == null || !state.hasSnapshot) {
      await load(refresh: state != null);
      return;
    }
    final sync = synchronize;
    if (state.pending != null && sync == null) {
      return;
    }
    await _run(() async {
      // After a mutation reload the whole local projection: sync can replace
      // the confirmed snapshot for other targets, not just this card.
      if (state.pending != null) {
        await sync!(id);
      } else {
        await _edit(id, save: !state.saved, refresh: false);
      }
      if (_disposed) {
        return;
      }
      // Do not retain stale confirmed states if the following read fails.
      _inventory = null;
      final result = await _load(refresh: false);
      if (!_disposed) {
        _inventory = result;
      }
    });
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_disposed || busy) {
      return;
    }
    busy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (_) {
      if (!_disposed) {
        _inventory = null;
        error = 'No se pudo comprobar el guardado. Consulta de nuevo la copia local.';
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
    _inventory = null;
    super.dispose();
  }
}
