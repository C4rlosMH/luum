import '../../users/application/session_service.dart';
import '../domain/entities/itinerary_create_operation.dart';
import '../domain/entities/itinerary_create_receipt.dart';
import '../domain/repositories/itinerary_create_confirmation.dart';
import '../domain/repositories/itinerary_create_queue.dart';
import '../domain/repositories/itinerary_create_repository.dart';
import 'itinerary_submission_dispatcher.dart';

/// Explicit dispatch of one durable create intent, without background sending.
final class ItineraryCreateDispatcher {
  ItineraryCreateDispatcher(
    SessionService session,
    this._queue,
    this._remote, {
    this._confirmation,
  }) : _dispatcher = ItinerarySubmissionDispatcher(session);
  final ItinerarySubmissionDispatcher _dispatcher;
  final ItineraryCreateQueue _queue;
  final ItineraryCreateRepository _remote;
  final ItineraryCreateConfirmation? _confirmation;

  Future<ItineraryCreateReceipt> dispatch(String operationId) {
    final confirmation = _confirmation;
    return _dispatcher
        .dispatch<ItineraryCreateOperation, ItineraryCreateReceipt>(
          operationId,
          list: _queue.list,
          apply: _remote.apply,
          verify: (receipt, operation) => receipt.verify(operation),
          confirm: confirmation == null
              ? null
              : (account, operation, receipt) async {
                  await confirmation.confirm(account, operation, receipt);
                },
        );
  }
}
