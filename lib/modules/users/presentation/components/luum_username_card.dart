import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/components/luum_text_field.dart';
import 'luum_session_button.dart';

class LuumUsernameCard extends StatefulWidget {
  const LuumUsernameCard({
    super.key,
    required this.busy,
    required this.loaded,
    required this.username,
    required this.onLoad,
    required this.onSave,
  });
  final bool busy, loaded;
  final String? username;
  final Future<void> Function() onLoad;
  final Future<void> Function(String) onSave;

  @override
  State<LuumUsernameCard> createState() => _LuumUsernameCardState();
}

class _LuumUsernameCardState extends State<LuumUsernameCard> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LuumSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Nombre de usuario'),
        const SizedBox(height: 8),
        Text(
          !widget.loaded
              ? 'Consulta el nombre de usuario con conexión a Aura beh.'
              : widget.username ?? 'Aún no tienes nombre de usuario.',
        ),
        const SizedBox(height: 8),
        LuumSessionButton(
          'Consultar nombre de usuario',
          enabled: !widget.busy,
          onPressed: () => unawaited(widget.onLoad()),
        ),
        if (widget.loaded) ...[
          const SizedBox(height: 12),
          LuumTextField(
            label: 'Nuevo nombre de usuario',
            controller: _input,
            enabled: !widget.busy,
            maxLength: 32,
          ),
          const Text(
            '3–32 caracteres. Empieza con letra; admite letras, números y guion bajo.',
          ),
          const SizedBox(height: 8),
          LuumSessionButton(
            'Guardar nombre de usuario',
            enabled: !widget.busy,
            onPressed: () {
              final value = _input.text;
              FocusScope.of(context).unfocus();
              unawaited(widget.onSave(value));
            },
          ),
        ],
      ],
    ),
  );
}
