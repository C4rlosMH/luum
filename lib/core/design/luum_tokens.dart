import 'package:flutter/widgets.dart';

/// Brand constants from the supplied WM-01/HTML references.
abstract final class LuumBrand {
  static const purple = Color(0xFF633C78);
  static const ivory = Color(0xFFF2EBDD);
  static const gold = Color(0xFFD8B747);
  static const charcoal = Color(0xFF292629);
  static const white = Color(0xFFFFFFFF);
}

/// Semantic colors, independent of any screen or navigation package.
@immutable
final class LuumPalette {
  const LuumPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.surface,
    required this.surfaceDim,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color surface;
  final Color surfaceDim;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;

  static const light = LuumPalette(
    primary: Color(0xFF633C78),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEFE6F4),
    onPrimaryContainer: Color(0xFF2E153D),
    surface: Color(0xFFF2EBDD),
    surfaceDim: Color(0xFFE8DFCE),
    surfaceContainer: Color(0xFFFAF6EE),
    surfaceContainerHigh: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1F1D1F),
    onSurfaceVariant: Color(0xFF524C52),
    outline: Color(0xFF7D7578),
    outlineVariant: Color(0xFFD5CBB8),
  );

  static const dark = LuumPalette(
    primary: Color(0xFFC89ADE),
    onPrimary: Color(0xFF2E0643),
    primaryContainer: Color(0xFF451F5A),
    onPrimaryContainer: Color(0xFFF5D9FF),
    surface: Color(0xFF292629),
    surfaceDim: Color(0xFF1D1B1E),
    surfaceContainer: Color(0xFF332F32),
    surfaceContainerHigh: Color(0xFF494649),
    onSurface: Color(0xFFE8E1E4),
    onSurfaceVariant: Color(0xFFCBC5C8),
    outline: Color(0xFF958F93),
    outlineVariant: Color(0xFF494649),
  );

  static LuumPalette forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

abstract final class LuumSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double section = 32;
  static const double pageMargin = 16;
  // Accessibility target, not the size of the visible icon.
  static const double minimumTapTarget = 48;
}

abstract final class LuumRadii {
  static const double sm = 4;
  static const double base = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
}

abstract final class LuumMotion {
  static const stateChange = Duration(milliseconds: 120);
  static const surfaceEnter = Duration(milliseconds: 280);
  static const surfaceExit = Duration(milliseconds: 180);
}

/// Font families from the references. Do not enable in production until local
/// font files and their licenses have been verified and registered.
abstract final class LuumTypography {
  static const localFontsEnabled = bool.fromEnvironment('LUUM_LOCAL_FONTS');
  static const displayFamily = 'Bricolage Grotesque';
  static const bodyFamily = 'Instrument Sans';
  static const displayLarge = TextStyle(
    fontFamily: displayFamily,
    fontSize: 36,
    height: 40 / 36,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w600,
  );
  static const displayMobile = TextStyle(
    fontFamily: displayFamily,
    fontSize: 28,
    height: 32 / 28,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
  );
  static const headlineLarge = TextStyle(
    fontFamily: displayFamily,
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
  );
  static const headlineMedium = TextStyle(
    fontFamily: displayFamily,
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );
  static const titleMedium = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    height: 22 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w700,
  );
  static const bodyLarge = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );
  static const bodyMedium = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );
  static const labelLarge = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    height: 18 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
  );
  static const labelSmall = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w600,
  );
}
