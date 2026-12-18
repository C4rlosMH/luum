import 'package:flutter/foundation.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/entities/itinerary_create_link.dart';
import '../../domain/entities/itinerary_create_operation.dart';
import '../../domain/entities/itinerary_create_receipt.dart';
import '../../domain/entities/itinerary_create_status.dart';
import '../../domain/entities/itinerary_draft.dart';
import '../../domain/entities/itinerary_replace_operation.dart';
import '../../domain/entities/itinerary_recovery_reference.dart';

typedef ItineraryRecoveryLoader = Future<ItineraryRecoveryReference?> Function(
  String draftId,
);

typedef ItineraryReplacementActions = ({
  Future<ItineraryReplaceStatus> Function(String draftId) load,
  Future<ItineraryReplaceOperation> Function(
    ItineraryDraft draft,
    Map<String, String> stations,
  )
  prepare,
  Future<ItineraryReplaceReceipt> Function(String operationId) send,
});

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
    this._send, {
    this.replacement,
    this.loadRecovery,
  });

  final ItineraryDraft draft;
  final ItineraryCreationStatusLoader _status;
  final ItineraryStationLoader _stations;
  final ItineraryCreationPreparer _prepare;
  final ItineraryCreationSender _send;
  final ItineraryReplacementActions? replacement;
  final ItineraryRecoveryLoader? loadRecovery;
  ItineraryRecoveryReference? recovered;
  ItineraryCreateStatus? status;
  ItineraryReplaceStatus? replacementStatus;
  bool busy = false;
  bool _disposed = false;
  String? message;
  final _options = <String, List<ItineraryStationChoice>>{};
  final _selected = <String, String>{};

  List<ItineraryStationChoice> options(String poiId) =>
      _options[poiId] ?? const [];
  String? selected(String poiId) => _selected[poiId];

  ItinerarySubmission? get _reference =>
      replacementStatus?.confirmed?.operation ?? status?.confirmed?.submitted;

  bool get hasOrigin => status?.confirmed != null || recovered != null;

  String? get _remoteId => status?.confirmed?.remoteId ?? recovered?.remoteId;

  String? get confirmedVersion =>
      replacementStatus?.confirmed?.receipt.version ??
      status?.confirmed?.version ??
      recovered?.version;

  bool? get hasLocalChanges {
    final reference =
        replacementStatus?.pending ?? _reference ?? status?.pending;
    if (reference != null) return !reference.matchesDraft(draft);
    return recovered == null ? null : !recovered!.matchesDraft(draft);
  }

  bool get canEditReplacement =>
      replacement != null &&
      status != null &&
      hasOrigin &&
      replacementStatus != null &&
      replacementStatus!.pending == null &&
      hasLocalChanges == true;

  bool get _canChoose =>
      status != null &&
      status!.pending == null &&
      (!hasOrigin || canEditReplacement);

  List<DraftPlace> get selectionPlaces {
    if (!_canChoose) return const [];
    final known =
        (_reference?.stops ?? recovered?.stops)
            ?.map((stop) => stop.poiId)
            .toSet() ??
        <String>{};
    return draft.stops.where((place) => !known.contains(place.id)).toList();
  }

  bool get canPrepare =>
      !busy &&
      _canChoose &&
      selectionPlaces.every((place) => _selected.containsKey(place.id));

  void select(String poiId, String stationId) {
    if (_disposed ||
        busy ||
        !_canChoose ||
        !selectionPlaces.any((place) => place.id == poiId) ||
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
        replacementStatus = null;
        recovered = null;
        message = switch (error.kind) {
          ApiFailureKind.connection || ApiFailureKind.timeout => 'No se confirmó el envío. Consulta el estado local antes de reintentar.',
          ApiFailureKind.conflict => 'Conflicto con Aura beh. La operación no se reemplazará automáticamente.',
          _ => 'No se pudo completar la operación. Consulta el estado local.',
        };
      }
    } catch (_) {
      if (!_disposed) {
        status = null;
        replacementStatus = null;
        recovered = null;
        message =
            'No se pudo completar la operación. Consulta el estado local.';
      }
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _loadOptions() async {
    _options.clear();
    _selected.clear();
    for (final place in selectionPlaces) {
      final choices = await _stations(place.id);
      if (_disposed) return;
      _options[place.id] = List.unmodifiable(choices);
    }
  }

  Future<void> load() => _run(() async {
    status = null;
    replacementStatus = null;
    recovered = null;
    _options.clear();
    _selected.clear();
    final current = await _status(draft.id);
    if (_disposed) return;
    final loader = loadRecovery;
    final origin = loader == null ? null : await loader(draft.id);
    if (_disposed) return;
    if (origin != null &&
        (origin.draft.id != draft.id ||
            current.pending != null ||
            current.confirmed != null)) {
      throw StateError('Referencias locales contradictorias.');
    }
    final actions = replacement;
    final updates =
        (current.confirmed != null || origin != null) && actions != null
        ? await actions.load(draft.id)
        : null;
    if (_disposed) return;
    status = current;
    recovered = origin;
    replacementStatus = updates;
    await _loadOptions();
  });

  Future<void> prepare() async {
    if (!canPrepare) return;
    await _run(() async {
      if (canEditReplacement) {
        final operation = await replacement!.prepare(
          draft,
          Map.unmodifiable(_selected),
        );
        if (_disposed) return;
        if (operation.draftId != draft.id ||
            operation.remoteId != _remoteId ||
            operation.version != confirmedVersion ||
            !operation.matchesDraft(draft)) {
          throw const FormatException();
        }
        replacementStatus = (
          pending: operation,
          confirmed: replacementStatus!.confirmed,
        );
        message = 'Actualización guardada. Aún no se ha enviado.';
        return;
      }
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
      final actions = replacement;
      if (actions != null) {
        replacementStatus = await actions.load(draft.id);
        if (_disposed) return;
        await _loadOptions();
      }
      message = 'Creación confirmada y guardada en este dispositivo.';
    });
  }

  Future<void> sendReplacement() async {
    final operation = replacementStatus?.pending;
    final actions = replacement;
    if (operation == null || actions == null) return;
    await _run(() async {
      final receipt = await actions.send(operation.operationId);
      if (_disposed) return;
      receipt.verify(operation);
      replacementStatus = (
        pending: null,
        confirmed: (operation: operation, receipt: receipt),
      );
      await _loadOptions();
      if (_disposed) return;
      message = 'Actualización confirmada y guardada en este dispositivo.';
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
