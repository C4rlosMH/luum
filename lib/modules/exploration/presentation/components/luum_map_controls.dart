import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/luum_theme.dart';

/// Presentation-only selection; no access or service status is inferred.
typedef LuumMapSelection = ({String id, String name, bool place});

/// Shared floating controls for both renderers, using the existing theme.
class LuumMapControl extends StatelessWidget {
  const LuumMapControl({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.outlineVariant),
      ),
      child: LuumAction(
        label: label,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: child,
        ),
      ),
    );
  }
}

class LuumMapCameraControls extends StatelessWidget {
  const LuumMapCameraControls({
    super.key,
    required this.onReset,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  final VoidCallback onReset, onZoomIn, onZoomOut;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LuumMapControl(
        label: 'Acercar mapa',
        onTap: onZoomIn,
        child: const Text('+', style: TextStyle(fontSize: 22)),
      ),
      const SizedBox(height: 4),
      LuumMapControl(
        label: 'Alejar mapa',
        onTap: onZoomOut,
        child: const Text('−', style: TextStyle(fontSize: 22)),
      ),
      const SizedBox(height: 4),
      LuumMapControl(
        label: 'Restablecer vista del mapa',
        onTap: onReset,
        child: const Text('Red', style: TextStyle(fontSize: 12)),
      ),
    ],
  );
}
