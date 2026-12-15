import 'dart:async';

import '../../../core/network/api_failure.dart';
import '../../users/application/session_service.dart';
import '../../../core/identity/record_identity.dart';
import '../domain/entities/itinerary_detail.dart';
import '../domain/entities/itinerary_create_operation.dart';
import '../domain/entities/itinerary_create_receipt.dart';
import '../domain/entities/itinerary_create_status.dart';
import '../domain/repositories/itinerary_create_queue.dart';
import '../domain/repositories/itinerary_create_confirmation.dart';
import 'itinerary_create_dispatcher.dart';
import '../domain/entities/itinerary_draft.dart';
import '../domain/repositories/itinerary_draft_store.dart';
import '../domain/repositories/itinerary_detail_repository.dart';
import '../domain/entities/itinerary_summary.dart';
import '../domain/repositories/itinerary_repository.dart';

final class ItineraryService {
  ItineraryService(
    this._session,
    this._remote,
    this._cache, {
    this._details,
    this._drafts,
    this._createQueue,
    this._createConfirmation,
    this._createDispatcher,
    this._stationOptions,
  });
  final SessionService _session;
  final ItineraryRepository _remote;
  final ItineraryCache _cache;
  final ItineraryDetailRepository? _details;
  final ItineraryDraftStore? _drafts;
  final ItineraryCreateQueue? _createQueue;
  final ItineraryCreateConfirmation? _createConfirmation;
  final ItineraryCreateDispatcher? _createDispatcher;
  final ItineraryStationLoader? _stationOptions;
  Completer<void>? _operation;
  Future<void> get drained => _operation?.future ?? Future<void>.value();

  Future<T> _run<T>(Future<T> Function() action) async {
    if (_operation != null) {
      throw StateError('Consulta de itinerarios en curso.');
    }
    final operation = Completer<void>();
    _operation = operation;
    try {
      return await action();
    } finally {
      _operation = null;
      operation.complete();
    }
  }

  Future<List<ItinerarySummary>?> load({required bool refresh}) =>
      _run(() async {
        return _session.readAccount<List<ItinerarySummary>?>((account) async {
          if (!refresh) {
            return _cache.read(account.user.id);
          }
          final rows = ItinerarySummary.validatedList(
            await _remote.list(account.token),
          );
          await _session.readAccount<void>((current) async {
            if (!identical(current, account)) {
              throw const ApiFailure.cancelled();
            }
            await _cache.replace(account.user.id, rows);
          });
          return rows;
        });
      });

  Future<ItineraryDetail> detail(String id) => _run(() async {
    final repository = _details;
    if (repository == null || !RecordIdentity.validId(id)) {
      throw StateError('Detalle no disponible.');
    }
    return _session.readAccount<ItineraryDetail>((account) async {
      final result = await repository.detail(account.token, id);
      if (result.summary.id != id) {
        throw const ApiFailure.invalidResponse();
      }
      return result;
    });
  });
  Future<List<ItineraryDraft>> listDrafts() => _run(() async {
    final store = _drafts;
    if (store == null) {
      throw StateError('Borradores no disponibles.');
    }
    return _session.readAccount((account) => store.list(account.user.id));
  });

  Future<ItineraryCreateStatus> creationStatus(String draftId) =>
      _run(() async {
        final queue = _createQueue;
        final confirmation = _createConfirmation;
        if (queue == null ||
            confirmation == null ||
            !RecordIdentity.validId(draftId)) {
          throw StateError('Estado de creación no disponible.');
        }
        return _session.readAccount((account) async {
          final matches = (await queue.list(account.user.id))
              .where((row) => row.draftId == draftId)
              .toList();
          if (matches.length > 1) throw StateError('Operaciones duplicadas.');
          final pending = matches.isEmpty ? null : matches.single;
          final confirmed = await confirmation.find(account.user.id, draftId);
          if (pending != null && confirmed != null) {
            throw StateError('Estado local de creación contradictorio.');
          }
          return (pending: pending, confirmed: confirmed);
        });
      });

  /// Persist a user-selected snapshot. Never sends a network request here.
  Future<ItineraryCreateOperation> prepareCreation(
    ItineraryDraft draft,
    Map<String, String> selectedStations,
  ) => _run(() async {
    final queue = _createQueue;
    final options = _stationOptions;
    if (queue == null || options == null) {
      throw StateError('Preparación no disponible.');
    }
    final selected = Map<String, String>.unmodifiable(selectedStations);
    return _session.readAccount((account) async {
      if (selected.length != draft.stops.length) {
        throw const FormatException('Selecciona una estación por parada.');
      }
      final selections = <ItineraryStopSelection>[];
      for (final place in draft.stops) {
        final station = selected[place.id];
        if (station == null ||
            !(await options(place.id)).any((s) => s.id == station)) {
          throw const FormatException(
            'Estación no asociada en el catálogo activo.',
          );
        }
        selections.add(
          ItineraryStopSelection(
            poiId: place.id,
            stationId: station,
            stopId: RecordIdentity.newId(),
          ),
        );
      }
      final operation = ItineraryCreateOperation(
        operationId: RecordIdentity.newId(),
        draft: draft,
        selections: selections,
      );
      return _session.readAccount((current) async {
        if (!identical(current, account)) throw const ApiFailure.cancelled();
        return queue.stage(account.user.id, operation);
      });
    });
  });

  Future<ItineraryCreateReceipt> sendCreation(String operationId) =>
      _run(() async {
        final dispatcher = _createDispatcher;
        if (dispatcher == null) throw StateError('Envío no disponible.');
        return dispatcher.dispatch(operationId);
      });

  Future<List<ItineraryDraft>> saveDraft(
    String? id, {
    required String name,
    String? startDate,
    String? endDate,
    List<DraftPlace> stops = const [],
  }) => _run(() async {
    final store = _drafts;
    if (store == null) {
      throw StateError('Borradores no disponibles.');
    }
    return _session.readAccount(
      (account) => store.save(
        account.user.id,
        ItineraryDraft(
          id: id ?? RecordIdentity.newId(),
          name: name,
          startDate: startDate,
          endDate: endDate,
          stops: stops,
        ),
        create: id == null,
      ),
    );
  });
}
