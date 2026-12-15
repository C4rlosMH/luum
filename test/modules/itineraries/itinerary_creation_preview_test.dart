import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_operation.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_create_receipt.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/presentation/itinerary_account_preview.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  testWidgets('el borrador abre preparación y envío separados', (tester) async {
    final draft = ItineraryDraft(
      id: id(11),
      name: 'Viaje',
      stops: [DraftPlace(id: id(12), name: 'Lugar')],
    );
    var preparations = 0;
    var sends = 0;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xffffffff),
        builder: (context, _) => LuumTheme(
          palette: LuumPalette.light,
          child: SingleChildScrollView(
            child: ItineraryAccountPreview(
              loader: ({required bool refresh}) async => [],
              draftLoader: () async => [draft],
              draftSaver: (
                id, {
                required name,
                startDate,
                endDate,
                required stops,
              }) async => [draft],
              loadCreationStatus: (_) async => (pending: null, confirmed: null),
              stationOptions: (_) async => [
                (id: id(13), name: 'Estación de prueba'),
              ],
              prepareCreation: (value, selected) async {
                preparations++;
                expect(selected, {id(12): id(13)});
                return ItineraryCreateOperation(
                  operationId: id(14),
                  draft: value,
                  selections: [
                    ItineraryStopSelection(
                      poiId: id(12),
                      stationId: id(13),
                      stopId: id(15),
                    ),
                  ],
                );
              },
              sendCreation: (operation) async {
                sends++;
                expect(operation, id(14));
                return ItineraryCreateReceipt(
                  operationId: operation,
                  id: id(16),
                  version: '1',
                  replayed: false,
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Estado y sincronización');
    expect(preparations, 0);
    expect(sends, 0);
    expect(find.text('Enviar operación guardada'), findsNothing);
    await tap('Elegir: Estación de prueba');
    await tap('Preparar operación local');
    expect(preparations, 1);
    expect(sends, 0);
    await tap('Enviar operación guardada');
    expect(sends, 1);
    expect(find.text('Creación confirmada en Aura beh.'), findsOneWidget);
    expect(find.text('Enviar operación guardada'), findsNothing);
    expect(tester.takeException(), isNull);
    await tap('Volver a itinerarios');
    expect(find.text('Editar borrador'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
