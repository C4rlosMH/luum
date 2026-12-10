import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../models/exploration_view_data.dart';
import 'luum_filter_row.dart';

/// Map-only controls; the controller owns state and queries.
class LuumMapFilters extends StatelessWidget {
  const LuumMapFilters({
    super.key,
    required this.categories,
    required this.municipalities,
    required this.category,
    required this.municipality,
    required this.onCategory,
    required this.onMunicipality,
    required this.loading,
    required this.error,
    required this.canRead,
    required this.onRetry,
  });
  final List<FilterOption> categories, municipalities;
  final String? category, municipality, error;
  final ValueChanged<String?> onCategory, onMunicipality;
  final bool loading, canRead;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (canRead) ...[
        LuumFilterRow(
          allLabel: 'Todas las categorías',
          options: categories,
          selected: category,
          onSelected: onCategory,
        ),
        LuumFilterRow(
          allLabel: 'Todo el territorio',
          options: municipalities,
          selected: municipality,
          onSelected: onMunicipality,
        ),
      ],
      if (loading) const Text('Consultando territorio…'),
      if (error != null) ...[
        Text(error!),
        if (canRead)
          LuumAction(
            label: 'Reintentar consulta territorial',
            onTap: onRetry,
            child: const Text('Reintentar'),
          ),
      ],
    ],
  );
}
