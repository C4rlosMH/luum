import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import 'luum_filter_chip.dart';

/// Displays the municipalities supplied by the caller; performs no queries.
class LuumTerritoryMenu extends StatelessWidget {
  const LuumTerritoryMenu({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<String, String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceContainer,
        border: Border.all(color: p.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Municipios del catálogo descargado',
                style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 144),
              child: SingleChildScrollView(
                primary: false,
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    LuumFilterChip(
                      key: const ValueKey('territory-all'),
                      label: 'Todo el territorio',
                      selected: selected == null,
                      onTap: () => onSelected(null),
                    ),
                    for (final entry in options.entries)
                      LuumFilterChip(
                        key: ValueKey('territory-${entry.key}'),
                        label: entry.value,
                        selected: selected == entry.key,
                        onTap: () => onSelected(entry.key),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
