import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/components/luum_navigation.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/map/luum_map_policy.dart';
import 'package:luum/modules/exploration/presentation/components/luum_catalog_map.dart';

void main() {
  test('continuidad solo entre las dos bases explicitas', () {
    for (final from in LuumMapMode.values) {
      for (final to in LuumMapMode.values) {
        final expected =
            (from == LuumMapMode.online && to == LuumMapMode.satellite) ||
            (from == LuumMapMode.satellite && to == LuumMapMode.online);
        expect(LuumMapPolicy.preservesContext(from, to), expected);
      }
    }
  });

  test('captura conserva centro, zoom y orientacion', () {
    expect(
      LuumMapPolicy.captureCamera(
        longitude: -89.45,
        latitude: 20.65,
        zoom: 9.5,
        bearing: 35,
      ),
      (longitude: -89.45, latitude: 20.65, zoom: 9.5, bearing: 35.0),
    );
  });

  test('captura acota zoom y normaliza orientacion', () {
    final camera = LuumMapPolicy.captureCamera(
      longitude: -89.45,
      latitude: 20.65,
      zoom: 40,
      bearing: -90,
    );
    expect(camera!.zoom, LuumMapPolicy.maxZoom);
    expect(camera.bearing, 270);
    expect(
      LuumMapPolicy.captureCamera(
        longitude: -89.45,
        latitude: 20.65,
        zoom: -1,
        bearing: 720,
      )!.zoom,
      LuumMapPolicy.minZoom,
    );
  });

  test('descarta camaras fuera del piloto o no finitas', () {
    for (final longitude in [-99.0, double.nan, double.infinity]) {
      expect(
        LuumMapPolicy.captureCamera(
          longitude: longitude,
          latitude: 20.65,
          zoom: 9,
          bearing: 0,
        ),
        isNull,
      );
    }
    expect(
      LuumMapPolicy.captureCamera(
        longitude: -89.45,
        latitude: double.nan,
        zoom: 9,
        bearing: 0,
      ),
      isNull,
    );
    expect(
      LuumMapPolicy.captureCamera(
        longitude: -89.45,
        latitude: 20.65,
        zoom: double.infinity,
        bearing: 0,
      ),
      isNull,
    );
    expect(
      LuumMapPolicy.captureCamera(
        longitude: -89.45,
        latitude: 20.65,
        zoom: 9,
        bearing: double.nan,
      ),
      isNull,
    );
  });

  test('fallo de satélite degrada a referencias locales sin reactivar red', () {
    expect(
      LuumMapPolicy.afterFailure(LuumMapMode.satellite),
      LuumMapMode.local,
    );
    expect(LuumMapPolicy.afterFailure(LuumMapMode.local), LuumMapMode.vector);
    expect(LuumMapPolicy.defaultMode, LuumMapMode.online);
  });

  test(
    'modo ráster conserva su selección de sesión y admite retorno explícito',
    () {
      final controller = ExplorationPreviewController();
      addTearDown(controller.dispose);
      controller.selectMapMode(LuumMapMode.satellite);
      controller.selectDestination(LuumDestination.inicio);
      controller.selectDestination(LuumDestination.mapa);
      expect(controller.mapMode, LuumMapMode.satellite);
      controller.selectMapMode(LuumMapMode.online);
      expect(controller.mapMode, LuumMapMode.online);
    },
  );

  test('sin configuración QA no se abre un archivo ráster', () {
    expect(LuumCatalogMap.prepareSatellite(), isNull);
  });

  test('online por defecto; la degradación no reactiva la red', () {
    expect(LuumMapPolicy.defaultMode, LuumMapMode.online);
    expect(LuumMapPolicy.afterFailure(LuumMapMode.online), LuumMapMode.local);
    expect(LuumMapPolicy.afterFailure(LuumMapMode.local), LuumMapMode.vector);
    expect(LuumMapPolicy.afterFailure(LuumMapMode.vector), LuumMapMode.vector);
  });

  test('límites incluyen extremos del inventario y excluyen regiones lejanas', () {
    // Extremos del inventario O02.06: no sustituyen la prueba nativa de cámara.
    expect(LuumMapPolicy.contains(-91.9793701, 17.29970806), isTrue);
    expect(LuumMapPolicy.contains(-86.8717556, 21.028297), isTrue);
    expect(LuumMapPolicy.contains(-99.13, 19.43), isFalse);
    expect(LuumMapPolicy.contains(-95.37, 29.76), isFalse);
    expect(LuumMapPolicy.clampZoom(0), LuumMapPolicy.minZoom);
    expect(LuumMapPolicy.clampZoom(22), LuumMapPolicy.maxZoom);
    expect(LuumMapPolicy.clampZoom(8.5), 8.5);
    expect(LuumMapPolicy.fitMaxZoom, lessThanOrEqualTo(LuumMapPolicy.maxZoom));
  });

  test('modo local se mantiene al navegar durante la sesión', () {
    final controller = ExplorationPreviewController();
    addTearDown(controller.dispose);
    expect(controller.mapMode, LuumMapMode.online);
    controller.selectMapMode(LuumMapMode.local);
    controller.selectDestination(LuumDestination.inicio);
    controller.selectDestination(LuumDestination.mapa);
    expect(controller.mapMode, LuumMapMode.local);
    controller.selectMapMode(LuumMapMode.online);
    expect(controller.mapMode, LuumMapMode.online);
  });
}
