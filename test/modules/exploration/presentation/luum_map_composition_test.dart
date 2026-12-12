import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/components/luum_header.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/core/design/components/luum_navigation.dart';
import 'package:luum/modules/exploration/presentation/components/luum_map_context_sheet.dart';
import 'package:luum/modules/exploration/presentation/components/luum_rail_map.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';

import 'exploration_preview_controller_test.dart' show FakeMapRepository, FakeRepository, mapPage, page;

Future<ExplorationPreviewController> mountMap(WidgetTester tester, {FakeRepository? repository}) async {
  final controller = ExplorationPreviewController(
    repository: repository,
    initialHome: page('Lugar real de prueba'),
    initialViewport: mapPage('Lugar real de prueba'),
  )..selectDestination(LuumDestination.mapa);
  await tester.pumpWidget(LuumExplorationPreview(controller: controller));
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('mapa conserva cabecera y barra; panel no invade navegación', (tester) async {
    await mountMap(tester);
    final sheet = find.byType(LuumMapContextSheet);
    expect(find.byType(LuumHeader), findsOneWidget);
    expect(find.byType(LuumNavigation), findsOneWidget);
    expect(tester.getRect(sheet).bottom, lessThanOrEqualTo(tester.getRect(find.byType(LuumNavigation)).top));
    expect(find.text('1 lugares · 0 estaciones · 0 tramos cargados'), findsOneWidget);
    await tester.tap(find.text('Filtros y lista'));
    await tester.pumpAndSettle();
    expect(find.text('Instantánea 1 · página cargada'), findsOneWidget);
    expect(tester.getRect(sheet).bottom, lessThanOrEqualTo(tester.getRect(find.byType(LuumNavigation)).top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('visor local permite zoom, retorno y selección por ID', (tester) async {
    final repository = FakeRepository();
    await mountMap(tester, repository: repository);
    final viewer = find.byType(InteractiveViewer);
    final camera = tester.widget<InteractiveViewer>(viewer).transformationController!;
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    expect(camera.value.getMaxScaleOnAxis(), greaterThan(1));
    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();
    expect(camera.value.getMaxScaleOnAxis(), 1);
    // A single point in this fixture is at the centre of the fitted viewport.
    await tester.tapAt(tester.getCenter(viewer));
    await tester.pumpAndSettle();
    final sheet = find.byType(LuumMapContextSheet);
    expect(tester.widget<LuumMapContextSheet>(sheet).selected?.id, 'poi');
    final open = find.text('Abrir ficha');
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(repository.details, ['poi']);
  });

  testWidgets('mapa se monta bajo demanda y conserva cámara al cambiar pestañas', (tester) async {
    final controller = ExplorationPreviewController(
      initialHome: page('Lugar real de prueba'),
      initialViewport: mapPage('Lugar real de prueba'),
    );
    await tester.pumpWidget(LuumExplorationPreview(controller: controller));
    await tester.pumpAndSettle();
    final viewer = find.byType(LuumRailMap);
    final retained = find.byType(LuumRailMap, skipOffstage: false);
    expect(retained, findsNothing);
    Future<void> navigate(String name) async {
      await tester.tap(find.byKey(ValueKey('nav-$name')));
      await tester.pumpAndSettle();
    }
    await navigate('mapa');
    final state = tester.state(viewer);
    final camera = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer)).transformationController!;
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    final zoom = camera.value.getMaxScaleOnAxis();
    expect(zoom, greaterThan(1));
    await tester.tap(find.text('Filtros y lista'));
    await tester.pumpAndSettle();
    for (final destination in ['inicio', 'itinerarios']) {
      await navigate(destination);
      expect(viewer, findsNothing);
      expect(tester.state(retained), same(state));
      await navigate('mapa');
      expect(tester.state(viewer), same(state));
      expect(camera.value.getMaxScaleOnAxis(), zoom);
      expect(tester.widget<LuumMapContextSheet>(find.byType(LuumMapContextSheet)).expanded, isTrue);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('mapa retenido descarta la geometría anterior al cambiar viewport', (tester) async {
    final repository = FakeMapRepository();
    final controller = ExplorationPreviewController(
      mapRepository: repository,
      initialBounds: GeoBounds(west: -96, south: 13, east: -84, north: 24),
      initialHome: page('Lugar original'),
      initialViewport: mapPage('Lugar original'),
    )..selectDestination(LuumDestination.mapa);
    await tester.pumpWidget(LuumExplorationPreview(controller: controller));
    await tester.pumpAndSettle();
    final retained = find.byType(LuumRailMap, skipOffstage: false);
    final oldState = tester.state(retained);
    controller.selectDestination(LuumDestination.inicio);
    controller.refreshMap();
    await tester.pump();
    expect(retained, findsNothing);
    repository.pending.single.complete(mapPage('Lugar actualizado'));
    await tester.pumpAndSettle();
    controller.selectDestination(LuumDestination.mapa);
    await tester.pumpAndSettle();
    expect(tester.state(retained), isNot(same(oldState)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('panel se adapta a una pantalla móvil corta', (tester) async {
    tester.view.physicalSize = const Size(360, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mountMap(tester);
    expect(find.byType(LuumRailMap), findsOneWidget);
    await tester.tap(find.text('Filtros y lista'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
