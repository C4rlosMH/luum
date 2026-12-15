import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../../../../core/design/components/luum_section_heading.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/luum_theme.dart';
import '../../data/local/published_basemap_store.dart';
import '../controllers/basemap_controller.dart';

class LuumBasemapPanel extends StatelessWidget {
  const LuumBasemapPanel({super.key, required this.controller});
  final BasemapController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => FutureBuilder<InstalledBasemap?>(
      future: controller.local,
      builder: (context, snapshot) {
        final local = snapshot.data;
        final offer = controller.offer;
        final palette = LuumTheme.of(context);
        final newer =
            offer != null && (local == null || offer.version > local.version);
        final same =
            offer != null &&
            local != null &&
            offer.version == local.version &&
            offer.manifest.identity == local.identity;
        return LuumSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LuumSectionHeading('Mapas sin conexión', size: 20),
              const SizedBox(height: 8),
              const Text('Territorio del Tren Maya · Normal'),
              const SizedBox(height: 4),
              Text(
                snapshot.connectionState != ConnectionState.done
                    ? 'Verificando almacenamiento…'
                    : snapshot.hasError
                    ? 'No se pudo verificar el mapa instalado.'
                    : local == null
                    ? 'No hay mapa publicado instalado.'
                    : 'Instalado · Versión ${local.version}',
              ),
              const SizedBox(height: 12),
              if (controller.installing) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    controller.percent == 100
                        ? 'Verificando e instalando…'
                        : 'Descargando · ${controller.percent ?? 0}%',
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: ColoredBox(
                    color: palette.surfaceContainer,
                    child: SizedBox(
                      height: 6,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: (controller.percent ?? 0) / 100,
                          child: SizedBox(
                            height: 6,
                            child: ColoredBox(color: palette.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ] else if (controller.busy)
                const Text('Consultando publicación…'),
              if (controller.message != null) ...[
                Semantics(liveRegion: true, child: Text(controller.message!)),
                const SizedBox(height: 8),
              ],
              if (offer != null) ...[
                Text('Versión publicada: ${offer.version}'),
                Text(
                  'Descarga: ${(offer.manifest.bytes / (1024 * 1024)).toStringAsFixed(1)} MiB',
                ),
                if (same)
                  const Text('El mapa instalado coincide con la publicación.'),
                if (!newer && !same)
                  const Text(
                    'La publicación no supera la versión instalada o su identidad es incompatible.',
                  ),
                const SizedBox(height: 8),
                if (newer)
                  LuumButton(
                    local == null ? 'Descargar mapa' : 'Actualizar mapa',
                    primary: true,
                    enabled:
                        !controller.busy &&
                        snapshot.connectionState == ConnectionState.done,
                    onPressed: () => unawaited(controller.install()),
                  ),
                const SizedBox(height: 8),
              ],
              if (controller.busy)
                LuumButton(
                  'Cancelar',
                  onPressed: controller.cancel,
                  enabled: !controller.installing || controller.percent != 100,
                )
              else
                LuumButton(
                  'Consultar mapa publicado',
                  enabled: controller.remoteAvailable,
                  onPressed: () => unawaited(controller.consult()),
                ),
              if (!controller.remoteAvailable)
                const Text('Servidor HTTPS no configurado.'),
              const SizedBox(height: 12),
              const Text('Satélite · Próximamente'),
            ],
          ),
        );
      },
    ),
  );
}
