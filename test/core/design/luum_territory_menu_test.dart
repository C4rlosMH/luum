import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/components/luum_header.dart';
import 'package:luum/core/design/components/luum_search_bar.dart';
import 'package:luum/core/design/components/luum_territory_menu.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';

void main() {
  for (final palette in [LuumPalette.light, LuumPalette.dark]) {
    testWidgets(
      'selector territorial delega y no reabre búsqueda (${palette == LuumPalette.dark})',
      (tester) async {
        String? selected;
        var calls = 0;
        var query = '';
        final signal = ValueNotifier<int>(0);
        await tester.pumpWidget(
          WidgetsApp(
            color: palette.surface,
            builder: (context, child) => LuumTheme(
              palette: palette,
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 320,
                  child: StatefulBuilder(
                    builder: (context, setState) => LuumHeader(
                      territory: selected == null
                          ? 'Todo el territorio'
                          : 'Municipio',
                      dark: palette == LuumPalette.dark,
                      onToggleTheme: () {},
                      collapseSearchOn: signal,
                      territoryOptions: const {'m': 'Municipio'},
                      selectedTerritory: selected,
                      onSelectTerritory: (id) => setState(() {
                        selected = id;
                        calls++;
                      }),
                      search: LuumSearchBar(
                        initialValue: query,
                        autofocus: true,
                        onChanged: (value) => setState(() => query = value),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final toggle = find.byKey(const ValueKey('header-territory-toggle'));
        final search = find.byKey(const ValueKey('header-search-toggle'));
        expect(toggle.hitTestable(), findsOneWidget);
        await tester.tap(search);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText), 'Palenque');
        await tester.pump();
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(find.byType(EditableText), findsNothing);
        expect(find.byType(LuumTerritoryMenu), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('territory-m')));
        await tester.pumpAndSettle();
        expect(selected, 'm');
        expect(calls, 1);
        expect(find.byType(LuumTerritoryMenu), findsNothing);
        expect(find.byType(EditableText), findsNothing);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        signal.value++;
        await tester.pumpAndSettle();
        expect(find.byType(LuumTerritoryMenu), findsNothing);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('territory-all')));
        await tester.pumpAndSettle();
        expect(selected, isNull);
        expect(calls, 2);
        await tester.tap(search);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          'Palenque',
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        signal.dispose();
      },
    );
  }
}
