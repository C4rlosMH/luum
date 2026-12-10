import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_edit_state.dart';
import 'package:luum/modules/favorites/presentation/controllers/favorite_action_controller.dart';
import 'package:luum/modules/sync/domain/entities/pending_favorite_operation.dart';

const poi = '00000000-0000-4000-8000-000000000001';
const operation = '00000000-0000-4000-8000-000000000002';

void main() {
  test(
    'controlador expone intención sin convertirla en registro remoto',
    () async {
      final controller = FavoriteActionController((
        id, {
        bool? save,
        required bool refresh,
      }) async {
        expect(id, poi);
        return FavoriteEditState(
          hasSnapshot: true,
          confirmedSaved: false,
          pending: save == true
              ? PendingFavoriteOperation(
                  operationId: operation,
                  targetId: id,
                  baseVersion: '0',
                  save: true,
                )
              : null,
        );
      }, poi);
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.state!.saved, isFalse);
      await controller.load(save: true);
      expect(controller.state!.saved, isTrue);
      expect(controller.state!.confirmedSaved, isFalse);
      expect(controller.state!.pending!.operationId, operation);
    },
  );
  test(
    'desmontar controlador durante consulta descarta resultado tardío',
    () async {
      final pending = Completer<FavoriteEditState>();
      final controller = FavoriteActionController(
        (id, {bool? save, required bool refresh}) => pending.future,
        poi,
      );
      final load = controller.load();
      controller.dispose();
      pending.complete(
        const FavoriteEditState(
          hasSnapshot: true,
          confirmedSaved: true,
          pending: null,
        ),
      );
      await load;
      expect(controller.state, isNull);
    },
  );
}
