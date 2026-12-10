import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/favorites/presentation/controllers/favorites_controller.dart';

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
