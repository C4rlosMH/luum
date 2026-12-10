import 'package:flutter/widgets.dart';

import '../../../../core/design/luum_theme.dart';
import '../models/exploration_view_data.dart';
import 'luum_filter_row.dart';

class LuumHomeFilters extends StatelessWidget {
  const LuumHomeFilters({
    super.key,
    required this.categories,
    required this.municipalities,
    required this.category,
    required this.municipality,
    required this.onCategory,
    required this.onMunicipality,
  });
  final List<FilterOption> categories, municipalities;
  final String? category, municipality;
  final ValueChanged<String?> onCategory, onMunicipality;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explora por categoría',
          style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
        ),
        LuumFilterRow(
          allLabel: 'Todos',
          options: categories,
          selected: category,
          onSelected: onCategory,
        ),
        if (municipalities.isNotEmpty) ...[
          const SizedBox(height: 4),
          LuumFilterRow(
            allLabel: 'Todo el territorio',
            options: municipalities,
            selected: municipality,
            onSelected: onMunicipality,
          ),
        ],
      ],
    );
  }
}
