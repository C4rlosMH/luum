import '../../../../core/identity/record_identity.dart';
import 'itinerary_create_operation.dart';
import 'itinerary_detail.dart';
import 'itinerary_draft.dart';

/// A remote read, not an acknowledgement of a local operation. A recovered
/// reference must never be substituted for an ItineraryCreateLink.
final class ItineraryRecoveryReference {
  ItineraryRecoveryReference._(this.detail, this.draft, this.stops);

  final ItineraryDetail detail;
  final ItineraryDraft draft;
  final List<ItineraryStopSelection> stops;

  String get remoteId => detail.summary.id;
  String get version => detail.summary.version;

  /// Projects only the subset that the current local editor and replace
  /// contract can represent without discarding personal content. The caller
  /// supplies a fresh local UUID and labels from the available catalog.
  /// This method performs no I/O, saves no draft and sends no operation.
  factory ItineraryRecoveryReference.fromDetail({
    required ItineraryDetail detail,
    required String draftId,
    required Map<String, String> placeNames,
  }) {
    final summary = detail.summary;
    if (!RecordIdentity.validId(draftId) || draftId == summary.id) {
      throw const FormatException('Identidad local de recuperación no válida.');
    }
    if (!RecordIdentity.validVersion(
      (BigInt.parse(summary.version) + BigInt.one).toString(),
    )) {
      throw const FormatException('La versión no admite otra actualización.');
    }
    final places = <DraftPlace>[];
    final selections = <ItineraryStopSelection>[];
    final pois = <String>{};
    for (final stop in detail.stops) {
      final poi = stop.poiId;
      if (poi == null ||
          stop.eventId != null ||
          stop.eventDateId != null ||
          stop.visitDate != null ||
          stop.notes != null ||
          !pois.add(poi)) {
        throw const FormatException(
          'El editor local no representa todas las paradas de este itinerario.',
        );
      }
      if (stop.id == draftId || stop.id == summary.id) {
        throw const FormatException('Identidad de parada contradictoria.');
      }
      final name = placeNames[poi];
      if (name == null) {
        throw const FormatException(
          'Lugar no disponible en el catálogo local.',
        );
      }
      places.add(DraftPlace(id: poi, name: name));
      selections.add(
        ItineraryStopSelection(
          poiId: poi,
          stationId: stop.stationId,
          stopId: stop.id,
        ),
      );
    }
    final draft = ItineraryDraft(
      id: draftId,
      name: summary.name,
      startDate: summary.startDate,
      endDate: summary.endDate,
      stops: places,
    );
    // ItineraryDraft normalizes its name. Do not silently rewrite a remote
    // value while recovering it. Display labels are not remote trip content.
    if (draft.name != summary.name) {
      throw const FormatException(
        'Nombre remoto no representable sin cambios.',
      );
    }
    return ItineraryRecoveryReference._(
      detail,
      draft,
      List.unmodifiable(selections),
    );
  }

  /// Local content comparison, independent of display labels and language.
  /// Equality does not establish that the server still has this version.
  bool matchesDraft(ItineraryDraft candidate) {
    if (candidate.id != draft.id ||
        candidate.name != draft.name ||
        candidate.startDate != draft.startDate ||
        candidate.endDate != draft.endDate ||
        candidate.stops.length != stops.length) {
      return false;
    }
    for (var i = 0; i < stops.length; i++) {
      if (candidate.stops[i].id != stops[i].poiId) return false;
    }
    return true;
  }
}
