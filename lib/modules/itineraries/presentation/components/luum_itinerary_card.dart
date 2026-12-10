import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/luum_theme.dart';
import '../../domain/entities/itinerary_summary.dart';

class LuumItineraryCard extends StatelessWidget {
  const LuumItineraryCard({super.key, required this.itinerary});
  final ItinerarySummary itinerary;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return LuumSurface(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LuumIcon(LuumGlyph.itinerarios, size: 28, color: p.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itinerary.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${itinerary.startDate ?? 'Inicio sin fecha'} · ${itinerary.endDate ?? 'Fin sin fecha'}',
                  style: TextStyle(color: p.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
