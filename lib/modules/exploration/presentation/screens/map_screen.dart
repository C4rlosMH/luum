import 'package:flutter/widgets.dart';

import '../../data/local/qa_offline_basemap.dart';
import '../controllers/basemap_controller.dart';

import '../../../../core/design/components/luum_navigation.dart';
import '../../../../core/design/layout/luum_shell.dart';
import '../components/luum_catalog_map.dart';
import '../components/luum_map_controls.dart';
import '../components/luum_map_context_sheet.dart';
import '../map/luum_map_style.dart';
import '../controllers/exploration_preview_controller.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';

/// Immersive content inside the existing shell: header and navigation are owned
/// by the composition root, not by this screen.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.controller, this.basemap});
  final BasemapController? basemap;
  final ExplorationPreviewController controller;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LuumMapSelection? _selected;
  CatalogViewport? _selectionViewport;
  bool _expanded = false;
  // Lazy: opening Inicio never triggers map I/O. The retained screen also
  // keeps the verified resource future across viewport/filter replacement.
  late final _offline = LuumCatalogMap.prepareOffline;
  late final Future<LuumSatelliteSource>? _satellite =
      LuumCatalogMap.prepareSatellite();
  Future<QaOfflineBasemap?>? _source;
  Future<QaOfflineBasemap?>? _resolved;
  Future<QaOfflineBasemap?>? _mapFuture() {
    final installed = widget.basemap?.map;
    if (installed == null) return _resolved ??= _offline();
    if (!identical(_source, installed)) {
      _source = installed;
      _resolved = installed.then((map) async => map ?? await _offline());
    }
    return _resolved;
  }

  void _openPlace(String id) {
    final controller = widget.controller;
    if (!controller.canRead || controller.loading) return;
    controller.selectDestination(LuumDestination.inicio);
    controller.openPlace(id);
  }

  @override
  Widget build(BuildContext context) {
    final basemap = widget.basemap;
    if (basemap == null || !LuumCatalogMap.nativeEnabled) {
      return _build(context);
    }
    return ListenableBuilder(
      listenable: basemap,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final controller = widget.controller;
    final viewport = controller.viewport;
    final selected = _selectionViewport == viewport ? _selected : null;
    return Padding(
      padding: EdgeInsets.only(bottom: LuumShell.bottomSpace(context)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: viewport == null
                    ? Center(
                        child: Text(
                          controller.mapLoading
                              ? 'Consultando territorio…'
                              : 'Cartografía aún no disponible',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : LuumCatalogMap(
                        viewport: viewport,
                        offline: LuumCatalogMap.nativeEnabled
                            ? _mapFuture()
                            : null,
                        satellite: _satellite,
                        mode: controller.mapMode,
                        onModeChanged: controller.selectMapMode,
                        onSelection: (value) {
                          if (!mounted || controller.viewport != viewport) {
                            return;
                          }
                          setState(() {
                            _selectionViewport = viewport;
                            _selected = value;
                          });
                        },
                      ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * (_expanded ? .52 : .36),
                ),
                child: LuumMapContextSheet(
                  controller: controller,
                  selected: selected,
                  expanded: _expanded,
                  onToggle: () => setState(() => _expanded = !_expanded),
                  onOpenPlace: _openPlace,
                  onClear: () => setState(() => _selected = null),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
