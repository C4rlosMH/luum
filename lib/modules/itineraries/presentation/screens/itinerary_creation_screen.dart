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
      final hasOrigin = controller.hasOrigin;
      final busy = controller.busy;
      final update = controller.replacementStatus?.pending;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LuumButton('Volver a itinerarios', enabled: !busy, onPressed: onBack),
          const SizedBox(height: 12),
          Text(
            controller.replacement == null
                ? 'Sincronizar creación'
                : 'Estado y sincronización del itinerario',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          Text(controller.draft.name),
          if (busy) const Text('Procesando…'),
          if (controller.message != null) Text(controller.message!),
          if (status == null && !busy)
            LuumButton(
              'Consultar estado local',
              onPressed: () => unawaited(controller.load()),
            ),
          if (hasOrigin) ...[
            Text(
              controller.recovered == null
                  ? 'Creación confirmada en Aura beh.'
                  : 'Itinerario recuperado de Aura beh.',
            ),
            Text(
              controller.recovered != null &&
                      controller.replacementStatus?.confirmed == null
                  ? 'Versión recuperada: ${controller.confirmedVersion}'
                  : 'Última versión confirmada: ${controller.confirmedVersion}',
            ),
            if (controller.hasLocalChanges == true)
              const Text('Cambios locales pendientes de sincronización.')
            else if (update == null)
              Text(
                controller.replacement == null && controller.recovered == null
                    ? 'El borrador coincide con la creación confirmada.'
                    : controller.recovered != null &&
                          controller.replacementStatus?.confirmed == null
                    ? 'El borrador coincide con la referencia recuperada.'
                    : 'El borrador coincide con la referencia confirmada.',
              ),
            Text(
              controller.replacement == null
                  ? 'La comparación es local. No verifica el estado actual de Aura beh. La actualización remota todavía no está disponible.'
                  : 'La comparación es local. No verifica el estado actual de Aura beh.',
            ),
            if (update != null) ...[
              const Text('Actualización pendiente · contenido guardado'),
              Text('${update.name} · ${update.stops.length} paradas'),
              Text(
                '${update.startDate ?? 'Inicio sin fecha'} · ${update.endDate ?? 'Fin sin fecha'}',
              ),
              Text('Versión base: ${update.version}'),
              if (controller.hasLocalChanges == true)
                const Text(
                  'El borrador cambió después de preparar la operación.',
                ),
              const Text(
                'Se enviará el contenido preparado. Las ediciones posteriores se conservan.',
              ),
              LuumButton(
                'Enviar actualización guardada',
                primary: true,
                enabled: !busy,
                onPressed: () => unawaited(controller.sendReplacement()),
              ),
            ],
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
          ],
          if ((status != null && !hasOrigin && pending == null) ||
              controller.canEditReplacement) ...[
            if (controller.selectionPlaces.isNotEmpty)
              Text(
                !hasOrigin
                    ? 'Selecciona una estación asociada a cada parada. La relación no certifica acceso ni recorrido.'
                    : 'Selecciona una estación para cada parada nueva. Las conservadas mantienen su estación. La relación no certifica acceso ni recorrido.',
              ),
            for (final place in controller.selectionPlaces) ...[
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
              !hasOrigin
                  ? 'Preparar operación local'
                  : 'Preparar actualización',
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
