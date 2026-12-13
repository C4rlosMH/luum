import 'dart:async';

import '../../../core/network/api_failure.dart';
import '../../users/application/session_service.dart';
import '../../../core/identity/record_identity.dart';
import '../domain/entities/itinerary_detail.dart';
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
  });
  final SessionService _session;
  final ItineraryRepository _remote;
  final ItineraryCache _cache;
  final ItineraryDetailRepository? _details;
  final ItineraryDraftStore? _drafts;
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
