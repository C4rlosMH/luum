import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../models/exploration_view_data.dart';
import 'luum_place_card.dart';
import 'luum_results_pagination.dart';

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
    this.editorial = true,
    this.favoriteAction,
  });
  final List<PlaceCardData> places;
  final bool loading, canRead, hasPrevious, hasNext, editorial;
  final String? error;
  final int offset;
  final ValueChanged<String> onOpen;
  final Widget Function(String)? favoriteAction;
  final VoidCallback onRetry, onPrevious, onNext;
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return LuumSurface(
        child: Semantics(
          liveRegion: true,
          child: const Text('Consultando catálogo…'),
        ),
      );
    }
    if (error != null) {
      return LuumSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(liveRegion: true, child: Text(error!)),
            if (canRead)
              LuumAction(
                label: 'Reintentar',
                onTap: onRetry,
                child: const Text('Reintentar'),
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (places.isEmpty)
          const LuumSurface(
            child: Text(
              'No hay coincidencias. Prueba otra búsqueda o modifica los filtros.',
            ),
          ),
        for (final (index, place) in places.indexed) ...[
          LuumPlaceCard(
            key: ValueKey(place.id),
            place: place,
            featured: editorial && index == 0,
            onOpen: onOpen,
            favoriteAction: favoriteAction?.call(place.id),
          ),
          const SizedBox(height: 12),
        ],
        LuumResultsPagination(
          count: places.length,
          offset: offset,
          hasPrevious: hasPrevious,
          hasNext: hasNext,
          onPrevious: onPrevious,
          onNext: onNext,
        ),
      ],
    );
  }
}
