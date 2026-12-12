import 'package:flutter/foundation.dart';

import '../../application/catalog_exploration_coordinator.dart'
    show CatalogAccessBusy;
import '../../domain/entities/offline_catalog_status.dart';

typedef OfflineStatusLoader = Future<OfflineCatalogStatus?> Function();

final class OfflineStatusController extends ChangeNotifier {
  OfflineStatusController(this._load);
  final OfflineStatusLoader _load;
  bool _disposed = false;
  bool _busy = false;
  bool _checked = false;
  OfflineCatalogStatus? _status;
  String? _error;

  bool get busy => _busy;
  bool get checked => _checked;
  OfflineCatalogStatus? get status => _status;
  String? get error => _error;

  Future<void> check() async {
    if (_disposed || _busy) {
      return;
    }
    _busy = true;
    _checked = false;
    _status = null;
    _error = null;
    notifyListeners();
    try {
      final result = await _load();
      if (!_disposed) {
        _status = result;
        _checked = true;
      }
    } catch (error) {
      if (!_disposed) {
        _error = error is CatalogAccessBusy
            ? 'El catálogo está ocupado. Intenta de nuevo.'
            : 'No se pudo comprobar el contenido local. Intenta de nuevo.';
      }
    } finally {
      _busy = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
