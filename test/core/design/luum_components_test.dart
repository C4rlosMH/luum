import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_components.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';

Widget wrap(Widget child, {LuumPalette palette = LuumPalette.light}) =>
    WidgetsApp(
      color: palette.surface,
      builder: (context, _) => LuumTheme(
        palette: palette,
        child: Center(child: SizedBox(width: 320, child: child)),
      ),
    );

void main() {
  test('iconos originales seleccionan variantes existentes', () {
    expect(
      const LuumIcon(LuumGlyph.inicio, active: true).asset,
      'assets/icons/filled/inicio.svg',
    );
    expect(
      const LuumIcon(LuumGlyph.buscar, active: true).asset,
      'assets/icons/outline/buscar.svg',
    );
  });
  testWidgets('barra tiene BackdropFilter recortado', (tester) async {
    await tester.pumpWidget(
      wrap(
        LuumNavigation(selected: LuumDestination.inicio, onSelected: (_) {}),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ClipRRect),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    expect(find.byType(AnimatedAlign), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test('tinte activo translúcido y blur reducido en ambos temas', () {
    expect(LuumNavigationGlass.sigma, 5);
    expect(
      LuumNavigationGlass.selection(LuumPalette.light).a,
      closeTo(.26, .001),
    );
    expect(
      LuumNavigationGlass.selection(LuumPalette.dark).a,
      closeTo(.40, .001),
    );
    expect(
      LuumNavigationGlass.surface(LuumPalette.light).a,
      closeTo(.68, .001),
    );
    expect(LuumNavigationGlass.surface(LuumPalette.dark).a, closeTo(.60, .001));
  });
  test('variante de contraste conserva legibilidad sobre blanco y negro', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance();
      final y = b.computeLuminance();
      return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
    }

    for (final palette in [LuumPalette.light, LuumPalette.dark]) {
      for (final background in [
        const Color(0xFF000000),
        const Color(0xFFFFFFFF),
      ]) {
        final surface = Color.alphaBlend(
          LuumNavigationGlass.surface(palette, contrastSafe: true),
          background,
        );
        final active = Color.alphaBlend(
          LuumNavigationGlass.selection(palette),
          surface,
        );
        expect(contrast(palette.onSurface, surface), greaterThanOrEqualTo(4.5));
        expect(
          contrast(LuumNavigationGlass.selectionLabel(palette), active),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(LuumNavigationGlass.selectionIcon(palette), active),
          greaterThanOrEqualTo(3),
        );
      }
    }
  });
  test('vidrio preferido conserva contraste sobre superficies del tema', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance();
      final y = b.computeLuminance();
      return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
    }

    for (final p in [LuumPalette.light, LuumPalette.dark]) {
      for (final bg in [p.surface, p.surfaceContainer, p.surfaceDim]) {
        final surface = Color.alphaBlend(LuumNavigationGlass.surface(p), bg);
        final active = Color.alphaBlend(
          LuumNavigationGlass.selection(p),
          surface,
        );
        expect(contrast(p.onSurface, surface), greaterThanOrEqualTo(4.5));
        expect(
          contrast(LuumNavigationGlass.selectionLabel(p), active),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(LuumNavigationGlass.selectionIcon(p), active),
          greaterThanOrEqualTo(3),
        );
      }
      expect(
        LuumNavigationGlass.surface(p, contrastSafe: true).a,
        closeTo(.78, .001),
      );
    }
  });
  testWidgets('navegación emite destino seleccionado', (tester) async {
    LuumDestination? selection;
    await tester.pumpWidget(
      wrap(
        LuumNavigation(
          selected: LuumDestination.inicio,
          onSelected: (value) => selection = value,
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('nav-mapa')));
    expect(selection, LuumDestination.mapa);
  });
  testWidgets('buscador emite texto y permite limpiar', (tester) async {
    var value = '';
    await tester.pumpWidget(wrap(LuumSearchBar(onChanged: (v) => value = v)));
    await tester.enterText(find.byType(EditableText), 'maya');
    await tester.pump();
    expect(value, 'maya');
    await tester.tap(find.text('×'));
    await tester.pump();
    expect(value, isEmpty);
  });
  testWidgets('encabezado utiliza marca y acción de tema', (tester) async {
    var toggled = false;
    await tester.pumpWidget(
      wrap(
        LuumHeader(
          territory: 'Territorio',
          dark: false,
          onToggleTheme: () => toggled = true,
        ),
      ),
    );
    expect(find.byType(LuumWordmark), findsOneWidget);
    await tester.tap(find.byType(LuumAction));
    expect(toggled, isTrue);
  });
  testWidgets('vista sin catálogo navega y cambia tema', (tester) async {
    await tester.pumpWidget(
      LuumExplorationPreview(controller: ExplorationPreviewController()),
    );
    expect(find.text('No hay catálogo activo.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-mapa')));
    await tester.pumpAndSettle();
    expect(find.text('Cartografía aún no disponible'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-itinerarios')));
    await tester.pumpAndSettle();
    expect(find.text('Planea tu próxima visita'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(LuumHeader),
        matching: find.byType(LuumAction),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(LuumNavigation));
    expect(LuumTheme.of(context), LuumPalette.dark);
    expect(tester.takeException(), isNull);
  });
}
