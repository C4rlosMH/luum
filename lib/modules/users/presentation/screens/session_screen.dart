import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../../domain/entities/user_profile.dart';
import '../components/luum_credentials_form.dart';
import '../components/luum_profile_card.dart';

/// Pure composition. No requests, business logic, editing buffers or tokens.
class SessionScreen extends StatelessWidget {
  const SessionScreen({
    super.key,
    required this.profile,
    required this.registering,
    required this.busy,
    required this.message,
    required this.onSubmit,
    required this.onToggle,
    required this.onRefresh,
    required this.onLogout,
    this.rememberedEmail,
    this.onForgetEmail,
    this.accountActions,
    this.privateContent,
    this.usernameContent,
    this.bottomPadding = 16,
  });
  final UserProfile? profile;
  final bool registering;
  final bool busy;
  final String? message;
  final Future<void> Function(String, String) onSubmit;
  final VoidCallback onToggle;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLogout;
  final String? rememberedEmail;
  final Future<void> Function()? onForgetEmail;
  final Widget? accountActions;
  final Widget? privateContent;
  final Widget? usernameContent;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final user = profile;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (accountActions != null) ...[
            accountActions!,
            const SizedBox(height: 16),
          ],
          LuumSectionHeading(
            user != null
                ? 'Tu perfil'
                : registering
                ? 'Crea tu cuenta'
                : 'Iniciar sesión (opcional)',
          ),
          const SizedBox(height: 16),
          if (user == null)
            LuumCredentialsForm(
              registering: registering,
              busy: busy,
              onSubmit: onSubmit,
              rememberedEmail: rememberedEmail,
              onForgetEmail: onForgetEmail,
              onToggle: onToggle,
            )
          else
            LuumProfileCard(
              email: user.email,
              language: user.language,
              busy: busy,
              onRefresh: onRefresh,
              onLogout: onLogout,
            ),
          if (user != null && usernameContent != null) ...[
            const SizedBox(height: 20),
            usernameContent!,
          ],
          if (user != null && privateContent != null) ...[
            const SizedBox(height: 20),
            privateContent!,
          ],
          if (message != null) ...[
            const SizedBox(height: 16),
            Semantics(liveRegion: true, child: Text(message!)),
          ],
        ],
      ),
    );
  }
}
