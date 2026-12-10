import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/luum_theme.dart';
import '../models/exploration_view_data.dart';
import 'luum_place_card.dart';

class LuumPlacesSection extends StatelessWidget {
  const LuumPlacesSection({
    super.key,
    required this.places,
    required this.loading,
    required this.error,
    required this.onOpen,
    required this.onRetry,
    required this.canRead,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    required this.offset,
  });
  final List<PlaceCardData> places;
  final bool loading, canRead, hasPrevious, hasNext;
  final String? error;
  final int offset;
  final ValueChanged<String> onOpen;
  final VoidCallback onRetry, onPrevious, onNext;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    if (loading) {
      return const Text('Consultando catálogo…');
    }
    if (error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(error!),
          if (canRead)
            LuumAction(
              label: 'Reintentar',
              onTap: onRetry,
              child: const Text('Reintentar'),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (places.isEmpty) const Text('No hay coincidencias en esta página.'),
        for (final (index, place) in places.indexed) ...[
          LuumPlaceCard(place: place, featured: index == 0, onOpen: onOpen),
          const SizedBox(height: 14),
        ],
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (hasPrevious)
              LuumAction(
                label: 'Página anterior',
                onTap: onPrevious,
                child: const Text('Anterior'),
              ),
            if (places.isNotEmpty)
              Text(
                'Desde el resultado ${offset + 1}',
                style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
              ),
            if (hasNext)
              LuumAction(
                label: 'Página siguiente',
                onTap: onNext,
                child: const Text('Siguiente'),
              ),
          ],
        ),
      ],
    );
  }
}
