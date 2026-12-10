// Isolated read-only visual demo of the real local services, using a synthetic ZIP.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart'
    show CatalogDatabase;
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

import 'fixtures/catalog_preview_fixture.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  CatalogHome? home;
  CatalogDetail? detail;
  String? error;
  Directory? root;
  CatalogDatabase? database;
  try {
    final fixture = jsonDecode(catalogPreviewFixture) as Map<String, dynamic>;
    final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
    final work = await Directory.systemTemp.createTemp('luum-ui-demo-');
    root = work;
    final db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(work.uri.resolve('catalog.sqlite')),
      ),
    );
    database = db;
    final coordinator = CatalogExplorationCoordinator(db, root: work);
    final zip = File.fromUri(work.uri.resolve('demo.zip'));
    await zip.writeAsBytes(base64Decode(fixture['archive'] as String));
    await coordinator.install(
      zip,
      metadata,
      policy: OfflineMediaPolicy(
        maxEncodedBytes: 1024 * 1024,
        maxPixels: 100000,
      ),
    );
    home = await coordinator.home(metadata.scopeKey);
    if (home != null && home.places.places.isNotEmpty) {
      detail = await coordinator.detail(
        metadata.scopeKey,
        home.places.places.first.id,
        expectedPackageId: home.places.packageId,
      );
    }
  } catch (exception) {
    error = exception.runtimeType.toString();
  } finally {
    try {
      await database?.close();
      await root?.delete(recursive: true);
    } catch (exception) {
      error = 'Limpieza de la vista de prueba: ${exception.runtimeType}';
    }
  }
  runApp(_CatalogPreview(home: home, detail: detail, error: error));
}

class _CatalogPreview extends StatefulWidget {
  const _CatalogPreview({
    required this.home,
    required this.detail,
    required this.error,
  });
  final CatalogHome? home;
  final CatalogDetail? detail;
  final String? error;
  @override
  State<_CatalogPreview> createState() => _CatalogPreviewState();
}

class _CatalogPreviewState extends State<_CatalogPreview> {
  bool _dark = false;
  bool _detail = false;

  @override
  Widget build(BuildContext context) {
    final palette = _dark ? LuumPalette.dark : LuumPalette.light;
    final home = widget.home;
    final detail = widget.detail;
    return WidgetsApp(
      color: palette.surface,
      textStyle: TextStyle(color: palette.onSurface, fontSize: 16, height: 1.4),
      builder: (context, child) => ColoredBox(
        color: palette.surface,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(LuumSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Lúum',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: palette.primary,
                      ),
                    ),
                  ),
                  _Action(
                    label: _dark ? 'Tema claro' : 'Tema oscuro',
                    palette: palette,
                    onTap: () => setState(() => _dark = !_dark),
                  ),
                ],
              ),
              const SizedBox(height: LuumSpacing.sm),
              Text(
                'VISTA DE PRUEBA · CATÁLOGO SINTÉTICO',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: LuumSpacing.section),
              if (widget.error != null)
                Text('No se pudo cargar la prueba: ${widget.error}')
              else if (home == null)
                const Text('No hay catálogo activo.')
              else if (_detail && detail != null) ...[
                _Action(
                  label: 'Volver a Inicio',
                  palette: palette,
                  onTap: () => setState(() => _detail = false),
                ),
                const SizedBox(height: LuumSpacing.lg),
                Text(
                  detail.place.place.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${detail.place.municipalityName} · ${detail.place.stateName}',
                ),
                Text(detail.place.categoryName ?? 'Sin categoría'),
                Text('Acceso: ${detail.place.place.accessStatus}'),
                const SizedBox(height: LuumSpacing.xl),
                const Text(
                  'Fuentes',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                for (final source in detail.sources.items) Text(source.title),
                const SizedBox(height: LuumSpacing.lg),
                const Text(
                  'Distancias geodésicas',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                for (final distance in detail.distances.items)
                  Text(
                    '${distance.stationName}: ${distance.directMeters} m en línea directa',
                  ),
                const Text(
                  'No representa un recorrido ni una recomendación de acceso.',
                ),
                const SizedBox(height: LuumSpacing.lg),
                const Text(
                  'Atribución de medios',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                for (final image in detail.images.items.where(
                  (image) => image.kind == 'portada',
                ))
                  Text('${image.attribution} · ${image.license}'),
              ] else ...[
                const Text(
                  'Descubre el territorio',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: LuumSpacing.sm),
                Text(
                  'Instantánea local · versión ${home.places.version}',
                  style: TextStyle(color: palette.onSurfaceVariant),
                ),
                const SizedBox(height: LuumSpacing.xl),
                Wrap(
                  spacing: LuumSpacing.sm,
                  runSpacing: LuumSpacing.sm,
                  children: [
                    for (final category in home.categories.items)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.primaryContainer,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          child: Text(
                            category.name,
                            style: TextStyle(color: palette.onPrimaryContainer),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: LuumSpacing.section),
                if (home.places.places.isEmpty)
                  const Text('Sin lugares en esta página.'),
                for (final place in home.places.places) ...[
                  Container(
                    padding: const EdgeInsets.all(LuumSpacing.lg),
                    decoration: BoxDecoration(
                      color: palette.surfaceContainer,
                      borderRadius: BorderRadius.circular(LuumRadii.xl),
                      border: Border.all(color: palette.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text('Acceso: ${place.accessStatus}'),
                        if (detail != null &&
                            detail.place.place.id == place.id) ...[
                          const SizedBox(height: LuumSpacing.md),
                          _Action(
                            label: 'Consultar ficha',
                            palette: palette,
                            onTap: () => setState(() => _detail = true),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: LuumSpacing.md),
                ],
                Text(
                  'Sin conexión a Aura beh. Los registros son de prueba, no destinos reales.',
                  style: TextStyle(
                    fontSize: 13,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.palette,
    required this.onTap,
  });
  final String label;
  final LuumPalette palette;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: LuumSpacing.minimumTapTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: LuumSpacing.md,
          vertical: LuumSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: palette.primary,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: palette.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
