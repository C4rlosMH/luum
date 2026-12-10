import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import '../luum_tokens.dart';

/// Button semantics, keyboard activation and a visible focus indicator.
class LuumAction extends StatefulWidget {
  const LuumAction({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.selected,
    this.radius = 24,
  });
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final bool? selected;
  final double radius;

  @override
  State<LuumAction> createState() => _LuumActionState();
}

class _LuumActionState extends State<LuumAction> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    selected: widget.selected,
    onTap: widget.onTap,
    excludeSemantics: true,
    child: FocusableActionDetector(
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: LuumSpacing.minimumTapTarget,
            minWidth: LuumSpacing.minimumTapTarget,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(
              color: _focused
                  ? LuumTheme.of(context).primary
                  : const Color(0x00000000),
              width: 2,
            ),
          ),
          child: Align(
            alignment: Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}
