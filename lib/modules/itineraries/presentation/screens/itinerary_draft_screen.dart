import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../components/luum_itinerary_draft_form.dart';
import '../../domain/entities/itinerary_draft.dart';

class ItineraryDraftScreen extends StatelessWidget {
  const ItineraryDraftScreen({
    super.key,
    this.draft,
    this.initialPlace,
    this.availablePlaces = const [],
    required this.busy,
    this.message,
    required this.onSubmit,
    required this.onBack,
  });
  final ItineraryDraft? draft;
  final DraftPlace? initialPlace;
  final List<DraftPlace> availablePlaces;
  final bool busy;
  final String? message;
  final DraftFormSubmit onSubmit;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LuumButton('Volver a itinerarios', enabled: !busy, onPressed: onBack),
      const SizedBox(height: 12),
      LuumItineraryDraftForm(
        draft: draft,
        initialPlace: initialPlace,
        availablePlaces: availablePlaces,
        busy: busy,
        message: message,
        onSubmit: onSubmit,
      ),
    ],
  );
}
