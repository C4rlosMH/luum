import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/luum_theme.dart';
import '../../../../core/design/luum_tokens.dart';
import '../models/exploration_view_data.dart';
import 'luum_place_media.dart';

/// The open-card action and optional favorite action are siblings.
class LuumPlaceCard extends StatelessWidget {
  const LuumPlaceCard({
    super.key,
    required this.place,
    required this.featured,
    required this.onOpen,
    this.favoriteAction,
  });
  final PlaceCardData place;
  final bool featured;
  final ValueChanged<String> onOpen;
  final Widget? favoriteAction;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Stack on narrow layouts or when system text scaling needs more room.
        final stacked =
            featured ||
            constraints.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;
        final image = stacked
            ? place.cover ?? place.thumbnail
            : place.thumbnail ?? place.cover;
        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              place.contextLabel,
              style: TextStyle(
                fontSize: 11,
                color: p.primary,
                fontWeight: FontWeight.w600,
                letterSpacing: .2,
              ),
            ),
            const SizedBox(height: 4),
            LuumSectionHeading(place.name, size: featured ? 23 : 18),
            const SizedBox(height: 6),
            Text(
              'Acceso: ${place.access}',
              style: TextStyle(color: p.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              'Consultar ficha →',
              style: TextStyle(
                color: p.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
        final attribution = image == null
            ? ''
            : '. ${image.attribution} · ${image.license}';
        final content = stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LuumPlaceMedia(image: image, height: featured ? 184 : 140),
                  const SizedBox(height: LuumSpacing.sm),
                  info,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 96,
                    child: LuumPlaceMedia(
                      image: image,
                      height: 92,
                      maxDecodeWidth: 320,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: info),
                ],
              );
        final open = LuumAction(
          label:
              'Consultar ficha de ${place.name}. ${place.contextLabel}. Acceso: ${place.access}$attribution',
          radius: 18,
          onTap: () => onOpen(place.id),
          child: SizedBox(
            width: double.infinity,
            child: favoriteAction == null
                ? LuumSurface(child: content)
                : content,
          ),
        );
        if (favoriteAction == null) {
          return open;
        }
        return LuumSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              open,
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: favoriteAction!,
              ),
            ],
          ),
        );
      },
    );
  }
}
