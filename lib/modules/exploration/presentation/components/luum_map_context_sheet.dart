import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/luum_theme.dart';
import '../controllers/exploration_preview_controller.dart';
import '../models/exploration_view_data.dart';
import 'luum_map_context_panel.dart';
import 'luum_map_controls.dart';
import 'luum_map_filters.dart';
import 'luum_place_media.dart';

/// A bounded, expandable sheet. Counts are loaded records, not the camera's
/// visible area (camera-bound queries are a separate increment).
class LuumMapContextSheet extends StatelessWidget {
  const LuumMapContextSheet({
    super.key,
    required this.controller,
    required this.selected,
    required this.expanded,
    required this.onToggle,
    required this.onOpenPlace,
    required this.onClear,
  });

  final ExplorationPreviewController controller;
  final LuumMapSelection? selected;
  final bool expanded;
  final VoidCallback onToggle, onClear;
  final ValueChanged<String> onOpenPlace;

  PlaceCardData? get _selectedCard {
    final selection = selected;
    final home = controller.home;
    final viewport = controller.viewport;
    if (selection == null ||
        !selection.place ||
        home == null ||
        viewport == null ||
        home.packageId != viewport.places.packageId ||
        home.version != viewport.places.version) {
      return null;
    }
    for (final place in home.places) {
      if (place.id == selection.id) return place;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    final data = controller.viewport;
    final selection = selected;
    final card = _selectedCard;
    final thumbnail = card?.thumbnail;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: p.outlineVariant),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LuumAction(
              label: expanded
                  ? 'Contraer panel territorial'
                  : 'Expandir panel territorial',
              onTap: onToggle,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'En el territorio',
                          style: TextStyle(
                            color: p.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        expanded ? 'Contraer' : 'Filtros y lista',
                        style: TextStyle(color: p.primary, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (data != null)
              Text(
                '${data.places.places.length} lugares · ${data.stations.items.length} estaciones · ${data.section.items.length} tramos cargados',
                style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
              ),
            if (controller.mapLoading && !expanded)
              const Text('Consultando territorio…'),
            if (selection != null) ...[
              const SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: p.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          LuumIcon(
                            selection.place
                                ? LuumGlyph.cultura
                                : LuumGlyph.estacion,
                            color: p.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card?.contextLabel ??
                                      (selection.place
                                          ? 'Lugar cultural'
                                          : 'Referencia ferroviaria'),
                                  style: TextStyle(
                                    color: p.primary,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  selection.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          LuumAction(
                            label: 'Cerrar selección',
                            onTap: onClear,
                            child: const Text(
                              '×',
                              style: TextStyle(fontSize: 22),
                            ),
                          ),
                        ],
                      ),
                      if (expanded && thumbnail != null)
                        LuumPlaceMedia(
                          image: thumbnail,
                          height: 88,
                          maxDecodeWidth: 480,
                        ),
                      if (selection.place &&
                          controller.canRead &&
                          !controller.loading)
                        LuumAction(
                          label: 'Abrir ficha de ${selection.name}',
                          onTap: () => onOpenPlace(selection.id),
                          child: Text(
                            'Abrir ficha',
                            style: TextStyle(color: p.primary),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            if (expanded || controller.mapError != null) ...[
              LuumMapFilters(
                categories: controller.home?.categories ?? const [],
                municipalities: controller.home?.municipalities ?? const [],
                category: controller.mapCategory,
                municipality: controller.mapMunicipality,
                onCategory: controller.selectMapCategory,
                onMunicipality: controller.selectMapMunicipality,
                loading: controller.mapLoading,
                error: controller.mapError,
                canRead: controller.canReadMap,
                onRetry: controller.refreshMap,
              ),
              if (!controller.mapLoading && controller.mapError == null)
                LuumMapContextPanel(viewport: data),
            ],
            const SizedBox(height: 4),
            Text(
              'Colores de vía por tramo · Morado: referencias ferroviarias · Dorado: lugares. No indica servicio ni acceso.',
              style: TextStyle(color: p.onSurfaceVariant, fontSize: 11),
            ),
            if (data != null && (data.places.hasNext || data.stations.hasNext))
              const Text(
                'Solo se muestra la página cargada.',
                style: TextStyle(fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}
