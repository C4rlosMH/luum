import '../../../../core/identity/record_identity.dart';

/// The confirmed identity of a create operation, not a current server version.
final class ItineraryCreateLink {
  ItineraryCreateLink({
    required this.draftId,
    required this.operationId,
    required this.remoteId,
    required this.version,
  }) {
    if (![draftId, operationId, remoteId].every(RecordIdentity.validId) ||
        {draftId, operationId, remoteId}.length != 3 ||
        version != '1') {
      throw const FormatException('Vínculo de creación no válido.');
    }
  }

  final String draftId, operationId, remoteId, version;
}
