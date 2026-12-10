import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/luum_theme.dart';
import '../../domain/entities/favorite_edit_state.dart';

/// Sibling of the open-card action, never a nested tap target.
class LuumCardFavorite extends StatelessWidget {
  const LuumCardFavorite({
    super.key,
    this.state,
    this.busy = false,
    this.signedIn = false,
    this.canSync = false,
    this.retry = false,
    required this.onPressed,
  });
  final FavoriteEditState? state;
  final bool busy, signedIn, canSync, retry;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    final value = state;
    final pending = value?.pending;
    final saved = value?.saved ?? false;
    final label = !signedIn
        ? 'Guardar con mi cuenta'
        : busy
        ? 'Consultando guardados…'
        : value == null
        ? (retry ? 'Reintentar consulta' : 'Consultar guardado')
        : !value.hasSnapshot
        ? 'Preparar guardados'
        : pending != null
        ? (canSync ? 'Pendiente · sincronizar' : 'Cambio pendiente')
        : saved
        ? 'Quitar de guardados'
        : 'Guardar lugar';
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LuumIcon(LuumGlyph.guardar, active: saved, color: p.primary, size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: p.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    if (busy || (pending != null && !canSync)) {
      return Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: child,
        ),
      );
    }
    return LuumAction(
      label: label,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: child,
      ),
    );
  }
}
