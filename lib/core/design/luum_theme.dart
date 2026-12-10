import 'package:flutter/widgets.dart';

import 'luum_tokens.dart';

/// Semantic palette for the presentation tree; never couples UI to storage.
class LuumTheme extends InheritedWidget {
  const LuumTheme({super.key, required this.palette, required super.child});
  final LuumPalette palette;

  static LuumPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LuumTheme>()!.palette;

  @override
  bool updateShouldNotify(LuumTheme oldWidget) => palette != oldWidget.palette;
}
