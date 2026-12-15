import '../../../core/identity/record_identity.dart';
import '../../../core/network/api_failure.dart';
import '../../users/application/session_service.dart';
import '../domain/entities/itinerary_create_operation.dart';

/// Shared dispatch lifecycle for durable itinerary submissions.
/// No network call before reading the exact account-bound pending operation.
final class ItinerarySubmissionDispatcher {
  ItinerarySubmissionDispatcher(this._session);
  final SessionService _session;
  bool _busy = false;

  Future<R> dispatch<O extends ItinerarySubmission, R>(
    String operationId, {
    required Future<List<O>> Function(String) list,
    required Future<R> Function(String, O) apply,
    required void Function(R, O) verify,
    Future<void> Function(String, O, R)? confirm,
  }) async {
    if (!RecordIdentity.validId(operationId)) {
      throw ArgumentError('Identidad de operación no válida.');
    }
    if (_busy) throw StateError('Envío de itinerario en curso.');
    _busy = true;
    try {
      return await _session.readAccount((account) async {
        final matches = (await list(account.user.id))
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
          final receipt = await apply(current.token, operation);
          try {
            verify(receipt, operation);
          } on FormatException {
            throw const ApiFailure.invalidResponse();
          }
          final confirmation = confirm;
          if (confirmation != null) {
            try {
              await _session.readAccount((active) async {
                if (!identical(current, active)) {
                  throw const ApiFailure.cancelled();
                }
                await confirmation(active.user.id, operation, receipt);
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
