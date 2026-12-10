import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_tokens.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return x >= y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  test('brand colors retain the supplied reference values', () {
    expect(LuumBrand.purple, const Color(0xFF633C78));
    expect(LuumBrand.ivory, const Color(0xFFF2EBDD));
    expect(LuumBrand.gold, const Color(0xFFD8B747));
    expect(LuumBrand.charcoal, const Color(0xFF292629));
  });
  test('brightness selects semantic palette', () {
    expect(
      LuumPalette.forBrightness(Brightness.light),
      same(LuumPalette.light),
    );
    expect(LuumPalette.forBrightness(Brightness.dark), same(LuumPalette.dark));
    expect(LuumPalette.light.surface, LuumBrand.ivory);
    expect(LuumPalette.dark.surface, LuumBrand.charcoal);
  });
  for (final entry in {
    'light': LuumPalette.light,
    'dark': LuumPalette.dark,
  }.entries) {
    test('${entry.key}: principal text color pairs meet 4.5:1', () {
      final p = entry.value;
      expect(contrast(p.onPrimary, p.primary), greaterThanOrEqualTo(4.5));
      expect(
        contrast(p.onPrimaryContainer, p.primaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(contrast(p.onSurface, p.surface), greaterThanOrEqualTo(4.5));
      expect(
        contrast(p.onSurfaceVariant, p.surface),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
  test('typographic scale and spacing retain reference dimensions', () {
    expect(LuumTypography.displayMobile.fontSize, 28);
    expect(LuumTypography.headlineLarge.height, 30 / 24);
    expect(LuumTypography.bodyMedium.fontSize, 14);
    expect(LuumTypography.labelSmall.fontSize, 12);
    expect(LuumSpacing.pageMargin, 16);
    expect(LuumSpacing.minimumTapTarget, 48);
  });
}
