import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/modules/exploration/application/catalog_map_repository.dart';
import 'package:luum/modules/exploration/application/catalog_browse_repository.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/active_catalog_reader.dart';

CatalogHome page(String name) => (
  places: ActivePlacesPage(
    packageId: 'p',
    version: '1',
    places: [
      ActivePlace(
        id: 'poi',
        slug: 'poi',
        name: name,
        municipalityId: 'm',
        categoryId: 'c',
        accessStatus: 'pendiente',
        longitude: 0,
        latitude: 0,
      ),
    ],
  ),
  categories: ActiveCatalogPage<ActiveCategory>(
    packageId: 'p',
    version: '1',
    items: [(id: 'c', parentId: null, slug: 'c', name: 'Categoría')],
  ),
  municipalities: ActiveCatalogPage<ActiveMunicipality>(
    packageId: 'p',
    version: '1',
    items: [
      (
        id: 'm',
        code: '1',
        name: 'Municipio',
        stateId: 's',
        stateCode: '1',
        stateName: 'Estado',
      ),
    ],
  ),
);

class FakeRepository implements CatalogBrowseRepository {
  final requests = <String?>[];
  final pending = <Completer<CatalogHome>>[];
  final details = <String>[];
  @override
  Future<CatalogHome> home({
    required String query,
    String? categoryId,
    String? municipalityId,
    required int limit,
    required int offset,
  }) {
    requests.add(categoryId);
    final result = Completer<CatalogHome>();
    pending.add(result);
    return result.future;
  }

  @override
  Future<CatalogDetail?> detail(String poiId) async {
    details.add(poiId);
    return null;
  }
}

CatalogViewport mapPage(String name) => (
  places: page(name).places,
  stations: ActiveCatalogPage<ActiveStation>(
    packageId: 'p',
    version: '1',
    items: [],
  ),
  section: ActiveCatalogPage<ActiveSectionGeometry>(
    packageId: 'p',
    version: '1',
    items: [],
  ),
);

class FakeMapRepository implements CatalogMapRepository {
  final categories = <String?>[];
  final pending = <Completer<CatalogViewport>>[];
  @override
  Future<CatalogViewport> viewport(
    GeoBounds bounds, {
    String? categoryId,
    String? municipalityId,
  }) {
    categories.add(categoryId);
    final result = Completer<CatalogViewport>();
    pending.add(result);
    return result.future;
  }
}

void main() {
  test(
    'intenciones sucesivas se serializan y no aplican la respuesta anterior',
    () async {
      final repo = FakeRepository();
      final c = ExplorationPreviewController(
        repository: repo,
        initialHome: page('Inicial'),
      );
      addTearDown(c.dispose);
      c.selectCategory('a');
      await Future<void>.delayed(Duration.zero);
      c.selectCategory('b');
      expect(repo.requests, ['a']);
      repo.pending.first.complete(page('Obsoleto'));
      await Future<void>.delayed(Duration.zero);
      expect(repo.requests, ['a', 'b']);
      expect(c.home!.places.single.name, 'Inicial');
      repo.pending.last.complete(page('Vigente'));
      await c.drained;
      expect(c.home!.places.single.name, 'Vigente');
      expect(c.loading, isFalse);
    },
  );
  test(
    'snapshot retirado bloquea lecturas y elimina proyecciones previas',
    () async {
      final repo = FakeRepository();
      final c = ExplorationPreviewController(
        repository: repo,
        initialHome: page('Inicial'),
      );
      addTearDown(c.dispose);
      c.selectCategory('a');
      await Future<void>.delayed(Duration.zero);
      repo.pending.single.completeError(const ActiveSnapshotChanged('p', 'q'));
      await c.drained;
      expect(c.home, isNull);
      expect(c.canRead, isFalse);
      expect(c.error, contains('catálogo cambió'));
      c.retry();
      expect(repo.requests.length, 1);
    },
  );
  test(
    'ficha se consulta por identificador, no por posición de página',
    () async {
      final repo = FakeRepository();
      final c = ExplorationPreviewController(
        repository: repo,
        initialHome: page('Inicial'),
      );
      addTearDown(c.dispose);
      c.openPlace('poi');
      await c.drained;
      expect(repo.details, ['poi']);
      expect(c.error, contains('ficha'));
      expect(c.detail, isNull);
    },
  );
  test(
    'dispose invalida respuesta pendiente y permite drenar el trabajo',
    () async {
      final repo = FakeRepository();
      final c = ExplorationPreviewController(
        repository: repo,
        initialHome: page('Inicial'),
      );
      c.selectCategory('a');
      await Future<void>.delayed(Duration.zero);
      c.dispose();
      repo.pending.single.complete(page('Tardío'));
      await c.drained;
      expect(c.home!.places.single.name, 'Inicial');
    },
  );
  test(
    'mapa descarta consultas anteriores y conserva filtros de Inicio',
    () async {
      final map = FakeMapRepository();
      final c = ExplorationPreviewController(
        mapRepository: map,
        initialHome: page('Inicio'),
        initialBounds: GeoBounds(west: -91, south: 16, east: -89, north: 18),
      );
      addTearDown(c.dispose);
      c.selectMapCategory('a');
      await Future<void>.delayed(Duration.zero);
      c.selectMapCategory('b');
      map.pending.first.complete(mapPage('Anterior'));
      await Future<void>.delayed(Duration.zero);
      expect(map.categories, ['a', 'b']);
      expect(c.viewport, isNull);
      map.pending.last.complete(mapPage('Actual'));
      await c.drained;
      expect(c.viewport!.places.places.single.name, 'Actual');
      expect(c.home!.places.single.name, 'Inicio');
      expect(c.category, isNull);
      expect(c.mapCategory, 'b');
      expect(c.mapLoading, isFalse);
    },
  );
  test('Inicio y mapa comparten la cola de lectura', () async {
    final map = FakeMapRepository();
    final repo = FakeRepository();
    final c = ExplorationPreviewController(
      repository: repo,
      mapRepository: map,
      initialHome: page('Inicio'),
      initialBounds: GeoBounds(west: -91, south: 16, east: -89, north: 18),
    );
    addTearDown(c.dispose);
    c.selectCategory('a');
    await Future<void>.delayed(Duration.zero);
    c.refreshMap();
    await Future<void>.delayed(Duration.zero);
    expect(map.pending, isEmpty);
    repo.pending.single.complete(page('Actualizado'));
    await Future<void>.delayed(Duration.zero);
    map.pending.single.complete(mapPage('Mapa'));
    await c.drained;
    expect(c.home!.places.single.name, 'Actualizado');
    expect(c.viewport!.places.places.single.name, 'Mapa');
  });
  test('snapshot obsoleto en mapa invalida ambas lecturas', () async {
    final map = FakeMapRepository();
    final c = ExplorationPreviewController(
      repository: FakeRepository(),
      mapRepository: map,
      initialHome: page('Inicio'),
      initialBounds: GeoBounds(west: -91, south: 16, east: -89, north: 18),
    );
    addTearDown(c.dispose);
    c.refreshMap();
    await Future<void>.delayed(Duration.zero);
    map.pending.single.completeError(const ActiveSnapshotChanged('p', 'q'));
    await c.drained;
    expect(c.home, isNull);
    expect(c.viewport, isNull);
    expect(c.canRead, isFalse);
    expect(c.canReadMap, isFalse);
    expect(c.mapLoading, isFalse);
    expect(c.mapError, contains('catálogo cambió'));
  });
}
