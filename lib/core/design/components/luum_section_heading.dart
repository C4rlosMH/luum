import 'package:flutter/widgets.dart';

import '../luum_tokens.dart';

class LuumSectionHeading extends StatelessWidget {
  const LuumSectionHeading(this.value, {super.key, this.size = 25});
  final String value;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    value,
    style: TextStyle(
      fontFamily: LuumTypography.localFontsEnabled
          ? LuumTypography.displayFamily
          : null,
      fontSize: size,
      height: 1.12,
      fontWeight: FontWeight.w700,
    ),
  );
}
