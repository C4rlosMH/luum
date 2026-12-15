import '../../../core/identity/record_identity.dart';
import '../../../core/network/api_failure.dart';
import '../../users/application/session_service.dart';
import '../domain/entities/itinerary_create_receipt.dart';
import '../domain/repositories/itinerary_create_confirmation.dart';
import '../domain/repositories/itinerary_create_queue.dart';
import '../domain/repositories/itinerary_create_repository.dart';

/// Explicit dispatch of one durable intent. No automatic background sending.
/// With a confirmation store, a valid acknowledgement is persisted before
/// returning. The original draft is never deleted or overwritten.
final class ItineraryCreateDispatcher {
  ItineraryCreateDispatcher(
    this._session,
    this._queue,
    this._remote, {
    this._confirmation,
  });
  final SessionService _session;
  final ItineraryCreateQueue _queue;
  final ItineraryCreateRepository _remote;
  final ItineraryCreateConfirmation? _confirmation;
  bool _busy = false;

  Future<ItineraryCreateReceipt> dispatch(String operationId) async {
    if (!RecordIdentity.validId(operationId)) {
      throw ArgumentError('Identidad de operación no válida.');
    }
    if (_busy) throw StateError('Envío de itinerario en curso.');
    _busy = true;
    try {
      return await _session.readAccount((account) async {
        final matches = (await _queue.list(account.user.id))
            .where((operation) => operation.operationId == operationId)
            .toList();
        if (matches.length != 1) {
          throw StateError('Operación pendiente no encontrada.');
        }
        final operation = matches.single;
        // Recheck the captured session after the asynchronous SQLite read.
        return _session.readAccount((current) async {
          if (!identical(account, current)) {
            throw const ApiFailure.cancelled();
          }
          final receipt = await _remote.apply(current.token, operation);
          try {
            receipt.verify(operation);
          } on FormatException {
            throw const ApiFailure.invalidResponse();
          }
          final confirmation = _confirmation;
          if (confirmation != null) {
            try {
              await _session.readAccount((active) async {
                if (!identical(current, active)) {
                  throw const ApiFailure.cancelled();
                }
                await confirmation.confirm(active.user.id, operation, receipt);
              });
            } on ApiFailure catch (error) {
              if (error.kind == ApiFailureKind.unauthorized) {
                throw const ApiFailure.cancelled();
              }
              rethrow;
            }
          }
          return receipt;
        });
      });
    } finally {
      _busy = false;
    }
  }
}
