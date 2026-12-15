import '../../../../core/identity/record_identity.dart';
import 'itinerary_create_operation.dart';

/// A create acknowledgement, not an authoritative itinerary snapshot.
/// Replays return the original receipt even if the itinerary changed later.
final class ItineraryCreateReceipt {
  ItineraryCreateReceipt({
    required this.operationId,
    required this.id,
    required this.version,
    required this.replayed,
  }) {
    if (!RecordIdentity.validId(operationId) ||
        !RecordIdentity.validId(id) ||
        version != '1') {
      throw const FormatException('Recibo de itinerario no válido.');
    }
  }

  final String operationId, id, version;
  final bool replayed;

  void verify(ItineraryCreateOperation operation) {
    if (operationId != operation.operationId ||
        id == operation.draftId ||
        id == operationId ||
        operation.stops.any((stop) => stop.stopId == id)) {
      throw const FormatException('Recibo de itinerario no válido.');
    }
  }
}
