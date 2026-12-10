import 'package:flutter/rendering.dart' show RenderSliver;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/components/luum_header.dart';
import 'package:luum/core/design/components/luum_search_bar.dart';
import 'package:luum/core/design/layout/luum_floating_header_scroll.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';

Widget frame(
  LuumPalette palette,
  Widget header, {
  VoidCallback? onScrollAway,
}) => WidgetsApp(
  color: palette.surface,
  builder: (context, child) => LuumTheme(
    palette: palette,
    child: LuumFloatingHeaderScroll(
      header: header,
      background: palette.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      onScrollAway: onScrollAway,
      children: List.generate(
        30,
        (i) => SizedBox(height: 100, child: Text('Lugar $i')),
      ),
    ),
  ),
);

// A fully hidden sliver is not onstage. Inspect its actual render geometry
// without dropping the sliver from the finder when its paint extent is zero.
double headerPaint(WidgetTester tester) => tester
    .renderObject<RenderSliver>(
      find.byType(SliverFloatingHeader, skipOffstage: false),
    )
    .geometry!
    .paintExtent;

void main() {
  for (final palette in [LuumPalette.light, LuumPalette.dark]) {
    final theme = palette == LuumPalette.dark ? 'oscuro' : 'claro';
    testWidgets('header libera espacio y vuelve al invertir scroll ($theme)', (
      tester,
    ) async {
      await tester.pumpWidget(
        frame(palette, const SizedBox(height: 100, child: Text('Encabezado'))),
      );
      await tester.pumpAndSettle();
      expect(headerPaint(tester), closeTo(100, 1));
      final scroll = find.byType(CustomScrollView);
      await tester.drag(scroll, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(headerPaint(tester), closeTo(0, 1));
      await tester.drag(scroll, const Offset(0, 180));
      await tester.pumpAndSettle();
      expect(headerPaint(tester), closeTo(100, 1));
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
        greaterThan(0),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('lupa abre, scroll contrae y consulta persiste ($theme)', (
      tester,
    ) async {
      final signal = ValueNotifier<int>(0);
      var query = '';
      await tester.pumpWidget(
        frame(
          palette,
          StatefulBuilder(
            builder: (context, setState) => LuumHeader(
              territory: 'Territorio',
              dark: palette == LuumPalette.dark,
              onToggleTheme: () {},
              collapseSearchOn: signal,
              search: LuumSearchBar(
                initialValue: query,
                autofocus: true,
                onChanged: (value) => setState(() => query = value),
              ),
            ),
          ),
          onScrollAway: () => signal.value++,
        ),
      );
      await tester.pumpAndSettle();
      final toggle = find.byKey(const ValueKey('header-search-toggle'));
      final field = find.byType(EditableText, skipOffstage: false);
      expect(toggle.hitTestable(), findsOneWidget);
      expect(field, findsNothing);
      final collapsedHeight = headerPaint(tester);
      expect(toggle.hitTestable(), findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(field, findsOneWidget);
      expect(headerPaint(tester), greaterThan(collapsedHeight));
      await tester.enterText(field, 'Palenque');
      await tester.pump();
      expect(query, 'Palenque');
      final scroll = find.byType(CustomScrollView);
      await tester.drag(scroll, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(headerPaint(tester), closeTo(0, 1));
      expect(field, findsNothing);
      await tester.drag(scroll, const Offset(0, 180));
      await tester.pumpAndSettle();
      expect(headerPaint(tester), closeTo(collapsedHeight, 1));
      expect(toggle.hitTestable(), findsOneWidget);
      expect(field, findsNothing);
      expect(query, 'Palenque');
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.pixels, greaterThan(position.minScrollExtent));
      expect(toggle.hitTestable(), findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(position.pixels, closeTo(position.minScrollExtent, 1));
      expect(headerPaint(tester), greaterThan(collapsedHeight));
      expect(field.hitTestable(), findsOneWidget);
      expect(tester.widget<EditableText>(field).controller.text, 'Palenque');
      expect(toggle.hitTestable(), findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(query, 'Palenque');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      signal.dispose();
    });
  }
}
