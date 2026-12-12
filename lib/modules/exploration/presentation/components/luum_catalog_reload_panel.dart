import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../../../../core/design/components/luum_surface.dart';

/// Presentation only: does not open SQLite or switch snapshot identities.
class LuumCatalogReloadPanel extends StatelessWidget {
  const LuumCatalogReloadPanel({
    super.key,
    required this.busy,
    required this.error,
    required this.version,
    required this.onReload,
  });
  final bool busy;
  final String? error, version;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) => LuumSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Recargar exploración'),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            busy
                ? 'Recargando contenido…'
                : error ??
                      (version == null
                          ? 'No hay contenido activo en la exploración.'
                          : 'Inicio y Mapa: versión $version'),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Vuelve a consultar el catálogo instalado. Se restablecen los filtros; no se descargan paquetes.',
        ),
        const SizedBox(height: 12),
        LuumButton('Recargar catálogo', enabled: !busy, onPressed: onReload),
      ],
    ),
  );
}
