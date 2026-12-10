import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import '../luum_tokens.dart';
import 'luum_action.dart';
import 'luum_icon.dart';
import 'luum_wordmark.dart';

class LuumHeader extends StatelessWidget {
  const LuumHeader({
    super.key,
    required this.territory,
    required this.dark,
    required this.onToggleTheme,
    this.search,
    this.onOpenSettings,
  });
  final String territory;
  final bool dark;
  final VoidCallback onToggleTheme;
  final Widget? search;
  final VoidCallback? onOpenSettings;
  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              const LuumWordmark(),
              const SizedBox(width: 12),
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: LuumBrand.gold,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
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
              LuumAction(
                key: const ValueKey('header-settings'),
                label: onOpenSettings != null
                    ? 'Configuración y cuenta'
                    : dark
                    ? 'Activar tema claro'
                    : 'Activar tema oscuro',
                onTap: onOpenSettings ?? onToggleTheme,
                child: LuumIcon(LuumGlyph.ajustes, color: p.primary),
              ),
            ],
          ),
          if (search != null) ...[const SizedBox(height: 6), search!],
        ],
      ),
    );
  }
}
