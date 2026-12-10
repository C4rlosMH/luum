import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/luum_theme.dart';
import '../../domain/entities/itinerary_detail.dart';

class LuumItineraryStopCard extends StatelessWidget {
  const LuumItineraryStopCard({
    super.key,
    required this.stop,
    required this.position,
  });
  final ItineraryStop stop;
  final int position;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return LuumSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Parada $position',
            style: TextStyle(color: p.primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(stop.visitDate ?? 'Fecha por definir'),
          Text(
            'Referencia de estación: ${stop.stationId}',
            style: TextStyle(color: p.onSurfaceVariant),
          ),
          if (stop.poiId != null) Text('Referencia cultural: ${stop.poiId}'),
          if (stop.eventId != null)
            Text('Referencia de evento: ${stop.eventId}'),
          if (stop.eventDateId != null)
            Text('Referencia de fecha de evento: ${stop.eventDateId}'),
          if (stop.notes != null && stop.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(stop.notes!),
          ],
        ],
      ),
    );
  }
}
