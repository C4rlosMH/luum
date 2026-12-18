import 'dart:convert';

import '../../../../core/design/luum_tokens.dart';
import '../../application/catalog_map_layers.dart';
import '../../data/local/qa_offline_basemap.dart';

/// Presentation descriptor for a future verified, locally installed raster.
/// Construction does not open the database or certify its contents. Android
/// private storage uses absolute POSIX paths; no remote URL is accepted.
final class LuumSatelliteSource {
  LuumSatelliteSource({required String path, required int publicationYear})
    : this._(path, publicationYear);

  /// Synthetic native-renderer QA only; never attributes generated pixels to Sentinel.
  LuumSatelliteSource.qa({required String path}) : this._(path, null);

  LuumSatelliteSource._(this.path, this.publicationYear) {
    if (!path.startsWith('/') ||
        !path.endsWith('.mbtiles') ||
        path.length > 4096 ||
        RegExp(r'[\x00-\x1f\x7f\\?#%]').hasMatch(path) ||
        path
            .substring(1)
            .split('/')
            .any((part) => part.isEmpty || part == '.' || part == '..') ||
        (publicationYear != null &&
            (publicationYear! < 2015 || publicationYear! > 9999))) {
      throw const FormatException('Fuente satelital local no válida.');
    }
  }

  final String path;
  final int? publicationYear;
  String get sourceUrl => 'mbtiles://$path';
  String get attribution => publicationYear == null
      ? 'QA synthetic raster · Not satellite imagery'
      : 'Contains modified Copernicus Sentinel data ($publicationYear)';
}

/// A local style document. Only the explicitly enabled normal base uses HTTPS.
/// All catalog features keep their coordinates and snapshot identity.
abstract final class LuumMapStyle {
  static const baseUrl = 'https://tiles.openfreemap.org/planet';
  static const glyphsUrl =
      'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf';
  static const baseAttribution =
      'OpenFreeMap © OpenMapTiles Data from OpenStreetMap';
  static const satelliteId = 'luum-satellite';
  static const railId = 'luum-rail';
  static const stationsId = 'luum-stations';
  static const placesId = 'luum-places';
  static const catalogId = 'luumCatalogId';

  static String build(
    CatalogMapLayers data, {
    required LuumPalette palette,
    required bool onlineBase,
    QaOfflineBasemap? offlineBase,
    LuumSatelliteSource? satellite,
  }) {
    if (satellite != null && (onlineBase || offlineBase != null)) {
      throw ArgumentError('Elige una sola fuente cartográfica base.');
    }
    final dark = palette.surface == LuumPalette.dark.surface;
    final background = dark ? '#302A30' : '#F2EBDD';
    final green = dark ? '#3D4940' : '#D2DCC5';
    final water = dark ? '#374C58' : '#BED6D8';
    final urban = dark ? '#433A42' : '#E8DFCE';
    final road = dark ? '#675C67' : '#FCF9F1';
    final text = dark ? '#E8E1E4' : '#524C52';
    final rail = dark ? '#C89ADE' : '#633C78';
    final gold = dark ? '#D8B747' : '#997024';
    // Stable editorial colors by published section code, not list order.
    // The fallback is retained for a future/unknown section code.
    final railColors = <Object>[
      'match',
      ['get', 'code'],
      '01',
      dark ? '#F0A48A' : '#B85A3A',
      '02',
      dark ? '#F0C080' : '#A86520',
      '03',
      dark ? '#ECA1B4' : '#9E475B',
      '04',
      dark ? '#8FC9CE' : '#3D7A80',
      '05',
      dark ? '#9CB7E8' : '#4C6899',
      '06',
      dark ? '#C8B294' : '#7F6A4A',
      '07',
      dark ? '#DDA9D0' : '#935280',
      rail,
    ];
    Map<String, dynamic> source(String raw) {
      final collection = jsonDecode(raw) as Map<String, dynamic>;
      for (final feature in collection['features'] as List<dynamic>) {
        // Native renderers need not preserve string GeoJSON feature IDs.
        (feature['properties'] as Map<String, dynamic>)[catalogId] =
            feature['id'];
      }
      return {'type': 'geojson', 'data': collection};
    }

    Map<String, dynamic> baseLayer(
      String id,
      String type,
      String layer,
      Map<String, Object> paint, {
      double? minzoom,
      Map<String, Object>? layout,
    }) => {
      'id': id,
      'type': type,
      'source': 'base',
      'source-layer': layer,
      'minzoom': ?minzoom,
      'layout': ?layout,
      'paint': paint,
    };
    Map<String, dynamic> catalogLayer(
      String id,
      String type,
      Map<String, Object> paint,
    ) => {'id': id, 'type': type, 'source': id, 'paint': paint};
    return jsonEncode({
      'version': 8,
      'name': satellite != null
          ? 'Luum satélite'
          : dark
          ? 'Luum territorial oscuro'
          : 'Luum territorial claro',
      if (onlineBase) 'glyphs': offlineBase?.glyphsUrl ?? glyphsUrl,
      'sources': {
        if (satellite != null)
          satelliteId: {
            'type': 'raster',
            'url': satellite.sourceUrl,
            'tileSize': 256,
            'attribution': satellite.attribution,
          },
        if (onlineBase)
          'base': {
            'type': 'vector',
            'url': offlineBase?.sourceUrl ?? baseUrl,
            'attribution': offlineBase == null
                ? 'OpenFreeMap © OpenMapTiles Data from <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
                : QaOfflineBasemap.attribution,
          },
        railId: source(data.railGeoJson),
        stationsId: source(data.stationsGeoJson),
        placesId: source(data.placesGeoJson),
      },
      'layers': [
        {
          'id': 'territory',
          'type': 'background',
          'paint': {'background-color': background},
        },
        if (satellite != null)
          {
            'id': satelliteId,
            'type': 'raster',
            'source': satelliteId,
            'paint': {'raster-opacity': 1.0},
          },
        if (onlineBase) ...[
          baseLayer('urban', 'fill', 'landuse', {
            'fill-color': urban,
            'fill-opacity': .65,
          }, minzoom: 7),
          baseLayer('vegetation', 'fill', 'landcover', {
            'fill-color': green,
            'fill-opacity': .7,
          }, minzoom: 5),
          baseLayer('parks', 'fill', 'park', {
            'fill-color': green,
            'fill-opacity': .8,
          }, minzoom: 6),
          baseLayer('water', 'fill', 'water', {'fill-color': water}),
          baseLayer('waterways', 'line', 'waterway', {
            'line-color': water,
            'line-width': 1.5,
          }, minzoom: 7),
          baseLayer('boundaries', 'line', 'boundary', {
            'line-color': text,
            'line-opacity': .35,
            'line-width': .7,
          }),
          baseLayer('roads', 'line', 'transportation', {
            'line-color': road,
            'line-width': [
              'interpolate',
              ['linear'],
              ['zoom'],
              5,
              .5,
              10,
              1.2,
              15,
              3,
              18,
              7,
            ],
          }, minzoom: 5),
          baseLayer('buildings', 'fill', 'building', {
            'fill-color': urban,
            'fill-outline-color': road,
          }, minzoom: 13),
          baseLayer(
            'place-labels',
            'symbol',
            'place',
            {
              'text-color': text,
              'text-halo-color': background,
              'text-halo-width': 1.2,
            },
            minzoom: 3,
            layout: {
              'text-field': [
                'coalesce',
                ['get', 'name:es'],
                ['get', 'name'],
              ],
              'text-font': ['Noto Sans Regular'],
              'text-size': [
                'interpolate',
                ['linear'],
                ['zoom'],
                3,
                10,
                13,
                14,
              ],
            },
          ),
        ],
        catalogLayer(railId, 'line', {
          'line-color': railColors,
          'line-width': 2.8,
        }),
        catalogLayer(stationsId, 'circle', {
          'circle-color': background,
          'circle-radius': 5,
          'circle-stroke-color': rail,
          'circle-stroke-width': 2,
        }),
        catalogLayer(placesId, 'circle', {
          'circle-color': gold,
          'circle-radius': 6,
          'circle-stroke-color': background,
          'circle-stroke-width': 1.5,
        }),
      ],
    });
  }
}
