import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_surface.dart';
import 'luum_credential_field.dart';
import 'luum_session_button.dart';

class LuumCredentialsForm extends StatefulWidget {
  const LuumCredentialsForm({
    super.key,
    required this.registering,
    required this.busy,
    required this.onSubmit,
    required this.onToggle,
  });
  final bool registering;
  final bool busy;
  final Future<void> Function(String, String) onSubmit;
  final VoidCallback onToggle;
  @override
  State<LuumCredentialsForm> createState() => _LuumCredentialsFormState();
}

class _LuumCredentialsFormState extends State<LuumCredentialsForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _password.text;
    _password.clear();
    FocusScope.of(context).unfocus();
    unawaited(widget.onSubmit(_email.text, password));
  }

  @override
  Widget build(BuildContext context) => LuumSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LuumCredentialField(
          label: 'Correo electrónico',
          controller: _email,
          enabled: !widget.busy,
        ),
        const SizedBox(height: 16),
        LuumCredentialField(
          label: 'Contraseña',
          controller: _password,
          enabled: !widget.busy,
          secret: true,
        ),
        if (widget.registering) ...[
          const SizedBox(height: 8),
          const Text(
            'Al menos 12 caracteres. No se confirma la existencia de una cuenta.',
          ),
        ],
        const SizedBox(height: 20),
        LuumSessionButton(
          widget.busy
              ? 'Procesando…'
              : widget.registering
              ? 'Solicitar registro'
              : 'Iniciar sesión',
          enabled: !widget.busy,
          primary: true,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        LuumSessionButton(
          widget.registering ? 'Ya tengo cuenta' : 'Crear cuenta',
          enabled: !widget.busy,
          onPressed: () {
            _password.clear();
            widget.onToggle();
          },
        ),
      ],
    ),
  );
}
