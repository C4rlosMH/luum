import 'dart:convert';

import '../../offline/application/catalog_exploration_coordinator.dart';

/// Three independent GeoJSON sources for a single verified catalog snapshot.
/// Strings are immutable; no renderer, networking, SQL or routing is involved.
final class CatalogMapLayers {
  const CatalogMapLayers._({
    required this.packageId,
    required this.version,
    required this.railGeoJson,
    required this.stationsGeoJson,
    required this.placesGeoJson,
    required this.hasMorePlaces,
    required this.hasMoreStations,
  });

  final String packageId, version;
  final String railGeoJson, stationsGeoJson, placesGeoJson;
  final bool hasMorePlaces, hasMoreStations;

  /// A provisional pilot rendering budget, not a package installation limit.
  /// Reject rather than silently truncate geometry or imply a complete route.
  static const int maxGeometryChars = 2 * 1024 * 1024;
  static const int maxVertices = 20000;
  static const int maxPointsPerLayer = 50;

  factory CatalogMapLayers.fromViewport(CatalogViewport viewport) {
    final places = viewport.places;
    final stations = viewport.stations;
    final section = viewport.section;
    if (places.packageId != stations.packageId ||
        places.packageId != section.packageId ||
        places.version != stations.version ||
        places.version != section.version) {
      throw const FormatException('Instantáneas cartográficas diferentes.');
    }
    if (places.places.length > maxPointsPerLayer ||
        stations.items.length > maxPointsPerLayer ||
        section.items.length > 50 ||
        section.hasNext) {
      throw const FormatException('Página cartográfica fuera de presupuesto.');
    }
    var remainingVertices = maxVertices;
    var remainingChars = maxGeometryChars;
    final rail = <Map<String, Object?>>[];
    for (final item in section.items) {
      remainingChars -= item.geometryJson.length;
      if (remainingChars < 0) {
        throw const FormatException('Geometrías fuera de presupuesto.');
      }
      final geometry = _railGeometry(item.geometryJson);
      final lines = geometry['coordinates'] as List<List<List<num>>>;
      for (final line in lines) {
        remainingVertices -= line.length;
      }
      if (remainingVertices < 0) {
        throw const FormatException('Exceso de vértices ferroviarios.');
      }
      rail.add(
        _feature(item.id, geometry, {
          'name': item.name,
          'code': item.code,
          'operation': item.operation,
        }),
      );
    }
    return CatalogMapLayers._(
      packageId: places.packageId,
      version: places.version,
      railGeoJson: _collection(rail),
      stationsGeoJson: _collection([
        for (final item in stations.items)
          _feature(item.id, _point(item.longitude, item.latitude), {
            'name': item.name,
            'pointRole': item.pointRole,
            'relation': item.relation,
          }),
      ]),
      placesGeoJson: _collection([
        for (final item in places.places)
          _feature(item.id, _point(item.longitude, item.latitude), {
            'name': item.name,
            'categoryId': item.categoryId,
            'municipalityId': item.municipalityId,
            'accessStatus': item.accessStatus,
          }),
      ]),
      hasMorePlaces: places.hasNext,
      hasMoreStations: stations.hasNext,
    );
  }

  static String _collection(List<Map<String, Object?>> features) =>
      jsonEncode({'type': 'FeatureCollection', 'features': features});

  static Map<String, Object?> _feature(
    String id,
    Map<String, Object?> geometry,
    Map<String, Object?> properties,
  ) => {
    'type': 'Feature',
    'id': id,
    'geometry': geometry,
    'properties': properties,
  };

  static List<num> _coordinates(Object? longitude, Object? latitude) {
    if (longitude is! num ||
        latitude is! num ||
        !longitude.isFinite ||
        !latitude.isFinite ||
        longitude < -180 ||
        longitude > 180 ||
        latitude < -90 ||
        latitude > 90) {
      throw const FormatException('Coordenada WGS84 inválida.');
    }
    return [longitude, latitude];
  }

  static Map<String, Object?> _point(double longitude, double latitude) => {
    'type': 'Point',
    'coordinates': _coordinates(longitude, latitude),
  };

  static Map<String, Object?> _railGeometry(String raw) {
    if (raw.length > maxGeometryChars) {
      throw const FormatException('Geometría fuera de presupuesto.');
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> ||
        decoded['type'] != 'MultiLineString') {
      throw const FormatException('Geometría ferroviaria no válida.');
    }
    final coordinates = decoded['coordinates'];
    if (coordinates is! List || coordinates.isEmpty) {
      throw const FormatException('Geometría ferroviaria vacía.');
    }
    var vertices = 0;
    final lines = <List<List<num>>>[];
    for (final line in coordinates) {
      if (line is! List || line.length < 2) {
        throw const FormatException('Segmento ferroviario no válido.');
      }
      vertices += line.length;
      if (vertices > maxVertices) {
        throw const FormatException('Exceso de vértices ferroviarios.');
      }
      final segment = <List<num>>[];
      for (final point in line) {
        if (point is! List || point.length != 2) {
          throw const FormatException('Vértice ferroviario no válido.');
        }
        segment.add(_coordinates(point[0], point[1]));
      }
      lines.add(segment);
    }
    return {'type': 'MultiLineString', 'coordinates': lines};
  }
}
