import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/favorites/presentation/favorites_account_preview.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/domain/entities/user_profile.dart';
import 'package:luum/modules/users/domain/entities/user_session.dart';
import 'package:luum/modules/users/domain/repositories/auth_repository.dart';
import 'package:luum/modules/users/domain/repositories/username_repository.dart';
import 'package:luum/modules/users/presentation/components/luum_username_card.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';

import '../../../../tool/fixtures/demo_auth_repository.dart';

final class _UsernameAuth implements AuthRepository, UsernameRepository {
  final _demo = DemoAuthRepository();
  @override
  Future<UserSession> login(String email, String password) =>
      _demo.login(email, password);
  @override
  Future<void> register(
    String email,
    String password, {
    required String language,
  }) => _demo.register(email, password, language: language);
  @override
  Future<UserProfile> profile(String token) => _demo.profile(token);
  @override
  Future<void> logout(String token) => _demo.logout(token);
  @override
  Future<String?> getUsername(String token) async => 'viajero';
  @override
  Future<String> setUsername(String token, String username) async => username;
}

void main() {
  testWidgets('perfil monta username y favoritos con claves distintas', (
    tester,
  ) async {
    final controller = SessionController(SessionService(_UsernameAuth()));
    await tester.pumpWidget(
      LuumExplorationPreview(
        controller: ExplorationPreviewController(),
        session: controller,
        loadFavorites: ({required bool refresh}) async => [],
      ),
    );
    await tester.pumpAndSettle();
    await controller.submit('demo@example.test', 'LuumDemo2026!');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('header-settings')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final username = tester.widget<LuumUsernameCard>(
      find.byType(LuumUsernameCard),
    );
    final favorites = tester.widget<FavoritesAccountPreview>(
      find.byType(FavoritesAccountPreview),
    );
    expect(username.key, isNotNull);
    expect(favorites.key, isNotNull);
    expect(username.key, isNot(favorites.key));
    await controller.loadUsername();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('viajero'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
