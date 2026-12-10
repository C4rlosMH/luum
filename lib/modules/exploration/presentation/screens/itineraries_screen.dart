import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../components/luum_itineraries_placeholder.dart';
import '../components/luum_preview_scroll.dart';

class ItinerariesScreen extends StatelessWidget {
  const ItinerariesScreen({super.key});
  @override
  Widget build(BuildContext context) => const LuumPreviewScroll(
    children: [LuumSectionHeading('Itinerarios'), LuumItinerariesPlaceholder()],
  );
}
