import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import 'luum_action.dart';
import 'luum_icon.dart';

class LuumSearchBar extends StatefulWidget {
  const LuumSearchBar({
    super.key,
    required this.onChanged,
    this.initialValue = '',
    this.autofocus = false,
  });
  final ValueChanged<String> onChanged;
  final String initialValue;
  final bool autofocus;
  @override
  State<LuumSearchBar> createState() => _LuumSearchBarState();
}

class _LuumSearchBarState extends State<LuumSearchBar> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  final FocusNode _focus = FocusNode();
  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceContainer,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.outlineVariant),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: LuumIcon(LuumGlyph.buscar, size: 20, color: p.primary),
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: Semantics(
                  label: 'Buscar lugares del catálogo',
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      if (_controller.text.isEmpty)
                        IgnorePointer(
                          child: Text(
                            'Buscar lugares…',
                            style: TextStyle(
                              fontSize: 14,
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ),
                      EditableText(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: widget.autofocus,
                        style: TextStyle(fontSize: 14, color: p.onSurface),
                        cursorColor: p.primary,
                        backgroundCursorColor: p.outline,
                        selectionColor: p.primaryContainer,
                        maxLines: 1,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(120),
                        ],
                        textInputAction: TextInputAction.search,
                        onChanged: (value) {
                          setState(() {});
                          widget.onChanged(value);
                        },
                        onSubmitted: (_) => _focus.unfocus(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            LuumAction(
              label: 'Borrar búsqueda',
              onTap: () {
                _controller.clear();
                setState(() {});
                widget.onChanged('');
              },
              child: Text(
                '×',
                style: TextStyle(fontSize: 22, color: p.onSurface),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
