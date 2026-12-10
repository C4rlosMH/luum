import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/luum_theme.dart';

class LuumItinerariesPlaceholder extends StatelessWidget {
  const LuumItinerariesPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Column(
      children: [
        const SizedBox(height: 64),
        Center(
          child: LuumIcon(LuumGlyph.itinerarios, size: 44, color: p.primary),
        ),
        const SizedBox(height: 20),
        const Text(
          'Todavía no tienes planes',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'La creación y sincronización de itinerarios se incorporará al conectar los servicios privados.',
          textAlign: TextAlign.center,
          style: TextStyle(color: p.onSurfaceVariant),
        ),
      ],
    );
  }
}
