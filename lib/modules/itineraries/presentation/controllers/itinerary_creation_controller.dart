import 'package:flutter/foundation.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/entities/itinerary_create_link.dart';
import '../../domain/entities/itinerary_create_operation.dart';
import '../../domain/entities/itinerary_create_receipt.dart';
import '../../domain/entities/itinerary_create_status.dart';
import '../../domain/entities/itinerary_draft.dart';

typedef ItineraryCreationStatusLoader = Future<ItineraryCreateStatus> Function(
  String draftId,
);
typedef ItineraryCreationPreparer = Future<ItineraryCreateOperation> Function(
  ItineraryDraft draft,
  Map<String, String> stations,
);
typedef ItineraryCreationSender = Future<ItineraryCreateReceipt> Function(
  String operationId,
);

/// One explicit creation workflow. Never sends on load or on preparation.
final class ItineraryCreationController extends ChangeNotifier {
  ItineraryCreationController(
    this.draft,
    this._status,
    this._stations,
    this._prepare,
    this._send,
  );

  final ItineraryDraft draft;
  final ItineraryCreationStatusLoader _status;
  final ItineraryStationLoader _stations;
  final ItineraryCreationPreparer _prepare;
  final ItineraryCreationSender _send;
  ItineraryCreateStatus? status;
  bool busy = false;
  bool _disposed = false;
  String? message;
  final _options = <String, List<ItineraryStationChoice>>{};
  final _selected = <String, String>{};

  List<ItineraryStationChoice> options(String poiId) =>
      _options[poiId] ?? const [];
  String? selected(String poiId) => _selected[poiId];

  /// Local comparison only; null means no prepared or confirmed reference.
  bool? get hasLocalChanges {
    final reference = status?.confirmed?.submitted ?? status?.pending;
    return reference == null ? null : !reference.matchesDraft(draft);
  }

  bool get canPrepare =>
      !busy &&
      status != null &&
      status!.pending == null &&
      status!.confirmed == null &&
      _selected.length == draft.stops.length;

  void select(String poiId, String stationId) {
    if (_disposed ||
        busy ||
        status == null ||
        status!.pending != null ||
        status!.confirmed != null ||
        !options(poiId).any((s) => s.id == stationId)) {
      return;
    }
    _selected[poiId] = stationId;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_disposed || busy) return;
    busy = true;
    message = null;
    notifyListeners();
    try {
      await action();
    } on ApiFailure catch (error) {
      if (!_disposed) {
        status = null;
        message = switch (error.kind) {
          ApiFailureKind.connection || ApiFailureKind.timeout => 'No se confirmó el envío. Consulta el estado local antes de reintentar.',
          ApiFailureKind.conflict => 'Conflicto con Aura beh. La operación no se reemplazará automáticamente.',
          _ => 'No se pudo completar la operación. Consulta el estado local.',
        };
      }
    } catch (_) {
      if (!_disposed) {
        status = null;
        message =
            'No se pudo completar la operación. Consulta el estado local.';
      }
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> load() => _run(() async {
    status = null;
    _options.clear();
    _selected.clear();
    final current = await _status(draft.id);
    if (_disposed) return;
    if (current.pending == null && current.confirmed == null) {
      for (final place in draft.stops) {
        final choices = await _stations(place.id);
        if (_disposed) return;
        _options[place.id] = List.unmodifiable(choices);
      }
    }
    status = current;
  });

  Future<void> prepare() async {
    if (!canPrepare) return;
    await _run(() async {
      final operation = await _prepare(draft, Map.unmodifiable(_selected));
      if (_disposed) return;
      if (operation.draftId != draft.id) throw const FormatException();
      status = (pending: operation, confirmed: null);
      message = 'Operación guardada. Aún no se ha enviado.';
    });
  }

  Future<void> send() async {
    final operation = status?.pending;
    if (operation == null) return;
    await _run(() async {
      final receipt = await _send(operation.operationId);
      if (_disposed) return;
      receipt.verify(operation);
      status = (
        pending: null,
        confirmed: ItineraryCreateLink(
          draftId: operation.draftId,
          operationId: operation.operationId,
          remoteId: receipt.id,
          version: receipt.version,
          submitted: operation,
        ),
      );
      message = 'Creación confirmada y guardada en este dispositivo.';
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
