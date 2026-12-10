import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import '../luum_tokens.dart';

/// Read-only current territory. Filtering is owned by the exploration controller.
class LuumTerritoryLabel extends StatelessWidget {
  const LuumTerritoryLabel(this.territory, {super.key});
  final String territory;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Row(
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: const BoxDecoration(
            color: LuumBrand.gold,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: LuumSpacing.sm),
        Expanded(
          child: Text(
            territory,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
