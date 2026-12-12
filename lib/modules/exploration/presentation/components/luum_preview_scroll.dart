import 'package:flutter/widgets.dart';

import '../../../../core/design/layout/luum_floating_header_scroll.dart';
import '../../../../core/design/layout/luum_shell.dart';
import '../../../../core/design/luum_theme.dart';

/// Explicit data origin for the QA composition root; defaults to synthetic.
class LuumPreviewOrigin extends InheritedWidget {
  const LuumPreviewOrigin({
    super.key,
    required this.synthetic,
    required super.child,
  });
  final bool synthetic;
  static bool isSynthetic(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LuumPreviewOrigin>()
          ?.synthetic ??
      true;
  @override
  bool updateShouldNotify(LuumPreviewOrigin oldWidget) =>
      synthetic != oldWidget.synthetic;
}

/// Shared QA scroll frame; the origin is supplied by the composition root.
class LuumPreviewScroll extends StatelessWidget {
  const LuumPreviewScroll({
    super.key,
    required this.children,
    this.header,
    this.onScrollAway,
  });
  final List<Widget> children;
  final Widget? header;
  final VoidCallback? onScrollAway;

  @override
  Widget build(BuildContext context) {
    final palette = LuumTheme.of(context);
    final padding = EdgeInsets.fromLTRB(
      16,
      8,
      16,
      LuumShell.bottomSpace(context),
    );
    final content = [
      Text(
        LuumPreviewOrigin.isSynthetic(context)
            ? 'VISTA DE PRUEBA · DATOS SINTÉTICOS'
            : 'PRUEBA DE INTEGRACIÓN · CATÁLOGO AURA BEH',
        style: TextStyle(
          fontSize: 10,
          letterSpacing: .6,
          color: palette.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
      ...children,
    ];
    final floatingHeader = header;
    if (floatingHeader == null) {
      return ListView(padding: padding, children: content);
    }
    return LuumFloatingHeaderScroll(
      header: floatingHeader,
      padding: padding,
      background: palette.surface,
      onScrollAway: onScrollAway,
      children: content,
    );
  }
}
