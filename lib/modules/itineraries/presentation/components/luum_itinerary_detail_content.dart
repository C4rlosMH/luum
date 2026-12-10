import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../controllers/itinerary_detail_controller.dart';
import 'luum_itinerary_card.dart';
import 'luum_itinerary_stop_card.dart';

class LuumItineraryDetailContent extends StatelessWidget {
  const LuumItineraryDetailContent({super.key, required this.controller});
  final ItineraryDetailController controller;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, child) {
      final detail = controller.detail;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.busy) const Text('Consultando detalle…'),
          if (controller.message != null) ...[
            Text(controller.message!),
            const SizedBox(height: 8),
            LuumButton(
              'Reintentar',
              onPressed: () => unawaited(controller.load()),
            ),
          ],
          if (detail != null) ...[
            LuumItineraryCard(itinerary: detail.summary),
            const SizedBox(height: 12),
            const Text('Paradas · orden de visita, no ruta de navegación'),
            if (detail.stops.isEmpty) const Text('No hay paradas registradas.'),
            for (var i = 0; i < detail.stops.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: LuumItineraryStopCard(
                  stop: detail.stops[i],
                  position: i + 1,
                ),
              ),
          ],
        ],
      );
    },
  );
}
