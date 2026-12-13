import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/components/luum_navigation.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/exploration/presentation/screens/home_screen.dart';
import 'package:luum/modules/exploration/presentation/screens/map_screen.dart';
import 'package:luum/modules/exploration/presentation/screens/itineraries_screen.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';
import 'package:luum/modules/users/presentation/screens/session_screen.dart';

import '../../../../tool/fixtures/demo_auth_repository.dart';

Future<SessionController> mountPreview(WidgetTester tester) async {
  final session = SessionController(SessionService(DemoAuthRepository()));
  await tester.pumpWidget(
    LuumExplorationPreview(
      controller: ExplorationPreviewController(),
      session: session,
    ),
  );
  await tester.pumpAndSettle();
  return session;
}

void main() {
  testWidgets('la cuenta real no muestra credenciales de demostración', (tester) async {
    final session = SessionController(SessionService(DemoAuthRepository()));
    await tester.pumpWidget(LuumExplorationPreview(
      controller: ExplorationPreviewController(),
      session: session,
      synthetic: false,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('header-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(SessionScreen), findsOneWidget);
    expect(find.textContaining('demo@example.test'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('visitante inicia en Inicio y navega sin autenticarse', (
    tester,
  ) async {
    final session = await mountPreview(tester);
    expect(session.profile, isNull);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SessionScreen), findsNothing);
    await tester.tap(find.byKey(const ValueKey('nav-mapa')));
    await tester.pumpAndSettle();
    expect(find.byType(MapScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-itinerarios')));
    await tester.pumpAndSettle();
    expect(find.byType(ItinerariesScreen), findsOneWidget);
    expect(session.profile, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('cuenta opcional conserva barra y permite regresar sin login', (
    tester,
  ) async {
    final session = await mountPreview(tester);
    await tester.tap(find.byKey(const ValueKey('header-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(SessionScreen), findsOneWidget);
    expect(find.byType(LuumNavigation), findsOneWidget);
    await tester.tap(find.text('Volver a explorar'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(session.profile, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('login y logout no condicionan la navegación pública', (
    tester,
  ) async {
    final session = await mountPreview(tester);
    await session.submit('demo@example.test', 'LuumDemo2026!');
    await tester.pump();
    expect(session.profile, isNotNull);
    await tester.tap(find.byKey(const ValueKey('header-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Tu perfil'), findsOneWidget);
    await session.logout();
    await tester.pumpAndSettle();
    expect(session.profile, isNull);
    expect(find.byType(SessionScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-mapa')));
    await tester.pumpAndSettle();
    expect(find.byType(MapScreen), findsOneWidget);
    expect(find.byType(SessionScreen), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
