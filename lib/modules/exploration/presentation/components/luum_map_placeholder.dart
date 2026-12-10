import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/luum_theme.dart';

class LuumMapPlaceholder extends StatelessWidget {
  const LuumMapPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return LuumSurface(
      child: SizedBox(
        height: 330,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LuumIcon(LuumGlyph.mapa, size: 48, color: p.primary),
              const SizedBox(height: 12),
              const Text(
                'Cartografía aún no disponible',
                textAlign: TextAlign.center,
              ),
              Text(
                'Espacio reservado para el motor cartográfico.',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
