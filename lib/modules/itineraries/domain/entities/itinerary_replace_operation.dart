import '../../../../core/identity/record_identity.dart';
import 'itinerary_create_link.dart';
import 'itinerary_create_operation.dart';
import 'itinerary_draft.dart';
import 'itinerary_recovery_reference.dart';

/// Immutable replace intent based on an acknowledged submission or remote read,
/// not a claim that the server still has that version. No I/O is performed.
final class ItineraryReplaceOperation extends ItinerarySubmission {
  ItineraryReplaceOperation._({
    required super.operationId,
    required super.draft,
    required super.selections,
    required this.remoteId,
    required this.version,
  }) {
    if (!RecordIdentity.validId(remoteId) ||
        !RecordIdentity.validVersion(version) ||
        !RecordIdentity.validVersion(nextVersion) ||
        remoteId == draftId ||
        remoteId == operationId ||
        stops.any((stop) => stop.stopId == remoteId)) {
      throw const FormatException('Identidad o versión remota no válida.');
    }
  }

  /// Rebuild a persisted submission. The local repository must additionally
  /// verify its identity, base version and retained stops against the reference.
  factory ItineraryReplaceOperation.restore({
    required String operationId,
    required ItineraryDraft draft,
    required Iterable<ItineraryStopSelection> selections,
    required String remoteId,
    required String version,
  }) => ItineraryReplaceOperation._(
    operationId: operationId,
    draft: draft,
    selections: selections,
    remoteId: remoteId,
    version: version,
  );

  final String remoteId, version;

  String get nextVersion => (BigInt.parse(version) + BigInt.one).toString();

  factory ItineraryReplaceOperation.fromCreation({
    required ItineraryCreateLink confirmed,
    required String operationId,
    required ItineraryDraft draft,
    Iterable<ItineraryStopSelection> additions = const [],
  }) => ItineraryReplaceOperation._prepare(
    previousDraftId: confirmed.draftId,
    previousOperationId: confirmed.operationId,
    previousStops: confirmed.submitted.stops,
    unchanged: confirmed.submitted.matchesDraft(draft),
    remoteId: confirmed.remoteId,
    version: confirmed.version,
    operationId: operationId,
    draft: draft,
    additions: additions,
  );

  factory ItineraryReplaceOperation.afterReplacement({
    required ItineraryReplaceOperation previous,
    required ItineraryReplaceReceipt receipt,
    required String operationId,
    required ItineraryDraft draft,
    Iterable<ItineraryStopSelection> additions = const [],
  }) {
    receipt.verify(previous);
    return ItineraryReplaceOperation._prepare(
      previousDraftId: previous.draftId,
      previousOperationId: previous.operationId,
      previousStops: previous.stops,
      unchanged: previous.matchesDraft(draft),
      remoteId: receipt.id,
      version: receipt.version,
      operationId: operationId,
      draft: draft,
      additions: additions,
    );
  }

  /// A recovered detail is not a sync receipt and has no operation UUID.
  factory ItineraryReplaceOperation.fromRecovery({
    required ItineraryRecoveryReference recovered,
    required String operationId,
    required ItineraryDraft draft,
    Iterable<ItineraryStopSelection> additions = const [],
  }) => ItineraryReplaceOperation._prepare(
    previousDraftId: recovered.draft.id,
    previousOperationId: null,
    previousStops: recovered.stops,
    unchanged: recovered.matchesDraft(draft),
    remoteId: recovered.remoteId,
    version: recovered.version,
    operationId: operationId,
    draft: draft,
    additions: additions,
  );

  factory ItineraryReplaceOperation._prepare({
    required String previousDraftId,
    required String? previousOperationId,
    required List<ItineraryStopSelection> previousStops,
    required bool unchanged,
    required String remoteId,
    required String version,
    required String operationId,
    required ItineraryDraft draft,
    required Iterable<ItineraryStopSelection> additions,
  }) {
    final knownIds = previousStops.map((stop) => stop.stopId).toSet();
    if (draft.id != previousDraftId ||
        operationId == previousOperationId ||
        knownIds.contains(operationId) ||
        unchanged) {
      throw const FormatException('Actualización de borrador no válida.');
    }
    final retainedPois = draft.stops.map((place) => place.id).toSet();
    final retained = previousStops
        .where((stop) => retainedPois.contains(stop.poiId))
        .toList();
    // Keep the original station and stop UUID for retained POIs. New POIs
    // require explicit station selection and new stop IDs from the caller.
    final added = additions.toList();
    if (added.any((stop) => knownIds.contains(stop.stopId))) {
      throw const FormatException('No reutilices una parada anterior.');
    }
    return ItineraryReplaceOperation._(
      operationId: operationId,
      draft: draft,
      selections: [...retained, ...added],
      remoteId: remoteId,
      version: version,
    );
  }

  Map<String, Object?> toJson() => {
    'operationId': operationId,
    'action': 'replace',
    'payload': {'id': remoteId, 'version': version, ...tripPayload()},
  };
}

/// Compact acknowledgement, including replay of the original receipt.
/// This does not describe the latest state of the remote itinerary.
final class ItineraryReplaceReceipt {
  ItineraryReplaceReceipt({
    required this.operationId,
    required this.id,
    required this.version,
    required this.replayed,
  }) {
    if (!RecordIdentity.validId(operationId) ||
        !RecordIdentity.validId(id) ||
        !RecordIdentity.validVersion(version) ||
        operationId == id) {
      throw const FormatException('Recibo de actualización no válido.');
    }
  }

  final String operationId, id, version;
  final bool replayed;

  void verify(ItineraryReplaceOperation operation) {
    if (operationId != operation.operationId ||
        id != operation.remoteId ||
        version != operation.nextVersion) {
      throw const FormatException('Recibo de actualización no válido.');
    }
  }
}
