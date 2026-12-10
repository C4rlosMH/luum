import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../luum_theme.dart';
import '../luum_tokens.dart';

/// Original WM-01 SVG, never approximated with a Text widget.
class LuumWordmark extends StatelessWidget {
  const LuumWordmark({
    super.key,
    this.horizontal = false,
    this.isotype = false,
  });
  final bool horizontal;
  final bool isotype;

  @override
  Widget build(BuildContext context) {
    final dark = LuumTheme.of(context) == LuumPalette.dark;
    final variant = isotype
        ? 'isotipo'
        : horizontal
        ? 'horizontal'
        : 'wordmark';
    return SvgPicture.asset(
      'assets/brand/luum_${variant}_${dark ? 'marfil' : 'color'}.svg',
      width: isotype
          ? 44
          : horizontal
          ? 116
          : 84,
      height: isotype
          ? 40
          : horizontal
          ? 38
          : 30,
      fit: BoxFit.contain,
      semanticsLabel: 'Lúum',
    );
  }
}
