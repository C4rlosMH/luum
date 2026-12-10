import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import 'luum_session_button.dart';

/// Shared account entry controls. No authentication or navigation policy here.
class LuumAccountActions extends StatelessWidget {
  const LuumAccountActions({
    super.key,
    required this.signedIn,
    required this.dark,
    required this.onBack,
    required this.onToggleTheme,
  });
  final bool signedIn;
  final bool dark;
  final VoidCallback onBack;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const LuumSectionHeading('Configuración'),
      const SizedBox(height: 12),
      LuumSessionButton('Volver a explorar', onPressed: onBack),
      const SizedBox(height: 8),
      LuumSessionButton(
        dark ? 'Activar tema claro' : 'Activar tema oscuro',
        onPressed: onToggleTheme,
      ),
      if (!signedIn) ...[
        const SizedBox(height: 12),
        const Text(
          'Puedes usar Lúum sin cuenta. Inicia sesión solo si quieres guardar tus datos en tu cuenta cuando esta función esté disponible.',
        ),
      ],
    ],
  );
}
