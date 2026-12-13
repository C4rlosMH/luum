import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_surface.dart';
import 'luum_session_button.dart';

class LuumProfileCard extends StatelessWidget {
  const LuumProfileCard({
    super.key,
    required this.email,
    required this.language,
    required this.busy,
    required this.onRefresh,
    required this.onLogout,
  });
  final String email;
  final String language;
  final bool busy;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLogout;
  @override
  Widget build(BuildContext context) => LuumSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          email,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text('Idioma de la cuenta: $language'),
        const SizedBox(height: 8),
        const Text(
          'Tu cuenta se conserva en Aura beh. La sesión tiene una vigencia limitada.',
        ),
        const SizedBox(height: 16),
        LuumSessionButton(
          'Actualizar perfil',
          enabled: !busy,
          onPressed: () => unawaited(onRefresh()),
        ),
        const SizedBox(height: 8),
        LuumSessionButton(
          'Cerrar sesión',
          enabled: !busy,
          primary: true,
          onPressed: () => unawaited(onLogout()),
        ),
      ],
    ),
  );
}
