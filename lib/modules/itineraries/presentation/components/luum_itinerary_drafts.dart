import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../domain/entities/itinerary_draft.dart';

class LuumItineraryDrafts extends StatelessWidget {
  const LuumItineraryDrafts({
    super.key,
    required this.drafts,
    required this.busy,
    required this.onCreate,
    required this.onEdit,
    this.message,
    this.onSync,
  });
  final List<ItineraryDraft>? drafts;
  final bool busy;
  final VoidCallback onCreate;
  final ValueChanged<ItineraryDraft> onEdit;
  final String? message;
  final ValueChanged<ItineraryDraft>? onSync;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Borradores locales',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
      Text(
        onSync == null ? 'Solo en este dispositivo · Aún no sincronizados' : 'Copias editables locales · Consulta el estado de creación de cada borrador.',
      ),
      const SizedBox(height: 12),
      LuumButton(
        'Nuevo itinerario',
        primary: true,
        enabled: !busy && drafts != null && drafts!.length < 50,
        onPressed: onCreate,
      ),
      if (message != null) Text(message!),
      if (drafts?.isEmpty ?? false) const Text('Todavía no tienes borradores.'),
      for (final draft in drafts ?? const <ItineraryDraft>[])
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: LuumSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  draft.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${draft.startDate ?? 'Inicio sin fecha'} · ${draft.endDate ?? 'Fin sin fecha'}',
                ),
                Text('${draft.stops.length} paradas'),
                LuumButton(
                  'Editar borrador',
                  key: ValueKey('draft-${draft.id}'),
                  enabled: !busy,
                  onPressed: () => onEdit(draft),
                ),
                if (onSync != null)
                  LuumButton(
                    'Estado y sincronización',
                    key: ValueKey('creation-${draft.id}'),
                    enabled: !busy,
                    onPressed: () => onSync!(draft),
                  ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 24),
    ],
  );
}
