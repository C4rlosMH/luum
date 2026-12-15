import 'package:drift/drift.dart';

import '../../../../core/geography/geo_bounds.dart';
import '../../../../core/persistence/catalog/catalog_database.dart';

/// A place reference, not an access point or a route recommendation.
final class ActivePlace {
  final String id;
  final String slug;
  final String name;
  final String municipalityId;
  final String? categoryId;
  final String accessStatus;
  final double longitude;
  final double latitude;
  final ActivePlaceCover? cover;

  const ActivePlace({
    required this.id,
    required this.slug,
    required this.name,
    required this.municipalityId,
    required this.categoryId,
    required this.accessStatus,
    required this.longitude,
    required this.latitude,
    this.cover,
  });
}

/// Metadata for a single approved cover, selected inside the active snapshot.
typedef ActivePlaceCover = ({
  String thumbnailSha256,
  String coverSha256,
  int thumbnailWidth,
  int coverWidth,
  String attribution,
  String license,
});

final class ActivePlacesPage {
  final String packageId;
  final String version;
  final List<ActivePlace> places;
  final bool hasNext;
  ActivePlacesPage({
    required this.packageId,
    required this.version,
    this.hasNext = false,
    required List<ActivePlace> places,
  }) : places = List.unmodifiable(places);
}

/// Immutable result tied to a particular active snapshot.
final class ActiveCatalogPage<T> {
  final String packageId;
  final String version;
  final List<T> items;
  final bool hasNext;
  ActiveCatalogPage({
    required this.packageId,
    required this.version,
    this.hasNext = false,
    required Iterable<T> items,
  }) : items = List.unmodifiable(items);
}

/// Caller must refresh its selection after an update or rollback.
final class ActiveSnapshotChanged implements Exception {
  final String expectedPackageId;
  final String? actualPackageId;
  const ActiveSnapshotChanged(this.expectedPackageId, this.actualPackageId);
}

typedef ActiveMunicipality = ({
  String id,
  String code,
  String name,
  String stateId,
  String stateCode,
  String stateName,
});
typedef ActiveCategory = ({
  String id,
  String? parentId,
  String slug,
  String name,
});
typedef ActiveSection = ({
  String id,
  String code,
  String name,
  String operation,
});

/// Original verified GeoJSON for one published section. Not a travel route.
typedef ActiveSectionGeometry = ({
  String id,
  String code,
  String name,
  String operation,
  String geometryJson,
});
typedef ActiveStation = ({
  String id,
  String name,
  String municipalityId,
  double longitude,
  double latitude,
  String pointRole,
  int editorialOrder,
  String relation,
});
typedef ActiveSource = ({
  String id,
  String title,
  String? organization,
  String? url,
  String? license,
  String? consultedOn,
  String? reference,
  String scope,
});
typedef ActiveDistance = ({
  String stationId,
  String stationName,
  double directMeters,
  String verification,
  String meaning,
  bool recommended,
});
typedef ActiveImageVariant = ({
  String imageId,
  String kind,
  String sha256,
  int bytes,
  int width,
  int height,
  String attribution,
  String author,
  String license,
  String? licenseUrl,
  bool cover,
});
typedef ActivePlaceTranslation = ({
  String language,
  String name,
  String description,
  String? relevance,
  String? recommendations,
  String? visitInfo,
});

typedef ActivePlaceDetail = ({
  ActivePlace place,
  String municipalityName,
  String stateName,
  String? categoryName,
  String locationType,
  String accessType,
  String verification,
  String priority,
  ActivePlaceTranslation? translation,
});

/// Read-only source. The coordinator must check availability before serving.
/// Every query selects the head and rows in the same transaction.
final class ActiveCatalogReader {
  final CatalogDatabase _db;
  const ActiveCatalogReader(this._db);

  Future<ActiveCatalogPage<T>?> _page<T>(
    String scopeKey,
    String sql,
    List<Variable<Object>> arguments,
    T Function(QueryRow) map, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
    bool lookAhead = false,
  }) async {
    RangeError.checkValueInInterval(limit, 1, 100, 'limit');
    RangeError.checkValueInInterval(offset, 0, 2147483647, 'offset');
    return _db.transaction(() async {
      final head = await _db
          .customSelect(
            'SELECT p.package_id, p.version FROM catalog_heads h JOIN catalog_packages p '
            'ON p.scope_key = h.scope_key AND p.package_id = h.active_package_id '
            'WHERE h.scope_key = ?',
            variables: [Variable<String>(scopeKey)],
          )
          .getSingleOrNull();
      final id = head?.read<String>('package_id');
      if (expectedPackageId != null && expectedPackageId != id) {
        throw ActiveSnapshotChanged(expectedPackageId, id);
      }
      if (head == null || id == null) {
        return null;
      }
      final rows = await _db
          .customSelect(
            '$sql LIMIT ? OFFSET ?',
            variables: [
              Variable<String>(id),
              ...arguments,
              Variable<int>(lookAhead ? limit + 1 : limit),
              Variable<int>(offset),
            ],
          )
          .get();
      return ActiveCatalogPage<T>(
        packageId: id,
        version: head.read<String>('version'),
        items: rows.take(limit).map(map),
        hasNext: lookAhead && rows.length > limit,
      );
    });
  }

  static ActivePlace _place(QueryRow r, {ActivePlaceCover? cover}) =>
      ActivePlace(
        id: r.read<String>('id'),
        slug: r.read<String>('slug'),
        name: r.read<String>('name'),
        municipalityId: r.read<String>('municipality_id'),
        categoryId: r.readNullable<String>('category_id'),
        accessStatus: r.read<String>('access_status'),
        longitude: r.read<double>('longitude'),
        latitude: r.read<double>('latitude'),
        cover: cover,
      );

  static String _boundsClause(GeoBounds? bounds) {
    if (bounds == null) {
      return '';
    }
    final longitude = bounds.crossesAntimeridian
        ? '(longitude >= ? OR longitude <= ?)'
        : 'longitude BETWEEN ? AND ?';
    return 'AND latitude BETWEEN ? AND ? AND $longitude ';
  }

  static List<Variable<Object>> _boundsVariables(GeoBounds? bounds) => [
    if (bounds != null) ...[
      Variable<double>(bounds.south),
      Variable<double>(bounds.north),
      Variable<double>(bounds.west),
      Variable<double>(bounds.east),
    ],
  ];

  // Only fixed SQL expressions enter this helper, never user input.
  // Preserve ñ as distinct from n; normalize its uppercase counterpart.
  // Vowels with precomposed acute accents or diaeresis are folded.
  static String _searchExpression(String expression) {
    const replacements = {
      'Á': 'a',
      'á': 'a',
      'É': 'e',
      'é': 'e',
      'Í': 'i',
      'í': 'i',
      'Ó': 'o',
      'ó': 'o',
      'Ú': 'u',
      'ú': 'u',
      'Ü': 'u',
      'ü': 'u',
      'Ñ': 'ñ',
    };
    var result = expression;
    for (final entry in replacements.entries) {
      result = "replace($result, '${entry.key}', '${entry.value}')";
    }
    return 'lower($result)';
  }

  /// Literal search with Spanish case/vowel accent folding. No wildcard,
  /// transliteration, fuzzy search or general Unicode normalization.
  Future<ActivePlacesPage?> places(
    String scopeKey, {
    int limit = 50,
    int offset = 0,
    String? query,
    String? categoryId,
    String? municipalityId,
    String? expectedPackageId,
    GeoBounds? bounds,
  }) async {
    final q = query?.trim();
    if (q != null && q.length > 120) {
      throw ArgumentError.value(
        query,
        'query',
        'Maximum 120 UTF-16 code units',
      );
    }
    final page = await _page<ActivePlace>(
      scopeKey,
      'SELECT p.id, p.slug, p.name, p.municipality_id, p.category_id, p.access_status, p.longitude, p.latitude '
      ', i.attribution AS cover_attribution, i.license AS cover_license, '
      't.sha256 AS thumbnail_sha, t.width AS thumbnail_width, '
      'v.sha256 AS cover_sha, v.width AS cover_width '
      'FROM pois p '
      'LEFT JOIN poi_images i ON i.package_id = p.package_id AND i.poi_id = p.id '
      "AND i.review = 'aprobado' AND i.cover = 1 "
      "LEFT JOIN image_variants t ON t.package_id = i.package_id AND t.image_id = i.id AND t.kind = 'miniatura' "
      "LEFT JOIN image_variants v ON v.package_id = i.package_id AND v.image_id = i.id AND v.kind = 'portada' "
      "WHERE p.package_id = ? AND p.publication = 'publicado' "
      '${q != null && q.isNotEmpty ? "AND (instr(${_searchExpression('p.name')}, ${_searchExpression('?')}) > 0 OR instr(${_searchExpression('p.slug')}, ${_searchExpression('?')}) > 0) " : ""}'
      '${categoryId != null ? "AND p.category_id = ? " : ""}'
      '${municipalityId != null ? "AND p.municipality_id = ? " : ""}'
      '${_boundsClause(bounds)}'
      'ORDER BY p.name COLLATE NOCASE, p.id',
      [
        if (q != null && q.isNotEmpty) ...[
          Variable<String>(q),
          Variable<String>(q),
        ],
        if (categoryId != null) Variable<String>(categoryId),
        if (municipalityId != null) Variable<String>(municipalityId),
        ..._boundsVariables(bounds),
      ],
      (r) {
        final thumbnail = r.readNullable<String>('thumbnail_sha');
        final cover = r.readNullable<String>('cover_sha');
        return _place(
          r,
          cover: thumbnail == null || cover == null
              ? null
              : (
                  thumbnailSha256: thumbnail,
                  coverSha256: cover,
                  thumbnailWidth: r.read<int>('thumbnail_width'),
                  coverWidth: r.read<int>('cover_width'),
                  attribution: r.read<String>('cover_attribution'),
                  license: r.read<String>('cover_license'),
                ),
        );
      },
      limit: limit,
      offset: offset,
      expectedPackageId: expectedPackageId,
      lookAhead: true,
    );
    return page == null
        ? null
        : ActivePlacesPage(
            packageId: page.packageId,
            version: page.version,
            places: page.items,
            hasNext: page.hasNext,
          );
  }

  Future<ActiveCatalogPage<ActiveMunicipality>?> municipalities(
    String scopeKey, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
  }) => _page<ActiveMunicipality>(
    scopeKey,
    'SELECT m.id, m.code, m.name, m.state_id, m.state_code, s.name AS state_name '
    'FROM municipalities m JOIN states s ON s.package_id = m.package_id AND s.id = m.state_id '
    'WHERE m.package_id = ? ORDER BY m.code, m.id',
    [],
    (r) => (
      id: r.read<String>('id'),
      code: r.read<String>('code'),
      name: r.read<String>('name'),
      stateId: r.read<String>('state_id'),
      stateCode: r.read<String>('state_code'),
      stateName: r.read<String>('state_name'),
    ),
    limit: limit,
    offset: offset,
    expectedPackageId: expectedPackageId,
  );

  Future<ActiveCatalogPage<ActiveCategory>?> categories(
    String scopeKey, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
  }) => _page<ActiveCategory>(
    scopeKey,
    'SELECT id, parent_id, slug, name FROM categories WHERE package_id = ? AND active = 1 '
    'ORDER BY sort_order, id',
    [],
    (r) => (
      id: r.read<String>('id'),
      parentId: r.readNullable<String>('parent_id'),
      slug: r.read<String>('slug'),
      name: r.read<String>('name'),
    ),
    limit: limit,
    offset: offset,
    expectedPackageId: expectedPackageId,
  );

  Future<ActiveCatalogPage<ActiveSection>?> sections(
    String scopeKey, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
  }) => _page<ActiveSection>(
    scopeKey,
    "SELECT id, code, name, operation FROM sections WHERE package_id = ? AND publication = 'publicado' "
    'ORDER BY code, id',
    [],
    (r) => (
      id: r.read<String>('id'),
      code: r.read<String>('code'),
      name: r.read<String>('name'),
      operation: r.read<String>('operation'),
    ),
    limit: limit,
    offset: offset,
    expectedPackageId: expectedPackageId,
  );

  /// Full published geometries, not clipped to the viewport.
  /// Null section selects all sections in this pinned scope, never another scope.
  Future<ActiveCatalogPage<ActiveSectionGeometry>?> sectionGeometry(
    String scopeKey,
    String? sectionId, {
    String? expectedPackageId,
  }) => _page<ActiveSectionGeometry>(
    scopeKey,
    'SELECT id, code, name, operation, geometry_json FROM sections '
    "WHERE package_id = ? AND publication = 'publicado' "
    '${sectionId == null ? '' : 'AND id = ? '}ORDER BY code, id',
    [if (sectionId != null) Variable<String>(sectionId)],
    (r) => (
      id: r.read<String>('id'),
      code: r.read<String>('code'),
      name: r.read<String>('name'),
      operation: r.read<String>('operation'),
      geometryJson: r.read<String>('geometry_json'),
    ),
    limit: sectionId == null ? 50 : 1,
    lookAhead: true,
    expectedPackageId: expectedPackageId,
  );

  /// Editorial sequence only. System scope deduplicates shared stations by ID,
  /// retaining the relation from the first section in stable UUID order.
  Future<ActiveCatalogPage<ActiveStation>?> stations(
    String scopeKey,
    String? sectionId, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
    GeoBounds? bounds,
  }) => _page<ActiveStation>(
    scopeKey,
    'SELECT id, name, municipality_id, longitude, latitude, point_role, '
    'editorial_order, relation FROM ('
    'SELECT s.id, s.name, s.municipality_id, s.longitude, s.latitude, s.point_role, '
    'r.editorial_order, r.relation, r.section_id, '
    'ROW_NUMBER() OVER (PARTITION BY s.id ORDER BY r.section_id, r.editorial_order) AS rank '
    'FROM section_stations r JOIN stations s '
    'ON s.package_id = r.package_id AND s.id = r.station_id '
    "WHERE r.package_id = ? AND s.publication = 'publicado' "
    '${sectionId == null ? '' : 'AND r.section_id = ? '}'
    '${_boundsClause(bounds)}'
    ') WHERE rank = 1 ORDER BY section_id, editorial_order, id',
    [
      if (sectionId != null) Variable<String>(sectionId),
      ..._boundsVariables(bounds),
    ],
    (r) => (
      id: r.read<String>('id'),
      name: r.read<String>('name'),
      municipalityId: r.read<String>('municipality_id'),
      longitude: r.read<double>('longitude'),
      latitude: r.read<double>('latitude'),
      pointRole: r.read<String>('point_role'),
      editorialOrder: r.read<int>('editorial_order'),
      relation: r.read<String>('relation'),
    ),
    limit: limit,
    offset: offset,
    lookAhead: true,
    expectedPackageId: expectedPackageId,
  );

  /// Empty items = place not present in the active snapshot; null = no head.
  Future<ActiveCatalogPage<ActivePlaceDetail>?> detail(
    String scopeKey,
    String poiId, {
    String? expectedPackageId,
    String language = 'es',
  }) async {
    if (language != 'es' && language != 'en') {
      throw ArgumentError('Idioma de catálogo no admitido.');
    }
    return _page<ActivePlaceDetail>(
      scopeKey,
      'WITH selected(package_id, poi_id, language) AS (VALUES (?, ?, ?)) '
      'SELECT p.*, m.name AS municipality_name, s.name AS state_name, c.name AS category_name, '
      't.language AS translation_language, t.name AS translation_name, '
      't.description AS translation_description, t.relevance AS translation_relevance, '
      't.recommendations AS translation_recommendations, t.visit_info AS translation_visit_info '
      'FROM selected x JOIN pois p ON p.package_id = x.package_id AND p.id = x.poi_id '
      'JOIN municipalities m ON m.package_id = p.package_id AND m.id = p.municipality_id '
      'JOIN states s ON s.package_id = m.package_id AND s.id = m.state_id '
      'LEFT JOIN categories c ON c.package_id = p.package_id AND c.id = p.category_id '
      'LEFT JOIN poi_translations t ON t.package_id = p.package_id AND t.poi_id = p.id AND t.language = x.language '
      "WHERE p.publication = 'publicado' ORDER BY p.id",
      [Variable<String>(poiId), Variable<String>(language)],
      (r) => (
        place: _place(r),
        municipalityName: r.read<String>('municipality_name'),
        stateName: r.read<String>('state_name'),
        categoryName: r.readNullable<String>('category_name'),
        locationType: r.read<String>('location_type'),
        accessType: r.read<String>('access_type'),
        verification: r.read<String>('verification'),
        priority: r.read<String>('priority'),
        translation: r.readNullable<String>('translation_language') == null
            ? null
            : (
                language: r.read<String>('translation_language'),
                name: r.read<String>('translation_name'),
                description: r.read<String>('translation_description'),
                relevance: r.readNullable<String>('translation_relevance'),
                recommendations: r.readNullable<String>(
                  'translation_recommendations',
                ),
                visitInfo: r.readNullable<String>('translation_visit_info'),
              ),
      ),
      limit: 1,
      expectedPackageId: expectedPackageId,
    );
  }

  Future<ActiveCatalogPage<ActiveSource>?> sources(
    String scopeKey,
    String poiId, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
  }) => _page<ActiveSource>(
    scopeKey,
    'SELECT source_id, title, organization, url, license, consulted_on, reference, scope '
    'FROM poi_sources WHERE package_id = ? AND poi_id = ? ORDER BY source_id',
    [Variable<String>(poiId)],
    (r) => (
      id: r.read<String>('source_id'),
      title: r.read<String>('title'),
      organization: r.readNullable<String>('organization'),
      url: r.readNullable<String>('url'),
      license: r.readNullable<String>('license'),
      consultedOn: r.readNullable<String>('consulted_on'),
      reference: r.readNullable<String>('reference'),
      scope: r.read<String>('scope'),
    ),
    limit: limit,
    offset: offset,
    expectedPackageId: expectedPackageId,
  );

  Future<ActiveCatalogPage<ActiveDistance>?> distances(
    String scopeKey,
    String poiId, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
  }) => _page<ActiveDistance>(
    scopeKey,
    'SELECT station_id, station_name, direct_meters, verification, meaning, recommended '
    'FROM poi_station_distances WHERE package_id = ? AND poi_id = ? ORDER BY direct_meters, station_id',
    [Variable<String>(poiId)],
    (r) => (
      stationId: r.read<String>('station_id'),
      stationName: r.read<String>('station_name'),
      directMeters: r.read<double>('direct_meters'),
      verification: r.read<String>('verification'),
      meaning: r.read<String>('meaning'),
      recommended: r.read<int>('recommended') == 1,
    ),
    limit: limit,
    offset: offset,
    expectedPackageId: expectedPackageId,
  );

  /// Metadata only; the media service must verify object availability before use.
  Future<ActiveCatalogPage<ActiveImageVariant>?> images(
    String scopeKey,
    String poiId, {
    int limit = 50,
    int offset = 0,
    String? expectedPackageId,
  }) => _page<ActiveImageVariant>(
    scopeKey,
    'SELECT i.id, i.attribution, i.author, i.license, i.license_url, i.cover, '
    'v.kind, v.sha256, v.bytes, v.width, v.height FROM poi_images i JOIN image_variants v '
    'ON v.package_id = i.package_id AND v.image_id = i.id '
    "WHERE i.package_id = ? AND i.poi_id = ? AND i.review = 'aprobado' "
    'ORDER BY i.cover DESC, i.sort_order, i.id, v.kind',
    [Variable<String>(poiId)],
    (r) => (
      imageId: r.read<String>('id'),
      kind: r.read<String>('kind'),
      sha256: r.read<String>('sha256'),
      bytes: r.read<int>('bytes'),
      width: r.read<int>('width'),
      height: r.read<int>('height'),
      attribution: r.read<String>('attribution'),
      author: r.read<String>('author'),
      license: r.read<String>('license'),
      licenseUrl: r.readNullable<String>('license_url'),
      cover: r.read<int>('cover') == 1,
    ),
    limit: limit,
    offset: offset,
    expectedPackageId: expectedPackageId,
  );
}
