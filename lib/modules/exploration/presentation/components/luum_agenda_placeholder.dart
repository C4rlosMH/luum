import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/components/luum_surface.dart';

class LuumAgendaPlaceholder extends StatelessWidget {
  const LuumAgendaPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LuumSectionHeading('Agenda cultural', size: 19),
      SizedBox(height: 8),
      LuumSurface(child: Text('La agenda cultural aún no está conectada.')),
    ],
  );
}
