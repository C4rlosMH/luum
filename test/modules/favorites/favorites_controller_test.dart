import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/favorites/presentation/controllers/favorites_controller.dart';
import 'package:luum/modules/sync/domain/entities/pending_favorite_operation.dart';

final row = FavoriteRecord(
  id: '00000000-0000-4000-8000-000000000101',
  poiId: '00000000-0000-4000-8000-000000000102',
  eventId: null,
  version: '1',
  deleted: true,
);
void main() {
  test('el controlador distingue copia ausente y oculta tombstones', () async {
    final controller = FavoritesController(
      ({required bool refresh}) async => refresh ? [row] : null,
    );
    addTearDown(controller.dispose);
    await controller.load(refresh: false);
    expect(controller.records, isNull);
    expect(controller.message, isNotNull);
    await controller.load(refresh: true);
    expect(controller.records, isEmpty);
    expect(controller.cached, isFalse);
  });
  test('actualiza pendientes y copia después de procesar lote', () async {
    final operation = PendingFavoriteOperation(
      operationId: row.id,
      targetId: row.poiId!,
      baseVersion: '0',
      save: true,
    );
    var sent = false;
    final controller = FavoritesController(
      ({required bool refresh}) async => [row],
      loadPending: () async => sent ? [] : [operation],
      dispatchPending: () async {
        sent = true;
        return 1;
      },
    );
    addTearDown(controller.dispose);
    await controller.load(refresh: false);
    expect(controller.pending, hasLength(1));
    await controller.processPending();
    expect(controller.pending, isEmpty);
    expect(controller.message, contains('1 operaciones'));
  });
  test(
    'lote fallido invalida contadores que podrían estar obsoletos',
    () async {
      final controller = FavoritesController(
        ({required bool refresh}) async => [row],
        loadPending: () async => [],
        dispatchPending: () async => throw StateError('conflicto'),
      );
      addTearDown(controller.dispose);
      await controller.load(refresh: false);
      await controller.processPending();
      expect(controller.pending, isNull);
      expect(controller.records, isNull);
      expect(controller.message, contains('interrumpido'));
    },
  );
  test('respuesta tardía no publica estado tras desmontar perfil', () async {
    final pending = Completer<List<FavoriteRecord>?>();
    final controller = FavoritesController(
      ({required bool refresh}) => pending.future,
    );
    final load = controller.load(refresh: true);
    controller.dispose();
    pending.complete([row]);
    await load;
    expect(controller.records, isNull);
  });
}
