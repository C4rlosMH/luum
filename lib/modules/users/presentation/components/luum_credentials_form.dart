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
    this.rememberedEmail,
    this.onForgetEmail,
  });
  final bool registering;
  final bool busy;
  final Future<void> Function(String, String) onSubmit;
  final VoidCallback onToggle;
  final String? rememberedEmail;
  final Future<void> Function()? onForgetEmail;
  @override
  State<LuumCredentialsForm> createState() => _LuumCredentialsFormState();
}

class _LuumCredentialsFormState extends State<LuumCredentialsForm> {
  late final TextEditingController _email;
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(
      text: widget.registering ? null : widget.rememberedEmail,
    );
  }

  @override
  void didUpdateWidget(covariant LuumCredentialsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rememberedEmail != widget.rememberedEmail &&
        !widget.registering &&
        (_email.text.isEmpty || _email.text == oldWidget.rememberedEmail)) {
      _email.text = widget.rememberedEmail ?? '';
    }
  }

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
          label: widget.registering
              ? 'Correo electrónico'
              : 'Correo o nombre de usuario',
          controller: _email,
          enabled: !widget.busy,
        ),
        if (!widget.registering &&
            widget.rememberedEmail != null &&
            widget.onForgetEmail != null) ...[
          const SizedBox(height: 8),
          LuumSessionButton(
            'Olvidar correo en este dispositivo',
            enabled: !widget.busy,
            onPressed: () => unawaited(widget.onForgetEmail!()),
          ),
        ],
        const SizedBox(height: 16),
        LuumCredentialField(
          label: 'Contraseña',
          controller: _password,
          enabled: !widget.busy,
          secret: true,
        ),
        const SizedBox(height: 8),
        Text(
          widget.registering
              ? 'Al menos 12 caracteres. La solicitud no confirma la creación de una cuenta. Después, intenta iniciar sesión con los mismos datos.'
              : 'Usa el correo o nombre de usuario y la contraseña de tu cuenta.',
        ),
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
