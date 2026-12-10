import 'package:flutter/widgets.dart';

import 'luum_action.dart';
import '../luum_theme.dart';

class LuumButton extends StatelessWidget {
  const LuumButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.primary = false,
  });
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: primary && enabled ? p.primary : p.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: primary && enabled ? p.onPrimary : p.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return enabled
        ? LuumAction(label: label, onTap: onPressed, child: content)
        : Semantics(button: true, enabled: false, child: content);
  }
}
