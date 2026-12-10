import 'package:flutter/widgets.dart';

import '../luum_theme.dart';

class LuumSurface extends StatelessWidget {
  const LuumSurface({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.outlineVariant),
      ),
      child: child,
    );
  }
}
