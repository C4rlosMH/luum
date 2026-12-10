import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/luum_theme.dart';
import '../models/exploration_view_data.dart';
import 'luum_image_placeholder.dart';

class LuumPlaceCard extends StatelessWidget {
  const LuumPlaceCard({
    super.key,
    required this.place,
    required this.featured,
    required this.onOpen,
  });
  final PlaceCardData place;
  final bool featured;
  final ValueChanged<String> onOpen;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          place.contextLabel,
          style: TextStyle(
            fontSize: 11,
            color: p.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        LuumSectionHeading(place.name, size: featured ? 23 : 18),
        const SizedBox(height: 4),
        Text(
          'Acceso: ${place.access}',
          style: TextStyle(color: p.onSurfaceVariant),
        ),
        LuumAction(
          label: 'Consultar ficha de ${place.name}',
          onTap: () => onOpen(place.id),
          child: Text(
            'Consultar ficha →',
            style: TextStyle(color: p.primary, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
    return LuumSurface(
      child: featured
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LuumImagePlaceholder(height: 170),
                const SizedBox(height: 12),
                info,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 94,
                  child: LuumImagePlaceholder(height: 100),
                ),
                const SizedBox(width: 12),
                Expanded(child: info),
              ],
            ),
    );
  }
}
