import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_theme.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/exploration/presentation/components/luum_place_card.dart';
import 'package:luum/modules/exploration/presentation/models/exploration_view_data.dart';
import 'package:luum/modules/favorites/application/favorites_service.dart';
import 'package:luum/modules/favorites/data/local/private_favorites_store.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_edit_state.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_inventory.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';
import 'package:luum/modules/favorites/presentation/components/luum_card_favorite.dart';
import 'package:luum/modules/favorites/presentation/controllers/favorite_cards_controller.dart';
import 'package:luum/modules/sync/domain/entities/pending_favorite_operation.dart';
import 'package:luum/modules/users/application/session_service.dart';

import '../../../tool/fixtures/demo_auth_repository.dart';
import '../../../tool/fixtures/demo_favorites_repository.dart';

const poi = '00000000-0000-4000-8000-000000000303';
const other = '00000000-0000-4000-8000-000000000304';
const account = '00000000-0000-4000-8000-000000000001';
const record = '00000000-0000-4000-8000-000000000305';
final pending = PendingFavoriteOperation(
  operationId: '00000000-0000-4000-8000-000000000306',
  targetId: other,
  baseVersion: '0',
  save: true,
);

void main() {
  test('inventario distingue confirmados, pendientes y snapshot ausente', () {
    expect(FavoriteInventory(null, []).forPlace(poi).hasSnapshot, isFalse);
    final inventory = FavoriteInventory(
      [
        FavoriteRecord(
          id: record,
          poiId: poi,
          eventId: null,
          version: '1',
          deleted: false,
        ),
      ],
      [pending],
    );
    expect(inventory.forPlace(poi).confirmedSaved, isTrue);
    expect(inventory.forPlace(other).confirmedSaved, isFalse);
    expect(inventory.forPlace(other).saved, isTrue);
    expect(inventory.forPlace(other).pending, same(pending));
  });
  test('inventario del servicio conserva cola y rechaza visitante', () async {
    final root = await Directory.systemTemp.createTemp('luum-card-favorites-');
    addTearDown(() => root.delete(recursive: true));
    final store = PrivateFavoritesStore(root);
    final session = SessionService(DemoAuthRepository());
    addTearDown(session.close);
    final service = FavoritesService(
      session,
      DemoFavoritesRepository(),
      store,
      edits: store,
    );
    await expectLater(
      service.inventory(refresh: false),
      throwsA(isA<ApiFailure>()),
    );
    await session.login('demo@example.test', 'LuumDemo2026!');
    expect((await service.inventory(refresh: false)).hasSnapshot, isFalse);
    await store.replace(account, []);
    final operation = (await service.edit(poi, save: true)).pending!;
    final result = await service.inventory(refresh: false);
    expect(result.forPlace(poi).pending!.operationId, operation.operationId);
    expect(result.forPlace(other).saved, isFalse);
    await session.logout();
    await expectLater(
      service.inventory(refresh: false),
      throwsA(isA<ApiFailure>()),
    );
  });
  test(
    'controlador comparte lectura y recarga después de cada intención',
    () async {
      var reads = 0;
      var writes = 0;
      var queued = false;
      final controller = FavoriteCardsController(
        ({required bool refresh}) async {
          reads++;
          return FavoriteInventory([], queued ? [pending] : []);
        },
        (id, {bool? save, required bool refresh}) async {
          expect(id, other);
          expect(save, isTrue);
          writes++;
          queued = true;
          return FavoriteEditState(
            hasSnapshot: true,
            confirmedSaved: false,
            pending: pending,
          );
        },
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.stateFor(poi)!.saved, isFalse);
      expect(controller.stateFor(other)!.saved, isFalse);
      expect(reads, 1);
      await controller.activate(other);
      expect(writes, 1);
      expect(reads, 2);
      expect(controller.stateFor(other)!.pending, same(pending));
      expect(controller.stateFor(poi)!.saved, isFalse);
    },
  );
  testWidgets('guardar y abrir ficha son acciones independientes', (
    tester,
  ) async {
    var opened = 0;
    var saved = 0;
    const PlaceCardData place = (
      id: poi,
      name: 'Lugar',
      contextLabel: 'Cultura · Municipio',
      access: 'pendiente',
      thumbnail: null,
      cover: null,
    );
    await tester.pumpWidget(
      WidgetsApp(
        color: LuumPalette.light.surface,
        builder: (context, child) => LuumTheme(
          palette: LuumPalette.light,
          child: Center(
            child: SizedBox(
              width: 340,
              child: LuumPlaceCard(
                place: place,
                featured: true,
                onOpen: (_) => opened++,
                favoriteAction: LuumCardFavorite(
                  signedIn: true,
                  state: const FavoriteEditState(
                    hasSnapshot: true,
                    confirmedSaved: false,
                    pending: null,
                  ),
                  onPressed: () => saved++,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Guardar lugar'));
    expect(saved, 1);
    expect(opened, 0);
    await tester.tap(find.text('Consultar ficha →'));
    expect(opened, 1);
    expect(saved, 1);
    expect(tester.takeException(), isNull);
  });
}
