import 'package:flutter/widgets.dart';

import '../../../core/design/layout/luum_shell.dart';
import '../../favorites/presentation/favorites_account_preview.dart';
import '../../favorites/presentation/controllers/favorites_controller.dart';
import 'components/luum_account_actions.dart';
import 'components/luum_username_card.dart';
import 'controllers/session_controller.dart';
import 'screens/session_screen.dart';

/// Presentation binding; lifetime belongs to the composition root, not the screen.
class AccountPreview extends StatelessWidget {
  const AccountPreview({
    super.key,
    required this.controller,
    required this.dark,
    required this.onBack,
    required this.onToggleTheme,
    this.loadFavorites,
    this.loadPendingFavorites,
    this.dispatchPendingFavorites,
    this.publicContent,
    this.synthetic = false,
  });
  final SessionController controller;
  final bool synthetic;
  final Widget? publicContent;
  final FavoritesLoader? loadFavorites;
  final PendingFavoritesLoader? loadPendingFavorites;
  final PendingFavoritesDispatcher? dispatchPendingFavorites;
  final bool dark;
  final VoidCallback onBack;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, child) => SessionScreen(
      profile: controller.profile,
      registering: controller.registering,
      busy: controller.busy,
      message: controller.message,
      onSubmit: controller.submit,
      rememberedEmail: controller.rememberedEmail,
      onForgetEmail: controller.forgetEmail,
      onToggle: controller.toggleRegistration,
      onRefresh: controller.refresh,
      onLogout: controller.logout,
      bottomPadding: LuumShell.bottomSpace(context),
      usernameContent:
          controller.profile == null || !controller.supportsUsername
          ? null
          : LuumUsernameCard(
              key: ValueKey('username-${controller.profile!.id}'),
              busy: controller.busy,
              loaded: controller.usernameLoaded,
              username: controller.username,
              onLoad: controller.loadUsername,
              onSave: controller.saveUsername,
            ),
      privateContent: controller.profile == null || loadFavorites == null
          ? null
          : FavoritesAccountPreview(
              key: ValueKey(controller.profile!.id),
              loader: ({required bool refresh}) => controller.readPrivate(
                () => loadFavorites!(refresh: refresh),
              ),
              loadPending: loadPendingFavorites == null
                  ? null
                  : () => controller.readPrivate(loadPendingFavorites!),
              dispatchPending: dispatchPendingFavorites == null
                  ? null
                  : () => controller.readPrivate(dispatchPendingFavorites!),
            ),
      accountActions: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LuumAccountActions(
            signedIn: controller.profile != null,
            dark: dark,
            onBack: onBack,
            onToggleTheme: onToggleTheme,
          ),
          const SizedBox(height: 12),
          if (publicContent != null) ...[
            publicContent!,
            const SizedBox(height: 12),
          ],
          if (synthetic)
            const Text(
              'DEMO LOCAL · No uses datos reales. demo@example.test / LuumDemo2026!',
            ),
        ],
      ),
    ),
  );
}
