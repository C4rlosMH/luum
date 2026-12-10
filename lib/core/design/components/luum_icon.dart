import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../luum_theme.dart';

enum LuumGlyph {
  inicio,
  mapa,
  itinerarios,
  buscar,
  ajustes,
  guardar,
  cultura,
  estacion,
  recorrido,
}

class LuumIcon extends StatelessWidget {
  const LuumIcon(
    this.glyph, {
    super.key,
    this.active = false,
    this.color,
    this.size = 24,
  });
  final LuumGlyph glyph;
  final bool active;
  final Color? color;
  final double size;

  String get asset {
    final hasFilled = switch (glyph) {
      LuumGlyph.inicio ||
      LuumGlyph.mapa ||
      LuumGlyph.itinerarios ||
      LuumGlyph.guardar => true,
      _ => false,
    };
    return 'assets/icons/${active && hasFilled ? 'filled' : 'outline'}/${glyph.name}.svg';
  }

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: size,
    height: size,
    excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(
      color ?? LuumTheme.of(context).onSurface,
      BlendMode.srcIn,
    ),
  );
}
