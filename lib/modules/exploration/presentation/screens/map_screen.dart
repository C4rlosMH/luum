import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../components/luum_map_context_panel.dart';
import '../components/luum_map_filters.dart';
import '../components/luum_map_placeholder.dart';
import '../components/luum_preview_scroll.dart';
import '../controllers/exploration_preview_controller.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.controller});
  final ExplorationPreviewController controller;
  @override
  Widget build(BuildContext context) => LuumPreviewScroll(
    children: [
      const LuumSectionHeading('Exploración territorial'),
      const SizedBox(height: 12),
      const LuumMapPlaceholder(),
      const SizedBox(height: 12),
      const LuumSectionHeading('En el territorio', size: 20),
      const SizedBox(height: 8),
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
        LuumMapContextPanel(viewport: controller.viewport),
    ],
  );
}
