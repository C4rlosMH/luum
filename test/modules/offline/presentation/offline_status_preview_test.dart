import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/offline/domain/entities/offline_catalog_status.dart';
import 'package:luum/modules/offline/presentation/controllers/offline_status_controller.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';

import '../../../../tool/fixtures/demo_auth_repository.dart';

const status = OfflineCatalogStatus(
  packageId: 'demo',
  systemName: 'Sistema de prueba',
  sectionName: 'Tramo de prueba',
  version: '2',
  previousVersion: '1',
  highestVersion: '2',
  zipBytes: 2048,
  placeCount: 1,
  stationCount: 2,
  mediaCount: 3,
);

void main() {
  test(
    'controlador limpia resultado anterior durante error y permite reintentar',
    () async {
      var calls = 0;
      final controller = OfflineStatusController(() async {
        calls++;
        if (calls == 2) {
          throw StateError('error de lectura');
        }
        return status;
      });
      addTearDown(controller.dispose);
      await controller.check();
      expect(controller.status, same(status));
      await controller.check();
      expect(controller.status, isNull);
      expect(controller.checked, isFalse);
      expect(controller.error, isNotNull);
      await controller.check();
      expect(controller.status, same(status));
      expect(controller.error, isNull);
    },
  );
  test('descarta respuesta después de disponer controlador', () async {
    final pending = Completer<OfflineCatalogStatus?>();
    final controller = OfflineStatusController(() => pending.future);
    final first = controller.check();
    await controller.check();
    controller.dispose();
    pending.complete(status);
    await first;
    expect(controller.status, isNull);
  });
  testWidgets('visitante comprueba el contenido desde configuración', (
    tester,
  ) async {
    final session = SessionController(SessionService(DemoAuthRepository()));
    var calls = 0;
    await tester.pumpWidget(
      LuumExplorationPreview(
        controller: ExplorationPreviewController(),
        session: session,
        loadOfflineStatus: () async {
          calls++;
          return status;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('header-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Contenido sin conexión'), findsOneWidget);
    final action = find.text('Comprobar contenido');
    await tester.ensureVisible(action);
    expect(action.hitTestable(), findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('Versión activa: 2'), findsOneWidget);
    expect(find.text('Lugares: 1 · Estaciones: 2'), findsOneWidget);
    expect(calls, 1);
    expect(session.profile, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
