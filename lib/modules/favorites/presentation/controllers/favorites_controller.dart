import 'package:flutter/foundation.dart';

import '../../domain/entities/favorite_record.dart';

typedef FavoritesLoader = Future<List<FavoriteRecord>?> Function({
  required bool refresh,
});

final class FavoritesController extends ChangeNotifier {
  FavoritesController(this._load);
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
      if (!_disposed) {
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

  @override
  void dispose() {
    _disposed = true;
    records = null;
    super.dispose();
  }
}
