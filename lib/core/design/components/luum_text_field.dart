import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../luum_theme.dart';

/// Shared input-only component; parent form owns editing buffers.
class LuumTextField extends StatefulWidget {
  const LuumTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.enabled,
    this.secret = false,
    this.keyboardType = TextInputType.text,
    this.maxLength = 160,
    this.inputAction = TextInputAction.next,
  });
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final bool secret;
  final TextInputType keyboardType;
  final int maxLength;
  final TextInputAction inputAction;

  @override
  State<LuumTextField> createState() => _LuumTextFieldState();
}

class _LuumTextFieldState extends State<LuumTextField> {
  final _focus = FocusNode();
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            color: p.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: p.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.outlineVariant),
          ),
          child: Semantics(
            label: widget.label,
            child: EditableText(
              controller: widget.controller,
              focusNode: _focus,
              style: TextStyle(color: p.onSurface, fontSize: 16),
              cursorColor: p.primary,
              backgroundCursorColor: p.outline,
              selectionColor: p.primaryContainer,
              maxLines: 1,
              readOnly: !widget.enabled,
              obscureText: widget.secret,
              autocorrect: false,
              enableSuggestions: false,
              enableInteractiveSelection: !widget.secret,
              keyboardType: widget.keyboardType,
              textInputAction: widget.inputAction,
              inputFormatters: [
                LengthLimitingTextInputFormatter(widget.maxLength),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
