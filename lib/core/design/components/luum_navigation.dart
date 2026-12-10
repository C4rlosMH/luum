import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import '../luum_tokens.dart';
import 'luum_action.dart';
import 'luum_icon.dart';
import 'luum_navigation_glass.dart';

export 'luum_navigation_glass.dart';

enum LuumDestination {
  inicio('Inicio', LuumGlyph.inicio),
  mapa('Mapa', LuumGlyph.mapa),
  itinerarios('Itinerarios', LuumGlyph.itinerarios);

  const LuumDestination(this.label, this.glyph);
  final String label;
  final LuumGlyph glyph;
}

/// The actual backdrop is filtered, not the icons or the foreground content.
class LuumNavigation extends StatelessWidget {
  const LuumNavigation({
    super.key,
    required this.selected,
    required this.onSelected,
    this.variableBackdrop = false,
  });
  final LuumDestination selected;
  final ValueChanged<LuumDestination> onSelected;

  /// Use the contrast-preserving surface over maps or variable imagery.
  final bool variableBackdrop;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    final dark = p == LuumPalette.dark;
    final contrastSafe = variableBackdrop || MediaQuery.highContrastOf(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : LuumMotion.surfaceEnter;
    const radius = BorderRadius.all(Radius.circular(40));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF292629).withValues(alpha: dark ? .24 : .10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: LuumNavigationGlass.sigma,
            sigmaY: LuumNavigationGlass.sigma,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: LuumNavigationGlass.surface(p, contrastSafe: contrastSafe),
              borderRadius: radius,
              border: Border.all(
                color: p.outlineVariant.withValues(alpha: .65),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedAlign(
                      alignment: Alignment(selected.index.toDouble() - 1.0, 0),
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      child: FractionallySizedBox(
                        widthFactor: 1 / 3,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: LuumNavigationGlass.selection(p),
                            borderRadius: BorderRadius.circular(35),
                            border: Border.all(
                              color: p.primary.withValues(alpha: .18),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      for (final destination in LuumDestination.values)
                        Expanded(
                          child: LuumAction(
                            key: ValueKey('nav-${destination.name}'),
                            label: destination.label,
                            selected: destination == selected,
                            onTap: () => onSelected(destination),
                            radius: 35,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 5,
                                horizontal: 2,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  LuumIcon(
                                    destination.glyph,
                                    active: destination == selected,
                                    size: 22,
                                    color: destination == selected
                                        ? LuumNavigationGlass.selectionIcon(p)
                                        : p.onSurface,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    destination.label,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: destination == selected
                                          ? LuumNavigationGlass.selectionLabel(
                                              p,
                                            )
                                          : p.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
