import 'dart:async';

import '../../../core/network/api_failure.dart';
import '../../users/application/session_service.dart';
import '../../../core/identity/record_identity.dart';
import '../domain/entities/itinerary_detail.dart';
import '../domain/entities/itinerary_recovery_reference.dart';
import '../domain/repositories/itinerary_recovery_store.dart';
import '../domain/entities/itinerary_create_operation.dart';
import '../domain/entities/itinerary_create_receipt.dart';
import '../domain/entities/itinerary_create_status.dart';
import '../domain/repositories/itinerary_create_queue.dart';
import '../domain/repositories/itinerary_create_confirmation.dart';
import 'itinerary_create_dispatcher.dart';
import 'itinerary_replace_dispatcher.dart';
import '../domain/entities/itinerary_replace_operation.dart';
import '../domain/repositories/itinerary_replace_store.dart';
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
    this._replaceStore,
    this._replaceDispatcher,
    this._recoveryStore,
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
  final ItineraryReplaceStore? _replaceStore;
  final ItineraryReplaceDispatcher? _replaceDispatcher;
  final ItineraryRecoveryStore? _recoveryStore;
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

  /// Fresh authenticated remote read, followed by atomic local import.
  /// Labels are supplied by the active local catalog; no sync write here.
  Future<ItineraryRecoveryResult> recoverItinerary(
    String remoteId,
    Map<String, String> placeNames,
  ) => _run(() async {
    final repository = _details;
    final store = _recoveryStore;
    if (repository == null ||
        store == null ||
        !RecordIdentity.validId(remoteId)) {
      throw StateError('Recuperación no disponible.');
    }
    final names = Map<String, String>.unmodifiable(placeNames);
    return _session.readAccount((account) async {
      final detail = await repository.detail(account.token, remoteId);
      if (detail.summary.id != remoteId) {
        throw const ApiFailure.invalidResponse();
      }
      final reference = ItineraryRecoveryReference.fromDetail(
        detail: detail,
        draftId: RecordIdentity.newId(),
        placeNames: names,
      );
      return _session.readAccount((current) async {
        if (!identical(current, account)) {
          throw const ApiFailure.cancelled();
        }
        return store.recover(account.user.id, reference);
      });
    });
  });

  /// Local read only. The original recovered reference is not a receipt.
  Future<ItineraryRecoveryReference?> recoveryReference(String draftId) =>
      _run(() async {
        final store = _recoveryStore;
        if (store == null || !RecordIdentity.validId(draftId)) {
          throw StateError('Referencia recuperada no disponible.');
        }
        return _session.readAccount(
          (account) => store.find(account.user.id, draftId),
        );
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
      final recovery = _recoveryStore;
      if (recovery != null &&
          await recovery.find(account.user.id, draft.id) != null) {
        throw StateError(
          'El itinerario recuperado no admite una nueva creación.',
        );
      }
      final selections = await _selectStops(draft.stops, selected, options);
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

  static Future<List<ItineraryStopSelection>> _selectStops(
    Iterable<DraftPlace> places,
    Map<String, String> selected,
    ItineraryStationLoader options,
  ) async {
    if (selected.length != places.length) {
      throw const FormatException('Selecciona una estación por parada nueva.');
    }
    final selections = <ItineraryStopSelection>[];
    for (final place in places) {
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
    return selections;
  }

  Future<ItineraryReplaceStatus> replacementStatus(String draftId) =>
      _run(() async {
        final store = _replaceStore;
        if (store == null || !RecordIdentity.validId(draftId)) {
          throw StateError('Estado de actualización no disponible.');
        }
        return _session.readAccount((account) async {
          final matches = (await store.list(account.user.id))
              .where((row) => row.draftId == draftId)
              .toList();
          if (matches.length > 1) {
            throw StateError('Actualizaciones duplicadas.');
          }
          return (
            pending: matches.isEmpty ? null : matches.single,
            confirmed: await store.find(account.user.id, draftId),
          );
        });
      });

  /// Prepare locally, keeping the IDs and stations of retained stops.
  Future<ItineraryReplaceOperation> prepareReplacement(
    ItineraryDraft draft,
    Map<String, String> selectedStations,
  ) => _run(() async {
    final store = _replaceStore;
    final confirmation = _createConfirmation;
    final options = _stationOptions;
    if (store == null || confirmation == null || options == null) {
      throw StateError('Preparación de actualización no disponible.');
    }
    final selected = Map<String, String>.unmodifiable(selectedStations);
    return _session.readAccount((account) async {
      final creation = await confirmation.find(account.user.id, draft.id);
      final recovery = _recoveryStore;
      final recovered = recovery == null
          ? null
          : await recovery.find(account.user.id, draft.id);
      if ((creation == null) == (recovered == null)) {
        throw StateError('Se requiere exactamente una referencia de origen.');
      }
      final latest = await store.find(account.user.id, draft.id);
      final stops =
          latest?.operation.stops ??
          creation?.submitted.stops ??
          recovered!.stops;
      final known = stops.map((stop) => stop.poiId).toSet();
      final additions = await _selectStops(
        draft.stops.where((place) => !known.contains(place.id)),
        selected,
        options,
      );
      final operationId = RecordIdentity.newId();
      final operation = latest != null
          ? ItineraryReplaceOperation.afterReplacement(
              previous: latest.operation,
              receipt: latest.receipt,
              operationId: operationId,
              draft: draft,
              additions: additions,
            )
          : creation != null
          ? ItineraryReplaceOperation.fromCreation(
              confirmed: creation,
              operationId: operationId,
              draft: draft,
              additions: additions,
            )
          : ItineraryReplaceOperation.fromRecovery(
              recovered: recovered!,
              operationId: operationId,
              draft: draft,
              additions: additions,
            );
      return _session.readAccount((current) async {
        if (!identical(current, account)) {
          throw const ApiFailure.cancelled();
        }
        return store.stage(account.user.id, operation);
      });
    });
  });

  Future<ItineraryReplaceReceipt> sendReplacement(String operationId) =>
      _run(() async {
        final dispatcher = _replaceDispatcher;
        if (dispatcher == null) {
          throw StateError('Envío de actualización no disponible.');
        }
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
