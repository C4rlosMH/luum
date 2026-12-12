import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../domain/entities/offline_catalog_status.dart';

class LuumOfflineStatusPanel extends StatelessWidget {
  const LuumOfflineStatusPanel({
    super.key,
    required this.busy,
    required this.checked,
    required this.status,
    required this.error,
    required this.onCheck,
  });
  final bool busy;
  final bool checked;
  final OfflineCatalogStatus? status;
  final String? error;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final value = status;
    return LuumSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LuumSectionHeading('Contenido sin conexión', size: 20),
          const SizedBox(height: 8),
          const Text(
            'Disponible sin cuenta. Consulta el contenido instalado en este dispositivo.',
          ),
          const SizedBox(height: 12),
          if (busy)
            Semantics(
              liveRegion: true,
              child: const Text('Comprobando contenido local…'),
            )
          else if (error != null)
            Semantics(liveRegion: true, child: Text(error!))
          else if (checked && value == null)
            const Text('No hay catálogo activo para este territorio.')
          else if (value != null) ...[
            Text(
              value.systemName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (value.sectionName != null) Text(value.sectionName!),
            const SizedBox(height: 6),
            Text('Versión activa: ${value.version}'),
            Text('Versión anterior: ${value.previousVersion ?? "ninguna"}'),
            Text('Máximo histórico: ${value.highestVersion}'),
            if (!value.atHighest)
              const Text('Estás consultando una versión anterior.'),
            const SizedBox(height: 6),
            Text(
              'Lugares: ${value.placeCount} · Estaciones: ${value.stationCount}',
            ),
            Text('${value.mediaCount} objetos multimedia distintos'),
            Text(
              'ZIP original: ${(value.zipBytes / 1024).toStringAsFixed(1)} KiB',
            ),
            const SizedBox(height: 6),
            const Text(
              'Referencias y medios locales comprobados. No se ha consultado la publicación remota.',
            ),
          ] else
            const Text('Aún no se ha comprobado el contenido.'),
          const SizedBox(height: 12),
          LuumButton('Comprobar contenido', enabled: !busy, onPressed: onCheck),
        ],
      ),
    );
  }
}
