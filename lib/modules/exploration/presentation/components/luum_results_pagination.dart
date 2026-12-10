import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/luum_theme.dart';

/// A bounded result range, not an inferred total count.
class LuumResultsPagination extends StatelessWidget {
  const LuumResultsPagination({
    super.key,
    required this.count,
    required this.offset,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
  });
  final int count, offset;
  final bool hasPrevious, hasNext;
  final VoidCallback onPrevious, onNext;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Wrap(
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (hasPrevious)
          LuumAction(
            label: 'Página anterior',
            onTap: onPrevious,
            child: Text('Anterior', style: TextStyle(color: p.primary)),
          ),
        if (count > 0)
          Text(
            'Resultados ${offset + 1}–${offset + count}',
            style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
          ),
        if (hasNext)
          LuumAction(
            label: 'Página siguiente',
            onTap: onNext,
            child: Text('Siguiente', style: TextStyle(color: p.primary)),
          ),
      ],
    );
  }
}
