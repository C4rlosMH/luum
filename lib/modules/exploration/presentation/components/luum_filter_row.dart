import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_filter_chip.dart';
import '../models/exploration_view_data.dart';

class LuumFilterRow extends StatelessWidget {
  const LuumFilterRow({
    super.key,
    required this.allLabel,
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final String allLabel;
  final List<FilterOption> options;
  final String? selected;
  final ValueChanged<String?> onSelected;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        LuumFilterChip(
          label: allLabel,
          selected: selected == null,
          onTap: () => onSelected(null),
        ),
        for (final option in options)
          LuumFilterChip(
            label: option.label,
            selected: option.id == selected,
            onTap: () => onSelected(option.id),
          ),
      ],
    ),
  );
}
