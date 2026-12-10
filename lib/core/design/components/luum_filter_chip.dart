import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import 'luum_action.dart';

class LuumFilterChip extends StatelessWidget {
  const LuumFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return LuumAction(
      label: label,
      selected: selected,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? p.primaryContainer : p.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? p.onPrimaryContainer : p.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
