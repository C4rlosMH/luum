import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../domain/entities/offline_publication.dart';
import '../../data/local/offline_package_download_service.dart';

class LuumOfflinePublicationPanel extends StatelessWidget {
  const LuumOfflinePublicationPanel({
    super.key,
    required this.busy,
    required this.value,
    required this.error,
    required this.onRefresh,
    this.synthetic = false,
    this.onInstall,
    this.installing = false,
    this.progress,
    this.notice,
    this.onCancel,
    this.updateEnabled = false,
  });

  final bool busy;
  final OfflinePublication? value;
  final String? error;
  final VoidCallback onRefresh;
  final bool synthetic;
  final bool installing, updateEnabled;
  final OfflineDownloadProgress? progress;
  final String? notice;
  final VoidCallback? onInstall, onCancel;

  static String _message(OfflinePublicationRelation relation) =>
      switch (relation) {
        OfflinePublicationRelation.notPublished =>
          'No hay paquete publicado para este alcance.',
        OfflinePublicationRelation.noActiveCatalog =>
          'Hay un paquete publicado y no hay catálogo activo local.',
        OfflinePublicationRelation.activeVersion =>
          'Coincide con la identidad y versión activas.',
        OfflinePublicationRelation.newerVersion =>
          'Hay una versión posterior al máximo histórico local.',
        OfflinePublicationRelation.belowHistoricalMaximum =>
          'La versión publicada es inferior al máximo histórico local.',
        OfflinePublicationRelation.historicalMaximum => 'La versión publicada coincide con el máximo histórico. Requiere comprobación antes de restaurar.',
        OfflinePublicationRelation.inconsistentIdentity => 'La identidad o versión publicada no coincide con el catálogo local. Requiere revisión.',
      };

  @override
  Widget build(BuildContext context) {
    final result = value;
    final package = result?.package;
    return LuumSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LuumSectionHeading('Paquetes publicados', size: 20),
          const SizedBox(height: 8),
          if (synthetic)
            const Text(
              'Inventario simulado · No es una publicación de Aura beh.',
            ),
          Text(
            updateEnabled
                ? (synthetic
                      ? 'Actualización de prueba para el alcance actual.'
                      : 'Instalación y actualización del contenido para este alcance.')
                : 'Consulta de disponibilidad para el alcance actual. No descarga ni instala contenido.',
          ),
          const SizedBox(height: 12),
          if (installing)
            Semantics(
              liveRegion: true,
              child: Text(
                progress == null
                    ? 'Preparando actualización…'
                    : progress!.writtenBytes == progress!.totalBytes
                    ? 'Descarga completa. Verificando e instalando…'
                    : 'Descarga: ${progress!.writtenBytes} / ${progress!.totalBytes} bytes',
              ),
            )
          else if (busy)
            Semantics(
              liveRegion: true,
              child: const Text('Consultando publicación…'),
            )
          else if (error != null)
            Semantics(liveRegion: true, child: Text(error!))
          else if (result != null) ...[
            Semantics(liveRegion: true, child: Text(_message(result.relation))),
            if (package != null) ...[
              const SizedBox(height: 8),
              Text('Versión publicada: ${package.version}'),
              Text('ZIP: ${(package.bytes / 1024).toStringAsFixed(1)} KiB'),
              Text('Publicación UTC: ${package.publishedAt.toIso8601String()}'),
            ],
            if (result.otherScopeCount > 0)
              Text('Otros alcances publicados: ${result.otherScopeCount}'),
          ] else
            const Text('Aún no se ha consultado el inventario.'),
          const SizedBox(height: 12),
          if (notice != null) ...[
            Semantics(liveRegion: true, child: Text(notice!)),
            const SizedBox(height: 8),
          ],
          LuumButton(
            'Consultar publicación',
            enabled: !busy,
            onPressed: onRefresh,
          ),
          if (onInstall != null) ...[
            const SizedBox(height: 8),
            LuumButton(
              result?.relation == OfflinePublicationRelation.noActiveCatalog
                  ? 'Descargar e instalar catálogo'
                  : 'Descargar e instalar actualización',
              onPressed: onInstall!,
            ),
          ],
          if (onCancel != null) ...[
            const SizedBox(height: 8),
            LuumButton('Cancelar descarga', onPressed: onCancel!),
          ],
        ],
      ),
    );
  }
}
