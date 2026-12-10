import 'package:flutter/widgets.dart';
import 'package:luum/core/design/components/luum_wordmark.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/presentation/components/luum_session_button.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';
import 'package:luum/modules/users/presentation/screens/session_screen.dart';

import 'fixtures/demo_auth_repository.dart';

void main() => runApp(const SessionPreview());

class SessionPreview extends StatefulWidget {
  const SessionPreview({super.key});
  @override
  State<SessionPreview> createState() => _SessionPreviewState();
}

class _SessionPreviewState extends State<SessionPreview> {
  final _controller = SessionController(SessionService(DemoAuthRepository()));
  bool _dark = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _dark ? LuumPalette.dark : LuumPalette.light;
    return WidgetsApp(
      color: p.surface,
      debugShowCheckedModeBanner: false,
      textStyle: TextStyle(color: p.onSurface, fontSize: 14, height: 1.4),
      builder: (context, child) => LuumTheme(
        palette: p,
        child: ColoredBox(
          color: p.surface,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const LuumWordmark(),
                      const Spacer(),
                      LuumSessionButton(
                        _dark ? 'Claro' : 'Oscuro',
                        onPressed: () => setState(() => _dark = !_dark),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'DEMO LOCAL · Sin conexión ni cuentas reales. Usa demo@example.test y LuumDemo2026!',
                  ),
                ),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, child) => SessionScreen(
                      profile: _controller.profile,
                      registering: _controller.registering,
                      busy: _controller.busy,
                      message: _controller.message,
                      onSubmit: _controller.submit,
                      onToggle: _controller.toggleRegistration,
                      onRefresh: _controller.refresh,
                      onLogout: _controller.logout,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
