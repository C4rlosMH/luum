import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/components/luum_button.dart';
import '../controllers/favorites_controller.dart';
import 'luum_pending_favorites_panel.dart';

/// No account access or data queries in the widget.
class LuumFavoritesPanel extends StatelessWidget {
  const LuumFavoritesPanel({super.key, required this.controller});
  final FavoritesController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, child) {
      final records = controller.records;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LuumSectionHeading('Lugares guardados'),
          const Text(
            'Inventario confirmado del servidor. Las operaciones pendientes son independientes.',
          ),
          const SizedBox(height: 12),
          LuumButton(
            'Actualizar guardados',
            enabled: !controller.busy,
            onPressed: () => unawaited(controller.load(refresh: true)),
          ),
          const SizedBox(height: 8),
          LuumButton(
            'Consultar copia local',
            enabled: !controller.busy,
            onPressed: () => unawaited(controller.load(refresh: false)),
          ),
          if (controller.busy) const Text('Consultando…'),
          if (controller.message != null) Text(controller.message!),
          if (controller.canLoadPending) ...[
            const SizedBox(height: 12),
            LuumPendingFavoritesPanel(controller: controller),
            const SizedBox(height: 12),
          ],
          if (records != null) ...[
            Text(
              controller.cached
                  ? 'Copia local · vigencia no confirmada'
                  : 'Inventario recibido',
            ),
            Text('${records.length} guardados'),
            for (final row in records.take(20))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  '${row.poiId != null ? 'Lugar' : 'Evento'} · referencia ${row.poiId ?? row.eventId}',
                ),
              ),
            if (records.length > 20)
              const Text('Vista de prueba: primeras 20 referencias.'),
          ],
        ],
      );
    },
  );
}
