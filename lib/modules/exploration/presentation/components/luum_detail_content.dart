import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/luum_theme.dart';
import '../models/exploration_view_data.dart';
import 'luum_place_media.dart';

class LuumDetailContent extends StatelessWidget {
  const LuumDetailContent({
    super.key,
    required this.detail,
    required this.onBack,
  });
  final DetailViewData detail;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LuumAction(
          label: 'Volver a Inicio',
          onTap: onBack,
          child: Text('← Volver a Inicio', style: TextStyle(color: p.primary)),
        ),
        LuumSectionHeading(detail.name),
        Text(detail.territory),
        const SizedBox(height: 12),
        LuumPlaceMedia(image: detail.image, height: 200),
        const SizedBox(height: 16),
        Text('Acceso: ${detail.access}'),
        const SizedBox(height: 16),
        if (detail.description case final description?) ...[
          const LuumSectionHeading('Descripción', size: 19),
          if (detail.translationLanguage == 'en') const Text('English'),
          Text(description),
          const SizedBox(height: 16),
        ] else ...[
          const Text('Descripción cultural aún no disponible.'),
          const SizedBox(height: 16),
        ],
        if (detail.relevance case final relevance?) ...[
          const LuumSectionHeading('Relevancia cultural', size: 19),
          Text(relevance),
          const SizedBox(height: 16),
        ],
        if (detail.recommendations case final recommendations?) ...[
          const LuumSectionHeading('Recomendaciones', size: 19),
          Text(recommendations),
          const SizedBox(height: 16),
        ],
        if (detail.visitInfo case final visitInfo?) ...[
          const LuumSectionHeading('Información de visita', size: 19),
          Text(visitInfo),
          const SizedBox(height: 16),
        ],
        const LuumSectionHeading('Fuentes', size: 19),
        for (final source in detail.sources) Text(source),
        const SizedBox(height: 16),
        const LuumSectionHeading('Distancias geodésicas', size: 19),
        for (final distance in detail.distances) Text(distance),
        const Text('No equivale a un recorrido ni recomienda un acceso.'),
        const SizedBox(height: 16),
        const LuumSectionHeading('Atribuciones', size: 19),
        for (final attribution in detail.attributions) Text(attribution),
      ],
    );
  }
}
