import 'package:flutter/foundation.dart';

import '../../domain/entities/itinerary_detail.dart';

typedef ItineraryDetailLoader = Future<ItineraryDetail> Function(String id);

final class ItineraryDetailController extends ChangeNotifier {
  ItineraryDetailController(this._load, this.id);
  final ItineraryDetailLoader _load;
  final String id;
  bool _disposed = false;
  bool busy = false;
  String? message;
  ItineraryDetail? detail;

  Future<void> load() async {
    if (_disposed || busy) {
      return;
    }
    busy = true;
    message = null;
    detail = null;
    notifyListeners();
    try {
      final result = await _load(id);
      if (!_disposed) {
        if (result.summary.id != id) {
          throw StateError('Detalle incorrecto.');
        }
        detail = result;
      }
    } catch (_) {
      if (!_disposed) {
        message = 'No se pudo consultar el detalle. Requiere conexión.';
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
    detail = null;
    super.dispose();
  }
}
