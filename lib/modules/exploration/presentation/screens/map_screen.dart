import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../components/luum_map_context_panel.dart';
import '../components/luum_map_placeholder.dart';
import '../components/luum_preview_scroll.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.viewport});
  final CatalogViewport? viewport;
  @override
  Widget build(BuildContext context) => LuumPreviewScroll(
    children: [
      const LuumSectionHeading('Exploración territorial'),
      const SizedBox(height: 12),
      const LuumMapPlaceholder(),
      const SizedBox(height: 12),
      const LuumSectionHeading('En el territorio', size: 20),
      const SizedBox(height: 8),
      LuumMapContextPanel(viewport: viewport),
    ],
  );
}
