import 'package:flutter/widgets.dart';

import '../luum_tokens.dart';

/// Single source of truth for the user-approved navigation glass.
abstract final class LuumNavigationGlass {
  static const double sigma = 5;
  static const double lightSurfaceAlpha = .68;
  static const double darkSurfaceAlpha = .60;
  static const double lightSelectionAlpha = .26;
  static const double darkSelectionAlpha = .40;
  // Higher opacity for varied imagery or the OS high-contrast preference.
  static const double contrastSurfaceAlpha = .78;

  static Color surface(LuumPalette p, {bool contrastSafe = false}) =>
      p.surface.withValues(
        alpha: contrastSafe
            ? contrastSurfaceAlpha
            : p == LuumPalette.dark
            ? darkSurfaceAlpha
            : lightSurfaceAlpha,
      );

  static Color selection(LuumPalette p) => LuumBrand.purple.withValues(
    alpha: p == LuumPalette.dark ? darkSelectionAlpha : lightSelectionAlpha,
  );
  static Color selectionLabel(LuumPalette p) => p.onPrimaryContainer;
  static Color selectionIcon(LuumPalette p) =>
      p == LuumPalette.dark ? LuumBrand.gold : p.primary;
}
