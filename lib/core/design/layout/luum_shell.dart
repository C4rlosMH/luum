import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import '../components/luum_navigation.dart';
import '../luum_theme.dart';
import '../luum_tokens.dart';

/// Body extends beneath the floating navigation, with bottom padding reserved
/// by scrollable callers to keep the last item accessible.
class LuumShell extends StatelessWidget {
  const LuumShell({
    super.key,
    required this.body,
    required this.header,
    required this.destination,
    required this.onSelected,
    this.variableBackdrop = false,
  });
  final Widget body;

  /// Null when the body owns a floating header in its scroll viewport.
  final Widget? header;
  final LuumDestination destination;
  final ValueChanged<LuumDestination> onSelected;
  final bool variableBackdrop;

  static double bottomSpace(BuildContext context) =>
      96.0 +
      MediaQuery.paddingOf(context).bottom +
      (MediaQuery.textScalerOf(context).scale(12) - 12)
              .clamp(0, 60)
              .toDouble() *
          3;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0x00000000),
        statusBarIconBrightness: p == LuumPalette.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: p == LuumPalette.dark
            ? Brightness.dark
            : Brightness.light,
      ),
      child: ColoredBox(
        color: p.surface,
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    ?header,
                    Expanded(child: body),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: LuumNavigation(
                        selected: destination,
                        onSelected: onSelected,
                        variableBackdrop:
                            variableBackdrop ||
                            destination == LuumDestination.mapa,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
