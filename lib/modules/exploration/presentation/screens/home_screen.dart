import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../components/luum_agenda_placeholder.dart';
import '../components/luum_filter_row.dart';
import '../components/luum_places_section.dart';
import '../components/luum_preview_scroll.dart';
import '../controllers/exploration_preview_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});
  final ExplorationPreviewController controller;
  @override
  Widget build(BuildContext context) {
    final home = controller.home;
    return LuumPreviewScroll(
      children: [
        const LuumSectionHeading('Descubre el territorio'),
        if (home == null && controller.error == null)
          const Text('No hay catálogo activo.'),
        if (home != null) ...[
          Text('Instantánea local · versión ${home.version}'),
          const SizedBox(height: 12),
          LuumFilterRow(
            allLabel: 'Todos',
            options: home.categories,
            selected: controller.category,
            onSelected: controller.selectCategory,
          ),
          if (home.municipalities.isNotEmpty) ...[
            const SizedBox(height: 4),
            LuumFilterRow(
              allLabel: 'Todo el territorio',
              options: home.municipalities,
              selected: controller.municipality,
              onSelected: controller.selectMunicipality,
            ),
          ],
          const SizedBox(height: 12),
        ],
        if (home != null || controller.error != null || controller.loading)
          LuumPlacesSection(
            places: home?.places ?? const [],
            loading: controller.loading,
            error: controller.error,
            canRead: controller.canRead,
            onOpen: controller.openPlace,
            onRetry: controller.retry,
            hasPrevious: controller.hasPrevious,
            hasNext: controller.hasNext,
            onPrevious: controller.previousPage,
            onNext: controller.nextPage,
            offset: controller.offset,
          ),
        if (home != null) const LuumAgendaPlaceholder(),
      ],
    );
  }
}
