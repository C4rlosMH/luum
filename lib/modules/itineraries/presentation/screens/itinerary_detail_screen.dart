import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../components/luum_itinerary_detail_content.dart';
import '../controllers/itinerary_detail_controller.dart';

class ItineraryDetailScreen extends StatelessWidget {
  const ItineraryDetailScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });
  final ItineraryDetailController controller;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LuumButton('Volver a itinerarios', onPressed: onBack),
      const SizedBox(height: 12),
      LuumItineraryDetailContent(controller: controller),
    ],
  );
}
