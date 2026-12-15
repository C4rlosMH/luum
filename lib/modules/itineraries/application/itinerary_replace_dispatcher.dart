import '../../users/application/session_service.dart';
import '../domain/entities/itinerary_replace_operation.dart';
import '../domain/repositories/itinerary_replace_repository.dart';
import '../domain/repositories/itinerary_replace_store.dart';
import 'itinerary_submission_dispatcher.dart';

/// Explicit dispatch of a persisted replacement. Confirmation is mandatory.
final class ItineraryReplaceDispatcher {
  ItineraryReplaceDispatcher(SessionService session, this._store, this._remote)
    : _dispatcher = ItinerarySubmissionDispatcher(session);
  final ItinerarySubmissionDispatcher _dispatcher;
  final ItineraryReplaceStore _store;
  final ItineraryReplaceRepository _remote;

  Future<ItineraryReplaceReceipt> dispatch(String operationId) =>
      _dispatcher.dispatch<ItineraryReplaceOperation, ItineraryReplaceReceipt>(
        operationId,
        list: _store.list,
        apply: _remote.apply,
        verify: (receipt, operation) => receipt.verify(operation),
        confirm: (account, operation, receipt) async {
          await _store.confirm(account, operation, receipt);
        },
      );
}
