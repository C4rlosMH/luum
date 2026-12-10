import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../components/luum_agenda_placeholder.dart';
import '../components/luum_home_filters.dart';
import '../components/luum_places_section.dart';
import '../components/luum_preview_scroll.dart';
import '../controllers/exploration_preview_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    this.header,
    this.onScrollAway,
    this.favoriteAction,
    this.territoryInHeader = false,
  });
  final ExplorationPreviewController controller;
  final Widget? header;
  final VoidCallback? onScrollAway;
  final Widget Function(String)? favoriteAction;
  final bool territoryInHeader;
  @override
  Widget build(BuildContext context) {
    final home = controller.home;
    return LuumPreviewScroll(
      header: header,
      onScrollAway: onScrollAway,
      children: [
        LuumSectionHeading(controller.homeHeading),
        if (home == null && controller.error == null && !controller.loading)
          const Text('No hay catálogo activo.'),
        if (home != null) ...[
          const SizedBox(height: 12),
          LuumHomeFilters(
            categories: home.categories,
            municipalities: territoryInHeader ? const [] : home.municipalities,
            category: controller.category,
            municipality: controller.municipality,
            onCategory: controller.selectCategory,
            onMunicipality: controller.selectMunicipality,
          ),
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
            editorial: controller.isEditorial,
            favoriteAction: favoriteAction,
          ),
        if (home != null &&
            controller.isEditorial &&
            !controller.loading &&
            controller.error == null)
          const LuumAgendaPlaceholder(),
      ],
    );
  }
}
