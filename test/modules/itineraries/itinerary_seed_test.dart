import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/itineraries/domain/entities/itinerary_draft.dart';
import 'package:luum/modules/itineraries/presentation/itinerary_account_preview.dart';

void main() {
  final place = DraftPlace(
    id: '00000000-0000-4000-8000-000000000001',
    name: 'Lugar de prueba',
  );
  for (final existing in [false, true]) {
    testWidgets(
      'ficha precarga una parada sin duplicados (existente: $existing)',
      (tester) async {
        final drafts = <ItineraryDraft>[
          if (existing)
            ItineraryDraft(
              id: '00000000-0000-4000-8000-000000000002',
              name: 'Viaje',
              stops: [place],
            ),
        ];
        DraftPlace? seed = place;
        List<DraftPlace>? saved;
        var consumed = 0;
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xffffffff),
            builder: (context, _) => LuumTheme(
              palette: LuumPalette.light,
              child: StatefulBuilder(
                builder: (context, setState) => SingleChildScrollView(
                  child: ItineraryAccountPreview(
                    loader: ({required bool refresh}) async => [],
                    draftLoader: () async => drafts,
                    initialPlace: seed,
                    onConsumeInitialPlace: () => setState(() {
                      seed = null;
                      consumed++;
                    }),
                    draftSaver:
                        (
                          id, {
                          required name,
                          startDate,
                          endDate,
                          required stops,
                        }) async {
                          saved = stops;
                          return drafts;
                        },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final open = find.text(
          existing ? 'Editar borrador' : 'Nuevo itinerario',
        );
        await tester.ensureVisible(open);
        await tester.tap(open);
        await tester.pumpAndSettle();
        expect(consumed, 1);
        expect(saved, isNull);
        expect(find.text('1. Lugar de prueba'), findsOneWidget);
        if (!existing) {
          await tester.enterText(
            find.byType(EditableText).first,
            'Viaje nuevo',
          );
        }
        final save = find.text('Guardar borrador');
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(saved!.map((p) => p.id), [place.id]);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
