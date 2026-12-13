import 'package:flutter/foundation.dart';

import '../../domain/entities/itinerary_summary.dart';
import '../../domain/entities/itinerary_draft.dart';

typedef ItineraryDraftLoader = Future<List<ItineraryDraft>> Function();
typedef ItineraryDraftSaver = Future<List<ItineraryDraft>> Function(
  String? id, {
  required String name,
  String? startDate,
  String? endDate,
  required List<DraftPlace> stops,
});

typedef ItineraryLoader = Future<List<ItinerarySummary>?> Function({
  required bool refresh,
});

final class ItineraryListController extends ChangeNotifier {
  ItineraryListController(this._load, {this._loadDrafts, this._saveDraft});
  final ItineraryDraftLoader? _loadDrafts;
  final ItineraryDraftSaver? _saveDraft;
  List<ItineraryDraft>? drafts;
  String? draftMessage;
  void clearDraftMessage() {
    draftMessage = null;
  }

  bool get canEdit => _loadDrafts != null && _saveDraft != null;
  final ItineraryLoader _load;
  bool _disposed = false;
  bool busy = false;
  bool cached = true;
  String? message;
  List<ItinerarySummary>? rows;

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
        rows = result == null ? null : List.unmodifiable(result);
        cached = !refresh;
        if (result == null) {
          message = 'Todavía no hay una copia local.';
        }
      }
    } catch (_) {
      if (!_disposed) {
        cached = true;
        message = 'No se pudo consultar. Puedes leer la copia local.';
      }
    } finally {
      if (!_disposed && _loadDrafts != null) {
        try {
          final result = await _loadDrafts();
          if (!_disposed) {
            drafts = List.unmodifiable(result);
            draftMessage = null;
          }
        } catch (_) {
          if (!_disposed) {
            draftMessage = 'No se pudieron consultar los borradores.';
          }
        }
      }
      busy = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<bool> saveDraft(
    String? id, {
    required String name,
    String? startDate,
    String? endDate,
    List<DraftPlace> stops = const [],
  }) async {
    final save = _saveDraft;
    if (_disposed || busy || save == null) {
      return false;
    }
    busy = true;
    draftMessage = null;
    notifyListeners();
    try {
      final result = await save(
        id,
        name: name,
        startDate: startDate,
        endDate: endDate,
        stops: stops,
      );
      if (_disposed) {
        return false;
      }
      drafts = List.unmodifiable(result);
      return true;
    } on FormatException {
      if (!_disposed) {
        draftMessage = 'Revisa el nombre, las fechas y las paradas.';
      }
      return false;
    } catch (_) {
      if (!_disposed) {
        draftMessage = 'No se pudo guardar el borrador local.';
      }
      return false;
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
    rows = null;
    drafts = null;
    draftMessage = null;
    super.dispose();
  }
}
