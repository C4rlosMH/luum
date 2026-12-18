import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:maplibre/maplibre.dart' as ml;
import 'package:path_provider/path_provider.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/exploration/application/catalog_map_layers.dart';
import 'package:luum/modules/exploration/data/local/qa_satellite_basemap.dart';
import 'package:luum/modules/exploration/presentation/map/luum_map_style.dart';
import 'package:luum/modules/offline/data/local/active_catalog_reader.dart';

// Standalone debug entrypoint. Does not open the real catalog, account or API.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kDebugMode || !Platform.isAndroid) {
    runApp(
      const _Shell(child: Center(child: Text('QA solo en Android debug.'))),
    );
    return;
  }
  try {
    const digest = String.fromEnvironment('LUUM_QA_RASTER_SHA256');
    final support = await getApplicationSupportDirectory();
    final file = await QaSatelliteBasemap.openInWorker(support, digest);
    final source = LuumSatelliteSource.qa(path: file.path);
    final data = CatalogMapLayers.fromViewport((
      places: ActivePlacesPage(
        packageId: 'qa',
        version: '1',
        places: [
          const ActivePlace(
            id: 'qa-poi',
            slug: 'qa-poi',
            name: 'POI sintético',
            municipalityId: 'qa',
            categoryId: null,
            accessStatus: 'no_verificado',
            longitude: -89.1,
            latitude: 20.9,
          ),
        ],
      ),
      stations: ActiveCatalogPage<ActiveStation>(
        packageId: 'qa',
        version: '1',
        items: [
          (
            id: 'qa-station',
            name: 'Estación sintética',
            municipalityId: 'qa',
            longitude: -89.5,
            latitude: 20.6,
            pointRole: 'referencia',
            editorialOrder: 1,
            relation: 'ubicacion_cartografica',
          ),
        ],
      ),
      section: ActiveCatalogPage<ActiveSectionGeometry>(
        packageId: 'qa',
        version: '1',
        items: [
          (
            id: 'qa-section',
            code: '01',
            name: 'Tramo sintético',
            operation: 'no_confirmado',
            geometryJson: '{"type":"MultiLineString","coordinates":[[[-89.8,20.4],[-89.5,20.6],[-89.1,20.9]]]}',
          ),
        ],
      ),
    ));
    runApp(
      _Shell(
        child: _Pilot(data: data, source: source),
      ),
    );
  } catch (error) {
    debugPrint('QA_RASTER_VERIFY_ERROR: ${error.runtimeType}');
    runApp(
      const _Shell(child: Center(child: Text('Archivo QA no verificado.'))),
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: const Color(0xff242424),
    builder: (context, _) => ColoredBox(
      color: const Color(0xffffffff),
      child: SafeArea(
        child: DefaultTextStyle(
          style: const TextStyle(color: Color(0xff161616), fontSize: 15),
          child: child,
        ),
      ),
    ),
  );
}

class _Pilot extends StatefulWidget {
  const _Pilot({required this.data, required this.source});
  final CatalogMapLayers data;
  final LuumSatelliteSource source;
  @override
  State<_Pilot> createState() => _PilotState();
}

class _PilotState extends State<_Pilot> {
  bool _ready = false;
  bool _failed = false;
  late final _options = ml.MapOptions(
    style: ml.MapStyle.json(
      LuumMapStyle.build(
        widget.data,
        palette: LuumPalette.light,
        onlineBase: false,
        satellite: widget.source,
      ),
    ),
    initCamera: ml.CameraUpdate.position(
      center: ml.Geographic(lon: -89.45, lat: 20.65),
      zoom: 8,
    ),
    minZoom: 6,
    maxZoom: 10,
    maxPitch: 0,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'QA RÁSTER SINTÉTICO · No es imagen satelital',
          textAlign: TextAlign.center,
        ),
      ),
      Expanded(
        child: ml.MapLibreMap(
          options: _options,
          onStyleLoaded: (_) {
            if (!mounted) return;
            debugPrint('QA_RASTER_STYLE_READY');
            setState(() => _ready = true);
          },
          onError: (_) {
            if (!mounted) return;
            debugPrint('QA_RASTER_NATIVE_ERROR');
            setState(() => _failed = true);
          },
          children: const [ml.SourceAttribution()],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          _failed
              ? 'Error nativo · revisar log'
              : _ready
              ? 'Estilo listo · confirmar teselas y capas visualmente'
              : 'Preparando renderer…',
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}
