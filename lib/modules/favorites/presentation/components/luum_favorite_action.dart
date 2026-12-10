import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../controllers/favorite_action_controller.dart';

/// Bound by the composition root to one account and one place, not a DB.
class LuumFavoriteAction extends StatefulWidget {
  const LuumFavoriteAction({
    super.key,
    required this.poiId,
    required this.editor,
    this.synchronizer,
  });
  final FavoriteSynchronizer? synchronizer;
  final String poiId;
  final FavoriteEditor editor;

  @override
  State<LuumFavoriteAction> createState() => _LuumFavoriteActionState();
}

class _LuumFavoriteActionState extends State<LuumFavoriteAction> {
  late final FavoriteActionController _controller = FavoriteActionController(
    widget.editor,
    widget.poiId,
    synchronizer: widget.synchronizer,
  );
  @override
  void initState() {
    super.initState();
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, child) {
      final c = _controller;
      final state = c.state;
      final pending = state?.pending;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.busy) const Text('Consultando guardado…'),
          if (c.message != null) Text(c.message!),
          if (state == null)
            LuumButton(
              'Consultar copia local',
              enabled: !c.busy,
              onPressed: () => unawaited(c.load()),
            )
          else if (!state.hasSnapshot)
            LuumButton(
              'Preparar guardados de la cuenta',
              enabled: !c.busy,
              onPressed: () => unawaited(c.load(refresh: true)),
            )
          else if (pending != null) ...[
            Text(
              pending.save
                  ? 'Guardado local · pendiente de sincronización'
                  : 'Retiro local · pendiente de sincronización',
            ),
            if (c.canSynchronize)
              LuumButton(
                'Sincronizar cambio',
                enabled: !c.busy,
                onPressed: () => unawaited(c.synchronize()),
              ),
          ] else
            LuumButton(
              state.saved ? 'Quitar de guardados' : 'Guardar lugar',
              enabled: !c.busy,
              onPressed: () => unawaited(c.load(save: !state.saved)),
            ),
        ],
      );
    },
  );
}
