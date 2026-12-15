import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/luum_theme.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';

/// Read-only context for a settled viewport; no database, routing or camera.
/// Counts refer to the loaded page, not the entire territory.
class LuumMapContextPanel extends StatelessWidget {
  const LuumMapContextPanel({super.key, required this.viewport});

  final CatalogViewport? viewport;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    final data = viewport;
    final sections = data?.section.items ?? const [];
    final section = sections.length == 1 ? sections.single : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data == null)
              const Text('No se ha calculado un territorio visible.')
            else ...[
              Text(
                section == null
                    ? (sections.isEmpty
                          ? 'Tramo no disponible'
                          : '${sections.length} tramos publicados')
                    : '${section.code} · ${section.name}',
                style: TextStyle(color: p.primary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'Instantánea ${data.places.version} · página cargada',
                style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Text(
                'Lugares (${data.places.places.length})',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (data.places.places.isEmpty)
                const Text('Sin lugares en esta página.'),
              for (final place in data.places.places.take(5))
                _item(LuumGlyph.cultura, place.name, p.primary),
              if (data.places.places.length > 5)
                const Text('Se muestran los primeros 5 lugares.'),
              const SizedBox(height: 12),
              Text(
                'Estaciones de referencia (${data.stations.items.length})',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (data.stations.items.isEmpty)
                const Text('Sin estaciones en esta página.'),
              for (final station in data.stations.items.take(5))
                _item(LuumGlyph.estacion, station.name, p.primary),
              if (data.stations.items.length > 5)
                const Text('Se muestran las primeras 5 estaciones.'),
              const SizedBox(height: 8),
              Text(
                sections.isEmpty
                    ? 'Sin geometría publicada.'
                    : 'Geometría publicada disponible.',
                style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                'Referencias cartográficas, no indicaciones de acceso ni recorridos.',
                style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _item(LuumGlyph glyph, String name, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        LuumIcon(glyph, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(name)),
      ],
    ),
  );
}
