import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_detail.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_detail_repository.dart';
import 'package:luum/modules/itineraries/domain/repositories/itinerary_repository.dart';

/// Synthetic only, never used by production.
final class DemoItineraryRepository
    implements ItineraryRepository, ItineraryDetailRepository {
  @override
  Future<List<ItinerarySummary>> list(String bearer) async => [
    ItinerarySummary(
      id: '00000000-0000-4000-8000-000000000080',
      name: 'Viaje de demostración',
      startDate: null,
      endDate: null,
      version: '1',
    ),
  ];

  @override
  Future<ItineraryDetail> detail(String bearer, String id) async {
    final summary = (await list(bearer)).single;
    if (summary.id != id) {
      throw ArgumentError('Itinerario de prueba no encontrado.');
    }
    return ItineraryDetail(
      summary: summary,
      stops: [
        ItineraryStop(
          id: '00000000-0000-4000-8000-000000000081',
          stationId: '00000000-0000-4000-8000-000000000082',
          poiId: null,
          eventId: null,
          eventDateId: null,
          visitDate: null,
          notes: 'Parada sintética de demostración',
          version: '1',
        ),
      ],
    );
  }
}
