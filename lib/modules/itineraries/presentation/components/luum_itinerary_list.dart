import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../controllers/itinerary_list_controller.dart';
import 'luum_itinerary_card.dart';

class LuumItineraryList extends StatelessWidget {
  const LuumItineraryList({super.key, required this.controller, this.onOpen});
  final ItineraryListController controller;
  final ValueChanged<String>? onOpen;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, child) {
      final rows = controller.rows;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Tus planes de viaje'),
          const SizedBox(height: 12),
          LuumButton(
            'Actualizar itinerarios',
            primary: true,
            enabled: !controller.busy,
            onPressed: () => unawaited(controller.load(refresh: true)),
          ),
          const SizedBox(height: 8),
          LuumButton(
            'Consultar copia local',
            enabled: !controller.busy,
            onPressed: () => unawaited(controller.load(refresh: false)),
          ),
          const SizedBox(height: 12),
          if (controller.busy) const Text('Consultando…'),
          if (controller.message != null) Text(controller.message!),
          if (rows != null) ...[
            Text(
              controller.cached
                  ? 'Copia local · vigencia no confirmada'
                  : 'Inventario recibido',
            ),
            if (rows.isEmpty) const Text('Todavía no tienes itinerarios.'),
            for (final row in rows.take(50))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LuumItineraryCard(itinerary: row),
                    if (onOpen != null)
                      LuumButton(
                        'Ver itinerario',
                        key: ValueKey('trip-${row.id}'),
                        enabled: !controller.busy,
                        onPressed: () => onOpen!(row.id),
                      ),
                  ],
                ),
              ),
            if (rows.length > 50)
              Text('Primeros 50 de ${rows.length} itinerarios.'),
          ],
        ],
      );
    },
  );
}
