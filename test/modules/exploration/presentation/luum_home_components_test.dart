import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/components/luum_header.dart';
import 'package:luum/core/design/components/luum_wordmark.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/exploration/presentation/components/luum_home_filters.dart';
import 'package:luum/modules/exploration/presentation/components/luum_place_card.dart';
import 'package:luum/modules/exploration/presentation/components/luum_places_section.dart';
import 'package:luum/modules/exploration/presentation/components/luum_results_pagination.dart';
import 'package:luum/modules/exploration/presentation/components/luum_image_placeholder.dart';
import 'package:luum/modules/exploration/presentation/models/exploration_view_data.dart';

Widget wrap(Widget child, {LuumPalette palette = LuumPalette.light}) =>
    WidgetsApp(
      color: palette.surface,
      builder: (context, _) => LuumTheme(
        palette: palette,
        child: Center(child: SizedBox(width: 320, child: child)),
      ),
    );

void main() {
  testWidgets('header utiliza únicamente el isotipo original en ambos temas', (
    tester,
  ) async {
    for (final palette in [LuumPalette.light, LuumPalette.dark]) {
      await tester.pumpWidget(
        wrap(
          LuumHeader(
            territory: 'Balancán',
            dark: palette == LuumPalette.dark,
            onToggleTheme: () {},
          ),
          palette: palette,
        ),
      );
      expect(
        tester.widget<LuumWordmark>(find.byType(LuumWordmark)).isotype,
        isTrue,
      );
      expect(
        find.descendant(
          of: find.byType(LuumWordmark),
          matching: find.byType(SvgPicture),
        ),
        findsOneWidget,
      );
      expect(find.text('Balancán'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('tarjeta editorial y compacta reutilizan datos y acción', (
    tester,
  ) async {
    const PlaceCardData place = (
      id: 'poi',
      name: 'Lugar de prueba',
      contextLabel: 'Cultura · Municipio',
      access: 'pendiente',
      thumbnail: null,
      cover: null,
    );
    String? selected;
    for (final featured in [true, false]) {
      await tester.pumpWidget(
        wrap(
          LuumPlaceCard(
            place: place,
            featured: featured,
            onOpen: (id) => selected = id,
          ),
        ),
      );
      expect(find.text(place.name), findsOneWidget);
      expect(find.byType(LuumImagePlaceholder), findsOneWidget);
      await tester.tap(find.text('Consultar ficha →'));
      expect(selected, 'poi');
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('toda la tarjeta abre la ficha, incluida la imagen de reserva', (
    tester,
  ) async {
    const PlaceCardData place = (
      id: 'poi',
      name: 'Lugar de prueba',
      contextLabel: 'Cultura · Municipio',
      access: 'pendiente',
      thumbnail: null,
      cover: null,
    );
    String? selected;
    await tester.pumpWidget(
      wrap(
        LuumPlaceCard(
          place: place,
          featured: true,
          onOpen: (id) => selected = id,
        ),
      ),
    );
    await tester.tap(find.byType(LuumImagePlaceholder));
    expect(selected, 'poi');
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'resultados filtrados usan tarjeta compacta y ocultan siguiente si no existe',
    (tester) async {
      const PlaceCardData place = (
        id: 'poi',
        name: 'Lugar de prueba',
        contextLabel: 'Cultura · Municipio',
        access: 'pendiente',
        thumbnail: null,
        cover: null,
      );
      await tester.pumpWidget(
        wrap(
          LuumPlacesSection(
            places: const [place],
            loading: false,
            error: null,
            canRead: true,
            onOpen: (_) {},
            onRetry: () {},
            hasPrevious: false,
            hasNext: false,
            onPrevious: () {},
            onNext: () {},
            offset: 0,
            editorial: false,
          ),
        ),
      );
      expect(
        tester.widget<LuumPlaceCard>(find.byType(LuumPlaceCard)).featured,
        isFalse,
      );
      expect(find.text('Siguiente'), findsNothing);
      expect(find.text('Resultados 1–1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('paginación comunica rango y delega navegación', (tester) async {
    var next = 0;
    var previous = 0;
    await tester.pumpWidget(
      wrap(
        LuumResultsPagination(
          count: 3,
          offset: 50,
          hasPrevious: true,
          hasNext: true,
          onPrevious: () => previous++,
          onNext: () => next++,
        ),
      ),
    );
    expect(find.text('Resultados 51–53'), findsOneWidget);
    await tester.tap(find.text('Anterior'));
    await tester.tap(find.text('Siguiente'));
    expect(previous, 1);
    expect(next, 1);
  });
  testWidgets('filtro de Inicio delega la selección, sin acceso a datos', (
    tester,
  ) async {
    String? category;
    await tester.pumpWidget(
      wrap(
        LuumHomeFilters(
          categories: const [(id: 'c', label: 'Cultura')],
          municipalities: const [],
          category: null,
          municipality: null,
          onCategory: (value) => category = value,
          onMunicipality: (_) {},
        ),
      ),
    );
    await tester.tap(find.text('Cultura'));
    expect(category, 'c');
  });
}
