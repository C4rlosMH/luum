import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../luum_theme.dart';
import '../luum_tokens.dart';

class LuumWordmark extends StatelessWidget {
  const LuumWordmark({super.key});
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    LuumTheme.of(context) == LuumPalette.dark
        ? 'assets/brand/luum_wordmark_marfil.svg'
        : 'assets/brand/luum_wordmark_color.svg',
    width: 84,
    height: 30,
    semanticsLabel: 'Lúum',
  );
}
