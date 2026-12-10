import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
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
}
