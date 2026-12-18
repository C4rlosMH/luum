import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../components/luum_itinerary_detail_content.dart';
import '../controllers/itinerary_detail_controller.dart';

class ItineraryDetailScreen extends StatelessWidget {
  const ItineraryDetailScreen({
    super.key,
    required this.controller,
    required this.onBack,
    this.onRecover,
    this.recovering = false,
    this.recoveryMessage,
  });
  final ItineraryDetailController controller;
  final VoidCallback onBack;
  final VoidCallback? onRecover;
  final bool recovering;
  final String? recoveryMessage;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LuumButton(
        'Volver a itinerarios',
        enabled: !recovering,
        onPressed: onBack,
      ),
      const SizedBox(height: 12),
      LuumItineraryDetailContent(controller: controller),
      if (onRecover != null)
        ListenableBuilder(
          listenable: controller,
          builder: (context, child) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (recoveryMessage != null) Text(recoveryMessage!),
              if (controller.detail != null) ...[
                const SizedBox(height: 12),
                const Text(
                  'Recuperar conserva una copia editable local. No crea otro itinerario remoto.',
                ),
                LuumButton(
                  recovering
                      ? 'Recuperando itinerario…'
                      : 'Recuperar itinerario',
                  primary: true,
                  enabled: !controller.busy && !recovering,
                  onPressed: onRecover!,
                ),
              ],
            ],
          ),
        ),
    ],
  );
}
