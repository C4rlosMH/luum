import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/luum_theme.dart';

class LuumImagePlaceholder extends StatelessWidget {
  const LuumImagePlaceholder({super.key, required this.height});
  final double height;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.surfaceDim,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LuumIcon(LuumGlyph.cultura, size: 32, color: p.primary),
            const SizedBox(height: 6),
            Text(
              'Imagen no disponible',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
