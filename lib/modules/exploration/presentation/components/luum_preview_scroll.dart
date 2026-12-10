import 'package:flutter/widgets.dart';

import '../../../../core/design/layout/luum_shell.dart';
import '../../../../core/design/luum_theme.dart';

/// Shared demo-only scroll frame; production screens need no synthetic banner.
class LuumPreviewScroll extends StatelessWidget {
  const LuumPreviewScroll({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(16, 8, 16, LuumShell.bottomSpace(context)),
    children: [
      Text(
        'VISTA DE PRUEBA · DATOS SINTÉTICOS',
        style: TextStyle(
          fontSize: 10,
          letterSpacing: .6,
          color: LuumTheme.of(context).onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
      ...children,
    ],
  );
}
