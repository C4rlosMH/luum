import 'dart:convert';
import 'dart:typed_data';

import '../models/offline_package_metadata.dart';
import 'strict_catalog_json.dart';

typedef CatalogRow = Map<String, Object?>;

final class OfflineCatalogFailure implements Exception {
  final String stage;
  const OfflineCatalogFailure(this.stage);
  @override
  String toString() => 'OfflineCatalogFailure($stage)';
}

/// Inmutable; no representa una autorización de instalación.
final class ValidatedOfflineCatalog {
  final CatalogRow catalog;
  final Map<String, CatalogRow> media;
  const ValidatedOfflineCatalog._(this.catalog, this.media);
}

final class OfflineCatalogValidator {
  const OfflineCatalogValidator();
  static const _schema = <String, String>{
    'sections':
        'id systemId systemSlug code name publication operation geometry',
    'relations': 'sectionId stationId editorialOrder relation verification',
    'stations': 'id municipalityId slug name referenceType operatingType verification publication longitude latitude pointRole',
    'municipalities': 'id stateId code stateCode name',
    'states': 'id code name',
    'pois': 'id municipalityId slug name categoryId locationType accessType accessStatus verification publication priority longitude latitude',
    'categories': 'id parentId slug name order active',
    'distances': 'poiSlug stationId stationName directMeters verification meaning recommended',
    'sources':
        'poiSlug id title organization url license consultedOn reference scope',
    'images': 'poiSlug id sourceId sourceUrl author license licenseUrl attribution order cover review variants',
  };
  static final _uuidPattern = RegExp(
    r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}',
  );
  static final _slugPattern = RegExp(r'[a-z0-9]+(?:-[a-z0-9]+)*');
  static final _stateCode = RegExp(r'[0-9]{2}');
  static final _municipalityCode = RegExp(r'[0-9]{5}');
  static final _sha = RegExp(r'[0-9a-f]{64}');
  static final _uri = RegExp(r'[a-z0-9][a-z0-9/_-]*\.webp');
  static const _maxInt = 2147483647;

  ValidatedOfflineCatalog validate(
    Uint8List bytes,
    OfflinePackageMetadata metadata,
  ) {
    final Object? decoded;
    try {
      decoded = const StrictCatalogJson().decode(bytes);
    } on FormatException {
      throw const OfflineCatalogFailure('json');
    }
    final editorial = metadata.schemaVersion == 2;
    final root = _row(
      decoded,
      'system sectionId ${_schema.keys.join(' ')}${editorial ? ' translations' : ''}',
    );
    final system = _row(root['system'], 'id slug name phase active');
    final sid = _uuid(system['id']);
    final slug = _slug(system['slug']);
    _text(system['name']);
    _integer(system['phase'], 1, 32767);
    _require(
      system['active'] == true &&
          sid == metadata.systemId &&
          slug == metadata.systemSlug &&
          root['sectionId'] == metadata.sectionId,
      'scope',
    );
    final tables = <String, List<CatalogRow>>{};
    for (final entry in _schema.entries) {
      tables[entry.key] = _list(root[entry.key])
          .map((v) => _row(v, entry.value))
          .toList(growable: false);
    }
    List<CatalogRow> rows(String name) => tables[name]!;
    final sections = _index(rows('sections'), 'id');
    final stations = _index(rows('stations'), 'id');
    final municipalities = _index(rows('municipalities'), 'id');
    final states = _index(rows('states'), 'id');
    final pois = _index(rows('pois'), 'id');
    final categories = _index(rows('categories'), 'id');
    _index(rows('images'), 'id');
    _require(
      sections.isNotEmpty &&
          (metadata.sectionId == null ||
              (sections.length == 1 &&
                  sections.containsKey(metadata.sectionId))),
      'scope',
    );
    final sectionCodes = <String>{};
    for (final r in sections.values) {
      _require(
        r['systemId'] == sid &&
            r['systemSlug'] == slug &&
            r['publication'] == 'publicado',
        'sections',
      );
      _require(sectionCodes.add(_text(r['code'])), 'duplicate');
      _text(r['name']);
      _text(r['operation']);
      final geo = _row(r['geometry'], 'type coordinates');
      final lines = _list(geo['coordinates']);
      _require(
        geo['type'] == 'MultiLineString' && lines.isNotEmpty,
        'geometry',
      );
      for (final raw in lines) {
        final line = _list(raw);
        _require(line.length >= 2, 'geometry');
        for (final point in line) {
          final p = _list(point);
          _require(p.length == 2, 'geometry');
          _coords(p[0], p[1]);
        }
      }
    }
    final relations = <(String, String)>{};
    final orders = <(String, int)>{};
    final linked = <String>{};
    for (final r in rows('relations')) {
      final section = _uuid(r['sectionId']);
      final station = _uuid(r['stationId']);
      final order = _integer(r['editorialOrder'], 1, _maxInt);
      _require(
        sections.containsKey(section) &&
            stations.containsKey(station) &&
            r['verification'] == 'verificado' &&
            const {
              'ubicacion_cartografica',
              'extremo_corredor',
            }.contains(r['relation']),
        'relations',
      );
      _require(
        relations.add((section, station)) && orders.add((section, order)),
        'duplicate',
      );
      linked.add(station);
    }
    _require(linked.length == stations.length, 'stations');
    final usedMunicipalities = <String>{};
    final stationSlugs = <String>{};
    for (final r in stations.values) {
      final mid = _uuid(r['municipalityId']);
      _require(
        municipalities.containsKey(mid) &&
            r['publication'] == 'publicado' &&
            r['verification'] == 'verificado' &&
            r['pointRole'] == 'referencia_cartografica_no_acceso',
        'stations',
      );
      usedMunicipalities.add(mid);
      _require(stationSlugs.add(_slug(r['slug'])), 'duplicate');
      _text(r['name']);
      _optionalText(r['referenceType']);
      _optionalText(r['operatingType']);
      _coords(r['longitude'], r['latitude']);
    }
    _require(
      usedMunicipalities.length == municipalities.length,
      'municipalities',
    );
    final stateCodes = <String>{};
    for (final r in states.values) {
      _require(stateCodes.add(_pattern(r['code'], _stateCode)), 'duplicate');
      _text(r['name']);
    }
    final municipalityCodes = <String>{};
    final usedStates = <String>{};
    for (final r in municipalities.values) {
      final stateId = _uuid(r['stateId']);
      final code = _pattern(r['code'], _municipalityCode);
      final stateCode = _pattern(r['stateCode'], _stateCode);
      _require(
        states[stateId]?['code'] == stateCode && code.startsWith(stateCode),
        'municipalities',
      );
      _require(municipalityCodes.add(code), 'duplicate');
      usedStates.add(stateId);
      _text(r['name']);
    }
    _require(usedStates.length == states.length, 'states');
    final categorySlugs = <String>{};
    for (final r in categories.values) {
      _require(categorySlugs.add(_slug(r['slug'])), 'duplicate');
      _text(r['name']);
      _integer(r['order'], 0, _maxInt);
      _bool(r['active']);
      if (r['parentId'] != null) {
        _require(categories.containsKey(_uuid(r['parentId'])), 'categories');
      }
    }
    // Recorrido iterativo amortizado lineal: no recursión por profundidad de categorías.
    final finished = <String>{};
    for (final id in categories.keys) {
      final trail = <String>{};
      String? current = id;
      while (current != null && !finished.contains(current)) {
        _require(trail.add(current), 'categoryCycle');
        current = categories[current]!['parentId'] as String?;
      }
      finished.addAll(trail);
    }
    final poiSlugs = <String>{};
    for (final r in pois.values) {
      _require(
        municipalities.containsKey(_uuid(r['municipalityId'])) &&
            r['publication'] == 'publicado',
        'pois',
      );
      _require(poiSlugs.add(_slug(r['slug'])), 'duplicate');
      if (r['categoryId'] != null) {
        _require(categories.containsKey(_uuid(r['categoryId'])), 'pois');
      }
      for (final key in [
        'name',
        'locationType',
        'accessType',
        'accessStatus',
        'verification',
        'priority',
      ]) {
        _text(r[key]);
      }
      _coords(r['longitude'], r['latitude']);
    }
    final distanceKeys = <(String, String)>{};
    for (final r in rows('distances')) {
      final poi = _slug(r['poiSlug']);
      final station = _uuid(r['stationId']);
      _require(
        poiSlugs.contains(poi) &&
            stations.containsKey(station) &&
            r['meaning'] == 'distancia_geodesica_no_recorrido' &&
            r['recommended'] == false,
        'distances',
      );
      _require(distanceKeys.add((poi, station)), 'duplicate');
      _text(r['stationName']);
      _text(r['verification']);
      _num(r['directMeters'], 0, double.maxFinite);
    }
    final sourceKeys = <(String, String)>{};
    for (final r in rows('sources')) {
      final poi = _slug(r['poiSlug']);
      final id = _uuid(r['id']);
      _require(poiSlugs.contains(poi), 'sources');
      _require(sourceKeys.add((poi, id)), 'duplicate');
      _text(r['title']);
      _text(r['scope']);
      for (final key in ['organization', 'license', 'reference']) {
        _optionalText(r[key]);
      }
      _optionalUrl(r['url']);
      _require(r['url'] != null || r['reference'] != null, 'sources');
      if (r['consultedOn'] != null) {
        final date = _text(r['consultedOn']);
        final parsed = DateTime.tryParse(date);
        _require(
          date.length == 10 &&
              parsed != null &&
              parsed.toIso8601String().substring(0, 10) == date,
          'sources',
        );
      }
    }
    if (editorial) {
      final sourced = sourceKeys.map((key) => key.$1).toSet();
      final seen = <(String, String)>{};
      for (final raw in _list(root['translations'])) {
        final row = _row(
          raw,
          'poiId poiSlug language name description relevance recommendations visitInfo',
        );
        final id = _uuid(row['poiId']);
        final slug = _slug(row['poiSlug']);
        final language = _pattern(row['language'], RegExp(r'[a-z]{2}'));
        _require(
          pois[id]?['slug'] == slug && sourced.contains(slug),
          'translations',
        );
        _require(seen.add((id, language)), 'duplicate');
        _editorialText(row['name'], 512);
        _editorialText(row['description'], 16384);
        for (final key in ['relevance', 'recommendations', 'visitInfo']) {
          if (row[key] != null) _editorialText(row[key], 16384);
        }
      }
    }
    final media = <String, CatalogRow>{};
    final covers = <String>{};
    for (final r in rows('images')) {
      final poi = _slug(r['poiSlug']);
      _uuid(r['sourceId']);
      _require(poiSlugs.contains(poi) && r['review'] == 'aprobado', 'images');
      for (final key in ['author', 'license', 'attribution']) {
        _text(r[key]);
      }
      _optionalUrl(r['sourceUrl']);
      _optionalUrl(r['licenseUrl']);
      _integer(r['order'], 0, _maxInt);
      _bool(r['cover']);
      if (r['cover'] == true) {
        _require(covers.add(poi), 'images');
      }
      final variants = _list(r['variants']);
      _require(variants.length == 2, 'variants');
      final kinds = <String>{};
      for (final item in variants) {
        final v = _row(item, 'kind uri mime width height bytes sha256 changes');
        final kind = _text(v['kind']);
        final uri = _pattern(v['uri'], _uri);
        final hash = _pattern(v['sha256'], _sha);
        _require(
          const {'portada', 'miniatura'}.contains(kind) &&
              kinds.add(kind) &&
              !uri.contains('//') &&
              uri.endsWith('/$hash/$kind.webp') &&
              v['mime'] == 'image/webp',
          'variants',
        );
        _integer(v['width'], 1, _maxInt);
        _integer(v['height'], 1, _maxInt);
        _integer(v['bytes'], 1, StrictCatalogJson.maxBytes);
        _text(v['changes']);
        final path = 'media/$uri';
        _require(!media.containsKey(path), 'duplicate');
        media[path] = v;
      }
    }
    return ValidatedOfflineCatalog._(root, Map.unmodifiable(media));
  }

  static void _require(bool condition, String stage) {
    if (!condition) throw OfflineCatalogFailure(stage);
  }

  static CatalogRow _row(Object? value, String schema) {
    final fields = schema.split(' ');
    if (value is! CatalogRow ||
        value.length != fields.length ||
        !fields.every(value.containsKey)) {
      throw const OfflineCatalogFailure('fields');
    }
    return value;
  }

  static List<Object?> _list(Object? value) {
    if (value is! List<Object?>) throw const OfflineCatalogFailure('type');
    return value;
  }

  static String _text(Object? value) {
    if (value is! String || value.trim().isEmpty || value.contains('\u0000')) {
      throw const OfflineCatalogFailure('type');
    }
    return value;
  }

  static void _editorialText(Object? value, int maxBytes) {
    final text = _text(value);
    _require(utf8.encode(text).length <= maxBytes, 'translations');
  }

  static void _optionalText(Object? value) {
    if (value != null) _text(value);
  }

  static String _pattern(Object? value, RegExp pattern) {
    final text = _text(value);
    _require(pattern.matchAsPrefix(text)?.end == text.length, 'format');
    return text;
  }

  static String _uuid(Object? value) => _pattern(value, _uuidPattern);
  static String _slug(Object? value) => _pattern(value, _slugPattern);
  static int _integer(Object? value, int min, int max) {
    if (value is! int || value < min || value > max) {
      throw const OfflineCatalogFailure('integer');
    }
    return value;
  }

  static void _bool(Object? value) {
    _require(value is bool, 'type');
  }

  static void _num(Object? value, num min, num max) {
    _require(
      value is num && value.isFinite && value >= min && value <= max,
      'number',
    );
  }

  static void _coords(Object? x, Object? y) {
    _num(x, -180, 180);
    _num(y, -90, 90);
  }

  static void _optionalUrl(Object? value) {
    if (value == null) return;
    final uri = Uri.tryParse(_text(value));
    _require(
      uri != null &&
          const {'http', 'https'}.contains(uri.scheme) &&
          uri.host.isNotEmpty,
      'url',
    );
  }

  static Map<String, CatalogRow> _index(List<CatalogRow> rows, String key) {
    final result = <String, CatalogRow>{};
    for (final r in rows) {
      final id = _uuid(r[key]);
      _require(!result.containsKey(id), 'duplicate');
      result[id] = r;
    }
    return result;
  }
}
