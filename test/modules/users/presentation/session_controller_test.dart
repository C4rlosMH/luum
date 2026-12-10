import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';

import '../../../../tool/fixtures/demo_auth_repository.dart';

void main() {
  test(
    'registro conserva anonimato y login muestra perfil sin token',
    () async {
      final controller = SessionController(
        SessionService(DemoAuthRepository()),
      );
      addTearDown(controller.dispose);
      controller.toggleRegistration();
      await controller.submit('demo@example.test', 'LuumDemo2026!');
      expect(controller.registering, isFalse);
      expect(controller.profile, isNull);
      expect(controller.message, contains('Solicitud aceptada'));
      await controller.submit('demo@example.test', 'LuumDemo2026!');
      expect(controller.profile?.email, 'demo@example.test');
      await controller.logout();
      expect(controller.profile, isNull);
      expect(controller.message, 'Sesión cerrada.');
    },
  );
  test('credenciales erróneas no abren sesión ni exponen contraseña', () async {
    final controller = SessionController(SessionService(DemoAuthRepository()));
    addTearDown(controller.dispose);
    await controller.submit('demo@example.test', 'wrong-secret');
    expect(controller.profile, isNull);
    expect(controller.message, 'Credenciales o sesión no válidas.');
    expect(controller.busy, isFalse);
  });
}
