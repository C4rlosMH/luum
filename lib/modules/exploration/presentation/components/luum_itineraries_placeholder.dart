import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/components/luum_button.dart';
import '../../../../core/design/luum_theme.dart';

class LuumItinerariesPlaceholder extends StatelessWidget {
  const LuumItinerariesPlaceholder({super.key, this.onAccount});
  final VoidCallback? onAccount;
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
          'Planea tu próxima visita',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Puedes seguir explorando sin cuenta. Inicia sesión para consultar tus itinerarios guardados.',
          textAlign: TextAlign.center,
          style: TextStyle(color: p.onSurfaceVariant),
        ),
        if (onAccount != null) ...[
          const SizedBox(height: 16),
          LuumButton('Ir a mi cuenta', onPressed: onAccount!),
        ],
      ],
    );
  }
}
