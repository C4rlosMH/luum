import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../controllers/itinerary_creation_controller.dart';

class ItineraryCreationScreen extends StatelessWidget {
  const ItineraryCreationScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });
  final ItineraryCreationController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, child) {
      final status = controller.status;
      final pending = status?.pending;
      final confirmed = status?.confirmed;
      final busy = controller.busy;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LuumButton('Volver a itinerarios', enabled: !busy, onPressed: onBack),
          const SizedBox(height: 12),
          const Text(
            'Sincronizar creación',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          Text(controller.draft.name),
          if (busy) const Text('Procesando…'),
          if (controller.message != null) Text(controller.message!),
          if (status == null && !busy)
            LuumButton(
              'Consultar estado local',
              onPressed: () => unawaited(controller.load()),
            ),
          if (confirmed != null) ...[
            const Text('Creación confirmada en Aura beh.'),
            if (controller.hasLocalChanges == true)
              const Text('Cambios locales pendientes de sincronización.')
            else
              const Text('El borrador coincide con la creación confirmada.'),
            const Text(
              'La comparación es local. No verifica el estado actual de Aura beh. La actualización remota todavía no está disponible.',
            ),
          ] else if (pending != null) ...[
            const Text('Operación pendiente · contenido guardado'),
            if (controller.hasLocalChanges == true)
              const Text(
                'El borrador cambió después de preparar la operación.',
              ),
            Text('${pending.name} · ${pending.stops.length} paradas'),
            Text(
              '${pending.startDate ?? 'Inicio sin fecha'} · ${pending.endDate ?? 'Fin sin fecha'}',
            ),
            const Text(
              'Se enviará la versión preparada, no las ediciones posteriores del borrador. Si falla la conexión, se conserva la misma operación.',
            ),
            LuumButton(
              'Enviar operación guardada',
              primary: true,
              enabled: !busy,
              onPressed: () => unawaited(controller.send()),
            ),
          ] else if (status != null) ...[
            const Text(
              'Selecciona una estación asociada a cada parada. La relación no certifica acceso ni recorrido.',
            ),
            for (final place in controller.draft.stops) ...[
              const SizedBox(height: 12),
              Text(place.name),
              if (controller.options(place.id).isEmpty)
                const Text(
                  'No hay estaciones asociadas en el catálogo disponible.',
                ),
              for (final option in controller.options(place.id))
                LuumButton(
                  '${controller.selected(place.id) == option.id ? 'Seleccionada: ' : 'Elegir: '}${option.name}',
                  key: ValueKey('station-${place.id}-${option.id}'),
                  primary: controller.selected(place.id) == option.id,
                  enabled: !busy,
                  onPressed: () => controller.select(place.id, option.id),
                ),
            ],
            const SizedBox(height: 12),
            LuumButton(
              'Preparar operación local',
              primary: true,
              enabled: controller.canPrepare,
              onPressed: () => unawaited(controller.prepare()),
            ),
          ],
        ],
      );
    },
  );
}
