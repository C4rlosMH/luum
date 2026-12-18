import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:maplibre/maplibre.dart' as ml;

import '../../../../core/design/components/luum_action.dart';
import '../../../../core/design/components/luum_icon.dart';
import '../../../../core/design/luum_theme.dart';
import '../../../../core/design/luum_tokens.dart';
import '../../application/catalog_map_layers.dart';
import '../../data/local/qa_offline_basemap.dart';
import '../../data/local/qa_satellite_basemap.dart';
import '../../data/local/device_location_source.dart';
import '../../domain/entities/device_location_fix.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../map/luum_map_style.dart';
import '../map/luum_map_policy.dart';
import 'luum_rail_map.dart';
import 'luum_map_controls.dart';

/// Native renderer is enabled in the QA build. The online base starts only
/// when this map is mounted; the catalog itself always comes from local data.
class LuumCatalogMap extends StatefulWidget {
  const LuumCatalogMap({
    super.key,
    required this.viewport,
    required this.onSelection,
    required this.mode,
    required this.onModeChanged,
    required this.offline,
    this.satellite,
  });
  final CatalogViewport viewport;
  final ValueChanged<LuumMapSelection?> onSelection;
  final LuumMapMode mode;
  final ValueChanged<LuumMapMode> onModeChanged;
  final Future<QaOfflineBasemap?>? offline;
  final Future<LuumSatelliteSource>? satellite;
  static const nativeEnabled = bool.fromEnvironment('LUUM_MAPLIBRE');

  /// Owned by the retained screen, not by each renderer instance. QA checks
  /// every byte once per screen session, with hashing outside the UI isolate.
  static Future<QaOfflineBasemap>? prepareOffline() {
    const manifest = String.fromEnvironment('LUUM_QA_BASEMAP_SHA256');
    if (!kDebugMode || !nativeEnabled || manifest.isEmpty) return null;
    final timer = Stopwatch()..start();
    return getApplicationSupportDirectory().then((support) async {
      final pack = await QaOfflineBasemap.openInWorker(support, manifest);
      debugPrint(
        'Luum mapa: paquete verificado en ${timer.elapsedMilliseconds} ms',
      );
      return pack;
    });
  }

  /// Debug-only, content-addressed raster. No network and no release option.
  static Future<LuumSatelliteSource>? prepareSatellite() {
    const digest = String.fromEnvironment('LUUM_QA_RASTER_SHA256');
    if (!kDebugMode ||
        !nativeEnabled ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        digest.isEmpty) {
      return null;
    }
    return getApplicationSupportDirectory().then((support) async {
      final file = await QaSatelliteBasemap.openInWorker(support, digest);
      return LuumSatelliteSource.qa(path: file.path);
    });
  }

  @override
  State<LuumCatalogMap> createState() => _LuumCatalogMapState();
}

class _LuumCatalogMapState extends State<LuumCatalogMap> {
  bool get _online => widget.mode == LuumMapMode.online;
  bool get _fallback => widget.mode == LuumMapMode.vector;
  String? _notice;
  bool _showModes = false;
  CatalogViewport? _cachedViewport;
  CatalogMapLayers? _cachedLayers;
  (LuumPalette, bool, QaOfflineBasemap?, LuumSatelliteSource?)? _cachedStyleKey;
  String? _cachedStyle;
  LuumMapCameraSnapshot? Function()? _readCamera;
  LuumMapCameraSnapshot? _initialCamera;
  LuumMapMode? _requestedMode;

  @override
  void didUpdateWidget(covariant LuumCatalogMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewport != widget.viewport ||
        (oldWidget.mode != widget.mode && _requestedMode != widget.mode)) {
      _initialCamera = null;
      _readCamera = null;
    }
    if (oldWidget.mode != widget.mode ||
        oldWidget.viewport != widget.viewport) {
      _requestedMode = null;
    }
  }

  CatalogMapLayers _layers() {
    if (_cachedViewport != widget.viewport || _cachedLayers == null) {
      _cachedLayers = CatalogMapLayers.fromViewport(widget.viewport);
      _cachedViewport = widget.viewport;
      _cachedStyleKey = null;
      _cachedStyle = null;
    }
    return _cachedLayers!;
  }

  String _style(
    CatalogMapLayers data,
    LuumPalette palette,
    QaOfflineBasemap? pack,
    LuumSatelliteSource? satellite,
  ) {
    final key = (palette, _online, pack, satellite);
    if (_cachedStyleKey != key || _cachedStyle == null) {
      _cachedStyle = LuumMapStyle.build(
        data,
        palette: palette,
        onlineBase: _online,
        offlineBase: _online ? pack : null,
        satellite: satellite,
      );
      _cachedStyleKey = key;
    }
    return _cachedStyle!;
  }

  void _changeMode(LuumMapMode mode) {
    if (mode != widget.mode) {
      if (LuumMapPolicy.preservesContext(widget.mode, mode)) {
        // Before the old native view is removed, capture the last known camera.
        // A rapid switch while the new renderer loads may reuse its seed.
        final read = _readCamera;
        if (read != null) {
          _initialCamera = read();
        }
      } else {
        _initialCamera = null;
        widget.onSelection(null);
      }
      _readCamera = null;
      _requestedMode = mode;
    }
    setState(() {
      _showModes = false;
      _notice = null;
    });
    widget.onModeChanged(mode);
  }

  @override
  Widget build(BuildContext context) {
    final satellite = widget.satellite;
    if (!LuumCatalogMap.nativeEnabled || !kDebugMode || satellite == null) {
      return _buildNormal(context, null, null);
    }
    return FutureBuilder<LuumSatelliteSource>(
      future: satellite,
      builder: (context, snapshot) {
        final source =
            snapshot.connectionState == ConnectionState.done &&
                !snapshot.hasError &&
                snapshot.data?.publicationYear == null
            ? snapshot.data
            : null;
        final status = snapshot.connectionState != ConnectionState.done
            ? 'Verificando ráster QA…'
            : source == null
            ? 'Ráster QA no disponible'
            : null;
        if (widget.mode == LuumMapMode.satellite) {
          return _buildMap(context, null, source, status);
        }
        return _buildNormal(context, source, status);
      },
    );
  }

  Widget _buildNormal(
    BuildContext context,
    LuumSatelliteSource? satellite,
    String? satelliteStatus,
  ) {
    if (widget.mode == LuumMapMode.satellite) {
      return _buildMap(context, null, null, 'Ráster QA no disponible');
    }
    final offline = widget.offline;
    if (offline == null) {
      return _buildMap(context, null, satellite, satelliteStatus);
    }
    return FutureBuilder<QaOfflineBasemap?>(
      future: offline,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('No se pudo verificar el mapa sin conexión.'),
          );
        }
        if (snapshot.connectionState != ConnectionState.done &&
            snapshot.data == null) {
          return const Center(child: Text('Verificando mapa sin conexión…'));
        }
        return _buildMap(context, snapshot.data, satellite, satelliteStatus);
      },
    );
  }

  Widget _buildMap(
    BuildContext context,
    QaOfflineBasemap? offlineBase,
    LuumSatelliteSource? satellite,
    String? satelliteStatus,
  ) {
    Widget fallback() =>
        LuumRailMap(viewport: widget.viewport, onSelection: widget.onSelection);
    if (!LuumCatalogMap.nativeEnabled) return fallback();
    CatalogMapLayers data;
    try {
      data = _layers();
    } on FormatException {
      return fallback();
    }
    final palette = LuumTheme.of(context);
    final mode = widget.mode;
    final viewport = widget.viewport;
    final selectedSatellite = mode == LuumMapMode.satellite ? satellite : null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_fallback)
          fallback()
        else
          _NativeCatalogMap(
            key: ValueKey((
              widget.viewport,
              palette,
              mode,
              offlineBase,
              selectedSatellite,
            )),
            data: data,
            style: _style(data, palette, offlineBase, selectedSatellite),
            online: _online,
            offlineBase: offlineBase != null,
            satellite: selectedSatellite,
            initialCamera: _initialCamera,
            onCameraReady: (read) {
              if (mounted &&
                  widget.viewport == viewport &&
                  widget.mode == mode &&
                  _requestedMode == null) {
                _readCamera = read;
                _initialCamera = null;
              }
            },
            onSelection: (value) {
              if (mounted &&
                  widget.viewport == viewport &&
                  widget.mode == mode &&
                  _requestedMode == null) {
                widget.onSelection(value);
              }
            },
            onFailure: () {
              if (!mounted ||
                  widget.mode != mode ||
                  widget.viewport != viewport ||
                  _requestedMode != null) {
                return;
              }
              _initialCamera = null;
              _readCamera = null;
              widget.onSelection(null);
              final next = LuumMapPolicy.afterFailure(widget.mode);
              setState(() {
                _notice = mode == LuumMapMode.satellite
                    ? 'Ráster QA no disponible. Se muestran las referencias locales.'
                    : _online
                    ? 'Mapa base no disponible. Se muestran las referencias locales.'
                    : 'Motor cartográfico no disponible. Se conserva el visor local.';
              });
              widget.onModeChanged(next);
            },
          ),
        Positioned(
          top: 8,
          left: 12,
          child: LuumMapControl(
            label: 'Tipo de mapa',
            onTap: () => setState(() => _showModes = !_showModes),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                LuumIcon(LuumGlyph.ajustes, size: 20, color: palette.primary),
                const SizedBox(width: 4),
                const Text('Capas'),
              ],
            ),
          ),
        ),
        if (_showModes)
          Positioned(
            top: 64,
            left: 12,
            right: 72,
            bottom: 8,
            child: Align(
              alignment: Alignment.topLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Tipo de mapa',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      LuumAction(
                        label: 'Normal',
                        selected: !_fallback && _online,
                        onTap: () => _changeMode(LuumMapMode.online),
                        child: const Text('Normal'),
                      ),
                      if (satellite != null)
                        LuumAction(
                          label: 'Ráster QA',
                          selected: selectedSatellite != null,
                          onTap: () => _changeMode(LuumMapMode.satellite),
                          child: const Text('Ráster QA · Sintético'),
                        )
                      else
                        Text(satelliteStatus ?? 'Satélite · Próximamente'),
                      if (!_online && selectedSatellite == null)
                        const Text(
                          'Se muestran referencias de respaldo.',
                          style: TextStyle(fontSize: 12),
                        ),
                      if (offlineBase != null)
                        const Text(
                          'Mapa instalado · Sin conexión',
                          style: TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_notice != null && !_showModes)
          Positioned(
            top: 64,
            left: 12,
            right: 72,
            child: IgnorePointer(
              child: ColoredBox(
                color: palette.surfaceContainer,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(_notice!),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NativeCatalogMap extends StatefulWidget {
  const _NativeCatalogMap({
    super.key,
    required this.data,
    required this.style,
    required this.online,
    required this.offlineBase,
    required this.satellite,
    required this.initialCamera,
    required this.onCameraReady,
    required this.onSelection,
    required this.onFailure,
  });
  final CatalogMapLayers data;
  final String style;
  final bool online;
  final bool offlineBase;
  final LuumSatelliteSource? satellite;
  final LuumMapCameraSnapshot? initialCamera;
  final ValueChanged<LuumMapCameraSnapshot? Function()> onCameraReady;
  final ValueChanged<LuumMapSelection?> onSelection;
  final VoidCallback onFailure;

  @override
  State<_NativeCatalogMap> createState() => _NativeCatalogMapState();
}

class _NativeCatalogMapState extends State<_NativeCatalogMap> {
  ml.MapController? _controller;
  final _loadTime = Stopwatch()..start();
  bool _ready = false;
  bool _failed = false;
  int _click = 0;
  Stream<ml.UserLocation>? _locations;
  bool _locating = false;
  String? _locationNotice;
  bool get _locationSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _locate() async {
    final controller = _controller;
    if (!_ready || controller == null || _failed || _locating) return;
    setState(() {
      _locating = true;
      _locations = null;
      _locationNotice = 'Obteniendo ubicación…';
    });
    String notice;
    ml.UserLocation? location;
    try {
      final fix = await const DeviceLocationSource().locate();
      if (!mounted || _failed) return;
      final position = ml.Geographic(lon: fix.longitude, lat: fix.latitude);
      if (!LuumMapPolicy.contains(fix.longitude, fix.latitude)) {
        notice = 'Tu ubicación está fuera de la región del mapa.';
      } else {
        await controller.moveCamera(
          ml.CameraUpdate.position(
            center: position,
            zoom: LuumMapPolicy.clampZoom(14),
          ),
        );
        location = ml.UserLocation(
          position: position,
          accuracy: fix.accuracy,
          timestamp: fix.timestamp,
        );
        notice =
            'Última ubicación · precisión aproximada: ${fix.accuracy.round()} m';
      }
    } on DeviceLocationFailure catch (error) {
      notice = switch (error) {
        DeviceLocationFailure.servicesDisabled =>
          'Activa la ubicación del dispositivo.',
        DeviceLocationFailure.permissionDenied =>
          'Permiso de ubicación no concedido.',
        DeviceLocationFailure.permissionPermanentlyDenied =>
          'Activa el permiso de ubicación en los ajustes de Android.',
        DeviceLocationFailure.unavailable => 'Ubicación no disponible.',
      };
    } catch (_) {
      notice = 'No se pudo obtener o mostrar la ubicación. Intenta de nuevo.';
    }
    if (!mounted || _failed) return;
    final result = location;
    setState(() {
      _locating = false;
      _locations = result == null ? null : Stream.value(result);
      _locationNotice = notice;
    });
  }

  late final List<ml.Geographic> _points;
  late final Map<String, LuumMapSelection> _markers;

  @override
  void initState() {
    super.initState();
    _points = [];
    _markers = {};
    for (final entry in [
      (widget.data.railGeoJson, false, true),
      (widget.data.stationsGeoJson, false, false),
      (widget.data.placesGeoJson, true, false),
    ]) {
      final features =
          (jsonDecode(entry.$1) as Map<String, dynamic>)['features']
              as List<dynamic>;
      for (final feature in features) {
        final coords = feature['geometry']['coordinates'] as List<dynamic>;
        void add(List<dynamic> pair) => _points.add(
          ml.Geographic(
            lon: (pair[0] as num).toDouble(),
            lat: (pair[1] as num).toDouble(),
          ),
        );
        if (entry.$3) {
          for (final line in coords) {
            for (final pair in line as List<dynamic>) {
              add(pair as List<dynamic>);
            }
          }
        } else {
          add(coords);
          final id = feature['id'] as String;
          _markers['${entry.$2}:$id'] = (
            id: id,
            name: feature['properties']['name'] as String,
            place: entry.$2,
          );
        }
      }
    }
  }

  ml.CameraUpdate get _fit => ml.CameraUpdate.points(
    _points,
    padding: const EdgeInsets.all(24),
    maxZoom: LuumMapPolicy.fitMaxZoom,
    bearing: 0,
    pitch: 0,
  );

  LuumMapCameraSnapshot? _captureCamera() {
    if (!mounted || !_ready || _failed) return null;
    try {
      final camera = _controller?.camera;
      if (camera == null) return null;
      return LuumMapPolicy.captureCamera(
        longitude: camera.center.lon,
        latitude: camera.center.lat,
        zoom: camera.zoom,
        bearing: camera.bearing,
      );
    } catch (_) {
      return null;
    }
  }

  ml.CameraUpdate get _initialPosition {
    final saved = widget.initialCamera;
    if (saved == null) return _fit;
    return ml.CameraUpdate.position(
      center: ml.Geographic(lon: saved.longitude, lat: saved.latitude),
      zoom: saved.zoom,
      bearing: saved.bearing,
      pitch: 0,
    );
  }

  // All options are tied to the renderer key (snapshot, theme, source).
  // Reuse the object on ordinary Flutter rebuilds, including tab switches.
  late final ml.MapOptions _options = ml.MapOptions(
    style: ml.MapStyle.json(widget.style),
    initCamera: _initialPosition,
    minZoom: LuumMapPolicy.minZoom,
    maxZoom: LuumMapPolicy.maxZoom,
    maxBounds: ml.GeoBox(
      west: LuumMapPolicy.west,
      south: LuumMapPolicy.south,
      east: LuumMapPolicy.east,
      north: LuumMapPolicy.north,
    ),
    maxPitch: 0,
  );

  void _fail() {
    if (_failed) return;
    _failed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onFailure();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _select(ml.MapEventClick event) async {
    final controller = _controller;
    if (!_ready || controller == null || _failed) return;
    final request = ++_click;
    try {
      final features = await controller.queryRenderedFeatures(
        ml.QueryGeometry.rect(
          Rect.fromCenter(center: event.screenPoint, width: 24, height: 24),
        ),
        layerIds: [LuumMapStyle.placesId, LuumMapStyle.stationsId],
      );
      if (!mounted || _failed || request != _click) return;
      LuumMapSelection? selection;
      for (final feature in features) {
        final id = feature.properties[LuumMapStyle.catalogId];
        final place = feature.layerId == LuumMapStyle.placesId;
        selection = _markers['$place:$id'];
        if (selection != null) break;
      }
      widget.onSelection(selection);
    } on Exception {
      if (mounted && request == _click) _fail();
    }
  }

  Future<void> _reset() async {
    final controller = _controller;
    if (!_ready || controller == null || _failed) return;
    try {
      await controller.moveCamera(_fit);
    } on Exception {
      if (mounted) _fail();
    }
  }

  Future<void> _zoom(double delta) async {
    final controller = _controller;
    if (!_ready || controller == null || _failed) return;
    try {
      final camera = controller.camera;
      if (camera == null) return;
      final zoom = LuumMapPolicy.clampZoom(camera.zoom + delta);
      await controller.moveCamera(ml.CameraUpdate.position(zoom: zoom));
    } on Exception {
      if (mounted) _fail();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_points.isEmpty) {
      return const Center(
        child: Text('Sin geometría ni referencias en el catálogo.'),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: ml.MapLibreMap(
            options: _options,
            onMapCreated: (controller) {
              _controller = controller;
              if (kDebugMode) debugPrint('Luum mapa: motor creado');
            },
            onStyleLoaded: (_) {
              if (!mounted || _failed || _ready) return;
              if (kDebugMode) {
                debugPrint(
                  'Luum mapa: estilo listo en ${_loadTime.elapsedMilliseconds} ms',
                );
              }
              setState(() => _ready = true);
              widget.onCameraReady(_captureCamera);
            },
            onError: (_) => _fail(),
            onClick: _select,
            children: [
              if (widget.online || widget.satellite != null)
                const ml.SourceAttribution(),
              if (_locations case final locations?)
                ml.UserLocationLayer(
                  key: ValueKey(locations),
                  locations: locations,
                ),
            ],
          ),
        ),
        if (!_ready) const Center(child: Text('Preparando mapa…')),
        if (_ready)
          Positioned(
            top: 8,
            right: 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LuumMapCameraControls(
                  onReset: () => unawaited(_reset()),
                  onZoomIn: () => unawaited(_zoom(1)),
                  onZoomOut: () => unawaited(_zoom(-1)),
                ),
                if (_locationSupported) ...[
                  const SizedBox(height: 4),
                  LuumMapControl(
                    label: 'Mi ubicación',
                    onTap: () => unawaited(_locate()),
                    child: const Text('GPS', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        if (_locationNotice != null)
          Positioned(
            top: 58,
            left: 12,
            right: 84,
            child: IgnorePointer(
              child: ColoredBox(
                color: LuumTheme.of(context).surfaceContainer,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    _locationNotice!,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          bottom: 8,
          left: 8,
          right: 64,
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: ColoredBox(
                color: LuumTheme.of(context).surfaceContainer,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    widget.satellite != null
                        ? 'QA RÁSTER SINTÉTICO · No es imagen satelital'
                        : widget.online
                        ? (widget.offlineBase
                              ? '${QaOfflineBasemap.attribution} · Sin conexión'
                              : LuumMapStyle.baseAttribution)
                        : 'Referencias locales · Sin mapa base',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
