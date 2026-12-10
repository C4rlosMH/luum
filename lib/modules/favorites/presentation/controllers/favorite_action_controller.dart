import 'package:flutter/foundation.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/entities/favorite_edit_state.dart';

typedef FavoriteEditor = Future<FavoriteEditState> Function(
  String poiId, {
  bool? save,
  required bool refresh,
});

typedef FavoriteSynchronizer = Future<FavoriteEditState> Function(String poiId);

final class FavoriteActionController extends ChangeNotifier {
  FavoriteActionController(this._editor, this._poiId, {this._synchronizer});
  final FavoriteSynchronizer? _synchronizer;
  bool get canSynchronize => _synchronizer != null;
  final FavoriteEditor _editor;
  final String _poiId;
  bool _disposed = false;
  bool busy = false;
  String? message;
  FavoriteEditState? state;

  Future<void> load({bool? save, bool refresh = false}) =>
      _perform(() => _editor(_poiId, save: save, refresh: refresh));

  Future<void> synchronize() async {
    final sync = _synchronizer;
    if (sync != null && state?.pending != null) {
      await _perform(() => sync(_poiId), syncing: true);
    }
  }

  Future<void> _perform(
    Future<FavoriteEditState> Function() action, {
    bool syncing = false,
  }) async {
    if (_disposed || busy) {
      return;
    }
    busy = true;
    message = null;
    notifyListeners();
    try {
      final result = await action();
      if (!_disposed) {
        state = result;
      }
    } on ApiFailure catch (error) {
      if (!_disposed) {
        if (!syncing ||
            error.kind == ApiFailureKind.unauthorized ||
            error.kind == ApiFailureKind.cancelled) {
          state = null;
        }
        message = switch (error.kind) {
          ApiFailureKind.conflict => 'Conflicto de versión. El cambio sigue pendiente; no se sobrescribió el servidor.',
          ApiFailureKind.notFound =>
            'El lugar o guardado ya no está disponible. Cambio pendiente.',
          _ =>
            syncing
                ? 'Sin confirmación de sincronización. Puedes reintentar el mismo cambio.'
                : 'No se pudo consultar el guardado.',
        };
      }
    } catch (_) {
      if (!_disposed) {
        state = null;
        message = 'No se pudo comprobar o guardar el cambio. Consulta la copia local.';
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
    state = null;
    super.dispose();
  }
}
