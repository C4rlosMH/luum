import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../controllers/favorites_controller.dart';

/// The parent panel owns loading state; this widget only presents it.
class LuumPendingFavoritesPanel extends StatelessWidget {
  const LuumPendingFavoritesPanel({super.key, required this.controller});
  final FavoritesController controller;

  @override
  Widget build(BuildContext context) {
    final pending = controller.pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Cambios pendientes'),
        if (pending == null)
          const Text('Consulta la copia local para conocer la cola.')
        else ...[
          Text('${pending.length} pendientes'),
          for (final operation in pending.take(20))
            Text(
              '${operation.save ? 'Guardar' : 'Retirar'} · ${operation.targetId}',
            ),
          if (pending.length > 20)
            const Text('Se muestran las primeras 20 referencias.'),
        ],
        if (controller.canDispatchPending &&
            pending != null &&
            pending.isNotEmpty)
          LuumButton(
            'Sincronizar hasta 10 cambios',
            enabled: !controller.busy,
            onPressed: () => unawaited(controller.processPending()),
          ),
      ],
    );
  }
}
