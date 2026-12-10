import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_text_field.dart';

class LuumCredentialField extends StatelessWidget {
  const LuumCredentialField({
    super.key,
    required this.label,
    required this.controller,
    required this.enabled,
    this.secret = false,
  });
  final String label;
  final TextEditingController controller;
  final bool enabled, secret;
  @override
  Widget build(BuildContext context) => LuumTextField(
    label: label,
    controller: controller,
    enabled: enabled,
    secret: secret,
    keyboardType: secret
        ? TextInputType.visiblePassword
        : TextInputType.emailAddress,
    inputAction: secret ? TextInputAction.done : TextInputAction.next,
    maxLength: secret ? 128 : 512,
  );
}
