import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_summary.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';

void main() {
  testWidgets(
    'itinerarios opcionales, copia de cuenta y salida sin fuga visual',
    (tester) async {
      final session = SessionController(SessionService(DemoAuthRepository()));
      var loads = 0;
      await tester.pumpWidget(
        LuumExplorationPreview(
          controller: ExplorationPreviewController(),
          session: session,
          loadItineraries: ({required bool refresh}) async {
            loads++;
            return [
              ItinerarySummary(
                id: '00000000-0000-4000-8000-000000000080',
                name: 'Plan privado',
                startDate: null,
                endDate: null,
                version: '1',
              ),
            ];
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-itinerarios')));
      await tester.pumpAndSettle();
      expect(find.text('Ir a mi cuenta'), findsOneWidget);
      expect(loads, 0);
      await session.submit('demo@example.test', 'LuumDemo2026!');
      await tester.pumpAndSettle();
      expect(find.text('Plan privado'), findsOneWidget);
      expect(loads, 1);
      await session.logout();
      await tester.pumpAndSettle();
      expect(find.text('Plan privado'), findsNothing);
      expect(find.text('Ir a mi cuenta'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('editor local crea un borrador y lo oculta al cerrar sesión', (
    tester,
  ) async {
    final session = SessionController(SessionService(DemoAuthRepository()));
    final drafts = <ItineraryDraft>[];
    await tester.pumpWidget(
      LuumExplorationPreview(
        controller: ExplorationPreviewController(),
        session: session,
        loadItineraries: ({required bool refresh}) async => [],
        loadItineraryDrafts: () async => List.of(drafts),
        saveItineraryDraft:
            (id, {required name, startDate, endDate, required stops}) async {
              drafts.add(
                ItineraryDraft(
                  id: '00000000-0000-4000-8000-000000000080',
                  name: name,
                  startDate: startDate,
                  endDate: endDate,
                  stops: stops,
                ),
              );
              return List.of(drafts);
            },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-itinerarios')));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo itinerario'), findsNothing);
    await session.submit('demo@example.test', 'LuumDemo2026!');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo itinerario'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, 'Mi borrador');
    final save = find.text('Guardar borrador');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(drafts.single.name, 'Mi borrador');
    expect(find.text('Mi borrador'), findsOneWidget);
    await session.logout();
    await tester.pumpAndSettle();
    expect(find.text('Mi borrador'), findsNothing);
    expect(find.text('Ir a mi cuenta'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
