import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/design/luum_tokens.dart';
import 'package:luum/modules/exploration/application/catalog_map_layers.dart';
import 'package:luum/modules/exploration/presentation/map/luum_map_style.dart';
import 'package:luum/modules/exploration/data/local/qa_offline_basemap.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/active_catalog_reader.dart';

const geometry =
    '{"type":"MultiLineString","coordinates":'
    '[[[-92,17],[-91,18]],[[-90,18],[-89,19]]]}';

CatalogViewport viewport({
  String rail = geometry,
  String stationVersion = '1',
  double longitude = -91.5,
  bool empty = false,
  bool more = false,
}) => (
  places: ActivePlacesPage(
    packageId: 'p',
    version: '1',
    hasNext: more,
    places: [
      if (!empty)
        ActivePlace(
          id: 'poi',
          slug: 'poi',
          name: 'Lugar',
          municipalityId: 'm',
          categoryId: 'c',
          accessStatus: 'no_verificado',
          longitude: longitude,
          latitude: 17.5,
        ),
    ],
  ),
  stations: ActiveCatalogPage<ActiveStation>(
    packageId: 'p',
    version: stationVersion,
    items: [
      if (!empty)
        (
          id: 'station',
          name: 'Estación',
          municipalityId: 'm',
          longitude: -91.0,
          latitude: 17.0,
          pointRole: 'referencia',
          editorialOrder: 1,
          relation: 'ubicacion_cartografica',
        ),
    ],
  ),
  section: ActiveCatalogPage<ActiveSectionGeometry>(
    packageId: 'p',
    version: '1',
    items: [
      if (!empty)
        (
          id: 'section',
          code: '01',
          name: 'Tramo',
          operation: 'no_confirmado',
          geometryJson: rail,
        ),
    ],
  ),
);

List<dynamic> features(String raw) =>
    (jsonDecode(raw) as Map<String, dynamic>)['features'] as List<dynamic>;

void main() {
  Future<({Directory support, String digest})> packageFixture() async {
    final support = await Directory.systemTemp.createTemp('luum-map-test-');
    addTearDown(() => support.delete(recursive: true));
    final entries = {
      'territory.mbtiles': [1, 2, 3],
      'fonts/OFL.txt': [4, 5],
      'fonts/Noto Sans Regular/0-255.pbf': [6, 7],
    };
    final manifest = utf8.encode(
      jsonEncode({
        'schema': 1,
        'files': entries.map(
          (name, bytes) => MapEntry(name, {
            'bytes': bytes.length,
            'sha256': sha256.convert(bytes).toString(),
          }),
        ),
      }),
    );
    final digest = sha256.convert(manifest).toString();
    final root = support.uri.resolve('qa-basemap-$digest/');
    for (final entry in entries.entries) {
      final file = File.fromUri(root.resolve(entry.key));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(entry.value);
    }
    await File.fromUri(root.resolve('manifest.json')).writeAsBytes(manifest);
    return (support: support, digest: digest);
  }

  test('satélite local usa ráster MBTiles sin fuentes ni glifos remotos', () {
    final data = CatalogMapLayers.fromViewport(viewport());
    final satellite = LuumSatelliteSource(
      path: '/data/user/0/luum/files/satellite.mbtiles',
      publicationYear: 2026,
    );
    final raw = LuumMapStyle.build(
      data,
      palette: LuumPalette.light,
      onlineBase: false,
      satellite: satellite,
    );
    final style = jsonDecode(raw) as Map<String, dynamic>;
    final sources = style['sources'] as Map<String, dynamic>;
    expect(raw, isNot(contains('https://')));
    expect(style.containsKey('glyphs'), isFalse);
    expect(style.containsKey('sprite'), isFalse);
    expect(sources.containsKey('base'), isFalse);
    expect(sources[LuumMapStyle.satelliteId], {
      'type': 'raster',
      'url': 'mbtiles:///data/user/0/luum/files/satellite.mbtiles',
      'tileSize': 256,
      'attribution': 'Contains modified Copernicus Sentinel data (2026)',
    });
    final layers = style['layers'] as List<dynamic>;
    expect(layers.map((layer) => layer['id']), [
      'territory',
      LuumMapStyle.satelliteId,
      LuumMapStyle.railId,
      LuumMapStyle.stationsId,
      LuumMapStyle.placesId,
    ]);
    expect(layers[1]['type'], 'raster');
    expect(layers[1]['source'], LuumMapStyle.satelliteId);
  });

  test(
    'satélite conserva exactamente fuentes y capas editoriales en ambos temas',
    () {
      final data = CatalogMapLayers.fromViewport(viewport());
      final satellite = LuumSatelliteSource(
        path: '/private/satellite.mbtiles',
        publicationYear: 2026,
      );
      for (final palette in [LuumPalette.light, LuumPalette.dark]) {
        final normal = jsonDecode(
          LuumMapStyle.build(data, palette: palette, onlineBase: true),
        ) as Map<String, dynamic>;
        final raster = jsonDecode(
          LuumMapStyle.build(
            data,
            palette: palette,
            onlineBase: false,
            satellite: satellite,
          ),
        ) as Map<String, dynamic>;
        final ids = [
          LuumMapStyle.railId,
          LuumMapStyle.stationsId,
          LuumMapStyle.placesId,
        ];
        for (final id in ids) {
          expect(raster['sources'][id], normal['sources'][id]);
        }
        final baseLayers = normal['layers'] as List<dynamic>;
        final rasterLayers = raster['layers'] as List<dynamic>;
        expect(
          rasterLayers.where((layer) => ids.contains(layer['id'])),
          baseLayers.where((layer) => ids.contains(layer['id'])),
        );
      }
    },
  );

  test('satélite rechaza fuentes remotas, relativas o rutas ambiguas', () {
    for (final path in [
      'https://example.test/map.mbtiles',
      'relative.mbtiles',
      '/private/../map.mbtiles',
      '/private//map.mbtiles',
      '/private/map.mbtiles?x=1',
      '/private/map.mbtiles#x',
      '/private/%2e%2e/map.mbtiles',
      '/private/map.png',
      '/private/./map.mbtiles',
      r'/private\map.mbtiles',
    ]) {
      expect(
        () => LuumSatelliteSource(path: path, publicationYear: 2026),
        throwsFormatException,
      );
    }
  });

  test('satélite rechaza combinar fuentes normales y ráster', () async {
    final data = CatalogMapLayers.fromViewport(viewport());
    final satellite = LuumSatelliteSource(
      path: '/private/satellite.mbtiles',
      publicationYear: 2026,
    );
    final fixture = await packageFixture();
    final normal = await QaOfflineBasemap.open(fixture.support, fixture.digest);
    expect(
      () => LuumMapStyle.build(
        data,
        palette: LuumPalette.light,
        onlineBase: true,
        satellite: satellite,
      ),
      throwsArgumentError,
    );
    expect(
      () => LuumMapStyle.build(
        data,
        palette: LuumPalette.light,
        onlineBase: false,
        offlineBase: normal,
        satellite: satellite,
      ),
      throwsArgumentError,
    );
  });

  test('atribución satelital exige año explícito válido', () {
    for (final year in [0, 2014, 10000]) {
      expect(
        () => LuumSatelliteSource(
          path: '/private/map.mbtiles',
          publicationYear: year,
        ),
        throwsFormatException,
      );
    }
    final satellite = LuumSatelliteSource(
      path: '/private/map.mbtiles',
      publicationYear: 2025,
    );
    expect(
      satellite.attribution,
      'Contains modified Copernicus Sentinel data (2025)',
    );
  });

  test(
    'mapa normal offline mantiene capas y no solicita recursos HTTPS',
    () async {
      final fixture = await packageFixture();
      final pack = await QaOfflineBasemap.open(fixture.support, fixture.digest);
      final data = CatalogMapLayers.fromViewport(viewport());
      for (final palette in [LuumPalette.light, LuumPalette.dark]) {
        final remote = jsonDecode(
          LuumMapStyle.build(data, palette: palette, onlineBase: true),
        );
        final raw = LuumMapStyle.build(
          data,
          palette: palette,
          onlineBase: true,
          offlineBase: pack,
        );
        final local = jsonDecode(raw);
        expect(raw, isNot(contains('https://')));
        expect(local['layers'], remote['layers']);
        expect(local['sources']['base']['url'], startsWith('mbtiles://'));
        expect(local['glyphs'], endsWith('/fonts/{fontstack}/{range}.pbf'));
        for (final id in [
          LuumMapStyle.railId,
          LuumMapStyle.stationsId,
          LuumMapStyle.placesId,
        ]) {
          expect(local['sources'][id], remote['sources'][id]);
        }
      }
    },
  );

  test('rechaza MBTiles alterado aunque conserve su longitud', () async {
    final fixture = await packageFixture();
    final file = File.fromUri(
      fixture.support.uri.resolve(
        'qa-basemap-${fixture.digest}/territory.mbtiles',
      ),
    );
    await file.writeAsBytes([9, 2, 3]);
    await expectLater(
      QaOfflineBasemap.open(fixture.support, fixture.digest),
      throwsFormatException,
    );
  });

  test('verificación en isolate conserva el contrato de integridad', () async {
    final fixture = await packageFixture();
    final pack = await QaOfflineBasemap.openInWorker(
      fixture.support,
      fixture.digest,
    );
    expect(pack.sourceUrl, startsWith('mbtiles://'));
    final file = File.fromUri(pack.directory.uri.resolve('territory.mbtiles'));
    await file.writeAsBytes([9, 2, 3]);
    await expectLater(
      QaOfflineBasemap.openInWorker(fixture.support, fixture.digest),
      throwsFormatException,
    );
  });

  test('rechaza identidad QA inválida', () async {
    final fixture = await packageFixture();
    await expectLater(
      QaOfflineBasemap.open(fixture.support, '../mapa'),
      throwsFormatException,
    );
  });

  test('estilo local no solicita recursos externos y conserva geometría', () {
    final data = CatalogMapLayers.fromViewport(viewport());
    final raw = LuumMapStyle.build(
      data,
      palette: LuumPalette.dark,
      onlineBase: false,
    );
    final style = jsonDecode(raw) as Map<String, dynamic>;
    final sources = style['sources'] as Map<String, dynamic>;
    expect(
      sources.keys,
      unorderedEquals([
        LuumMapStyle.railId,
        LuumMapStyle.stationsId,
        LuumMapStyle.placesId,
      ]),
    );
    expect(style['version'], 8);
    expect(raw, isNot(contains('https://')));
    expect(style.containsKey('glyphs'), isFalse);
    expect(style.containsKey('sprite'), isFalse);
    final rail = sources[LuumMapStyle.railId]['data']['features'].single;
    expect(rail['geometry'], jsonDecode(geometry));
    final poi = sources[LuumMapStyle.placesId]['data']['features'].single;
    expect(poi['properties'][LuumMapStyle.catalogId], 'poi');
    expect(poi['properties']['accessStatus'], 'no_verificado');
  });

  test('mapa base optativo mantiene las mismas capas de catálogo', () {
    final data = CatalogMapLayers.fromViewport(viewport());
    Map<String, dynamic> style(bool online, LuumPalette palette) => jsonDecode(
      LuumMapStyle.build(data, palette: palette, onlineBase: online),
    ) as Map<String, dynamic>;
    final local = style(false, LuumPalette.light);
    final remote = style(true, LuumPalette.light);
    final sources = remote['sources'] as Map<String, dynamic>;
    expect(sources['base']['url'], LuumMapStyle.baseUrl);
    expect(sources['base']['type'], 'vector');
    expect(remote['glyphs'], LuumMapStyle.glyphsUrl);
    for (final id in [
      LuumMapStyle.railId,
      LuumMapStyle.stationsId,
      LuumMapStyle.placesId,
    ]) {
      expect(sources[id], local['sources'][id]);
    }
    expect(
      (remote['layers'] as List<dynamic>).last['id'],
      LuumMapStyle.placesId,
    );
    final dark = style(true, LuumPalette.dark);
    expect(dark['sources'], remote['sources']);
    expect(
      dark['layers'].first['paint'],
      isNot(remote['layers'].first['paint']),
    );
  });

  test('colores ferroviarios identifican los siete códigos, con respaldo', () {
    final data = CatalogMapLayers.fromViewport(viewport());
    for (final palette in [LuumPalette.light, LuumPalette.dark]) {
      final style = jsonDecode(
        LuumMapStyle.build(data, palette: palette, onlineBase: false),
      );
      final layer = (style['layers'] as List<dynamic>).singleWhere(
        (layer) => layer['id'] == LuumMapStyle.railId,
      );
      final colors = layer['paint']['line-color'] as List<dynamic>;
      expect(colors.take(2), [
        'match',
        ['get', 'code'],
      ]);
      expect(
        [for (var i = 2; i < colors.length - 1; i += 2) colors[i]],
        ['01', '02', '03', '04', '05', '06', '07'],
      );
      expect(
        {for (var i = 3; i < colors.length - 1; i += 2) colors[i]}.length,
        7,
      );
      expect(colors.last, palette == LuumPalette.dark ? '#C89ADE' : '#633C78');
    }
  });

  test('conserva segmentos separados y orden longitud/latitud', () {
    final data = CatalogMapLayers.fromViewport(viewport(more: true));
    expect(data.packageId, 'p');
    expect(data.version, '1');
    expect(data.hasMorePlaces, isTrue);
    expect(data.hasMoreStations, isFalse);
    final rail = features(data.railGeoJson).single as Map<String, dynamic>;
    expect(rail['geometry'], jsonDecode(geometry));
    final places = features(data.placesGeoJson).single as Map<String, dynamic>;
    expect(places['geometry'], {
      'type': 'Point',
      'coordinates': [-91.5, 17.5],
    });
    expect(places['properties']['accessStatus'], 'no_verificado');
    expect(features(data.stationsGeoJson).length, 1);
  });

  test('representa varios tramos sin unir sus segmentos', () {
    final base = viewport();
    final first = base.section.items.single;
    final second = (
      id: 'section-2',
      code: '02',
      name: 'Otro tramo',
      operation: 'no_confirmado',
      geometryJson: geometry,
    );
    final all = (
      places: base.places,
      stations: base.stations,
      section: ActiveCatalogPage<ActiveSectionGeometry>(
        packageId: 'p',
        version: '1',
        items: [first, second],
      ),
    );
    final rail = features(CatalogMapLayers.fromViewport(all).railGeoJson);
    expect(rail.map((e) => e['id']), ['section', 'section-2']);
    for (final feature in rail) {
      expect(feature['geometry'], jsonDecode(geometry));
    }
  });

  test('no inventa geometrías ni puntos para una página vacía', () {
    final data = CatalogMapLayers.fromViewport(viewport(empty: true));
    expect(features(data.railGeoJson), isEmpty);
    expect(features(data.stationsGeoJson), isEmpty);
    expect(features(data.placesGeoJson), isEmpty);
  });

  test('rechaza mezclar instantáneas', () {
    expect(
      () => CatalogMapLayers.fromViewport(viewport(stationVersion: '2')),
      throwsFormatException,
    );
  });

  test('rechaza coordenadas fuera de WGS84 y no finitas', () {
    for (final longitude in [181.0, double.nan, double.infinity]) {
      expect(
        () => CatalogMapLayers.fromViewport(viewport(longitude: longitude)),
        throwsFormatException,
      );
    }
  });

  test('rechaza geometría incompatible o vértices incorrectos', () {
    for (final raw in [
      '{}',
      '{"type":"MultiLineString","coordinates":[]}',
      '{"type":"MultiLineString","coordinates":[[[1,2]]]}',
      '{"type":"MultiLineString","coordinates":[[[1,91],[2,3]]]}',
    ]) {
      expect(
        () => CatalogMapLayers.fromViewport(viewport(rail: raw)),
        throwsFormatException,
      );
    }
  });

  test('rechaza exceso de vértices sin truncar', () {
    final raw = jsonEncode({
      'type': 'MultiLineString',
      'coordinates': [
        List.generate(CatalogMapLayers.maxVertices + 1, (i) => [0, 0]),
      ],
    });
    expect(
      () => CatalogMapLayers.fromViewport(viewport(rail: raw)),
      throwsFormatException,
    );
  });
}
