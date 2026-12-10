import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../components/luum_itineraries_placeholder.dart';
import '../components/luum_preview_scroll.dart';

class ItinerariesScreen extends StatelessWidget {
  const ItinerariesScreen({super.key, this.content});
  final Widget? content;
  @override
  Widget build(BuildContext context) => LuumPreviewScroll(
    children: [
      const LuumSectionHeading('Itinerarios'),
      content ?? const LuumItinerariesPlaceholder(),
    ],
  );
}
