import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/design/luum_theme.dart';

/// Input-only component. Its parent form owns the ephemeral editing buffers.
class LuumCredentialField extends StatefulWidget {
  const LuumCredentialField({
    super.key,
    required this.label,
    required this.controller,
    required this.enabled,
    this.secret = false,
  });
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final bool secret;

  @override
  State<LuumCredentialField> createState() => _LuumCredentialFieldState();
}

class _LuumCredentialFieldState extends State<LuumCredentialField> {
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
              keyboardType: widget.secret
                  ? TextInputType.visiblePassword
                  : TextInputType.emailAddress,
              textInputAction: widget.secret
                  ? TextInputAction.done
                  : TextInputAction.next,
              inputFormatters: [
                LengthLimitingTextInputFormatter(widget.secret ? 128 : 512),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
