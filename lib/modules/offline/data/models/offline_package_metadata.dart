/// Metadatos del contrato público OfflinePackage de Aura beh (esquemas 1 y 2).
/// Una instancia válida no implica que el ZIP esté instalado o verificado.
final class OfflinePackageMetadata implements OfflineScope {
  static const Set<int> supportedSchemaVersions = {1, 2};
  static const int maxZipBytes = 268435456;
  static final BigInt _maxVersion = BigInt.parse('9223372036854775807');
  static final _uuid = RegExp(
    r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}',
  );
  static final _slug = RegExp(r'[a-z0-9]+(?:-[a-z0-9]+)*');
  static final _decimal = RegExp(r'[1-9][0-9]{0,18}');
  static final _size = RegExp(r'[1-9][0-9]{0,8}');
  static final _hash = RegExp(r'[0-9a-f]{64}');
  static final _utc = RegExp(
    r'([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})(?:\.[0-9]{1,6})?Z',
  );
  static const _fields = <String>{
    'id',
    'systemId',
    'systemSlug',
    'sectionId',
    'version',
    'schemaVersion',
    'sha256',
    'bytes',
    'publishedAt',
  };

  final String id;
  @override
  final String systemId;
  @override
  final String systemSlug;
  @override
  final String? sectionId;
  final String version;
  final int schemaVersion;
  final String sha256;
  final int bytes;
  final DateTime publishedAt;

  const OfflinePackageMetadata._({
    required this.id,
    required this.systemId,
    required this.systemSlug,
    required this.sectionId,
    required this.version,
    required this.schemaVersion,
    required this.sha256,
    required this.bytes,
    required this.publishedAt,
  });

  /// El formato coincide con catalog_scopes.scope_key del esquema SQLite v1.
  @override
  String get scopeKey =>
      _scopeKey(systemId, sectionId);

  /// Compara versiones únicamente dentro de un mismo alcance.
  int compareVersionTo(OfflinePackageMetadata other) {
    if (scopeKey != other.scopeKey) {
      throw ArgumentError('No se comparan versiones de alcances diferentes.');
    }
    return BigInt.parse(version).compareTo(BigInt.parse(other.version));
  }

  static bool isValidSystemSlug(String value) =>
      value.length <= 128 && _matches(_slug, value);

  factory OfflinePackageMetadata.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value.length != _fields.length ||
        !_fields.every(value.containsKey)) {
      throw const FormatException('Contrato OfflinePackage incompatible.');
    }
    final id = _string(value, 'id', _uuid);
    final systemId = _string(value, 'systemId', _uuid);
    final systemSlug = _string(value, 'systemSlug', _slug);
    if (!isValidSystemSlug(systemSlug)) _invalid('systemSlug');
    final section = value['sectionId'];
    if (section != null && (section is! String || !_matches(_uuid, section))) {
      _invalid('sectionId');
    }
    final version = _string(value, 'version', _decimal);
    if (BigInt.parse(version) > _maxVersion) _invalid('version');
    final schemaVersion = value['schemaVersion'];
    if (schemaVersion is! int ||
        !supportedSchemaVersions.contains(schemaVersion)) {
      _invalid('schemaVersion');
    }
    final hash = _string(value, 'sha256', _hash);
    final bytes = int.parse(_string(value, 'bytes', _size));
    if (bytes > maxZipBytes) _invalid('bytes');
    final date = _string(value, 'publishedAt', _utc);
    return OfflinePackageMetadata._(
      id: id,
      systemId: systemId,
      systemSlug: systemSlug,
      sectionId: section as String?,
      version: version,
      schemaVersion: schemaVersion,
      sha256: hash,
      bytes: bytes,
      publishedAt: _parseUtc(date),
    );
  }

  static bool _matches(RegExp pattern, String value) =>
      pattern.matchAsPrefix(value)?.end == value.length;

  static String _string(Map<String, dynamic> json, String key, RegExp pattern) {
    final value = json[key];
    if (value is! String || !_matches(pattern, value)) _invalid(key);
    return value;
  }

  static DateTime _parseUtc(String value) {
    final match = _utc.matchAsPrefix(value)!;
    final parts = List.generate(6, (i) => int.parse(match.group(i + 1)!));
    final date = DateTime.tryParse(value);
    // DateTime.parse normaliza fechas fuera de rango; no aceptarlas.
    if (date == null ||
        !date.isUtc ||
        parts[0] == 0 ||
        date.year != parts[0] ||
        date.month != parts[1] ||
        date.day != parts[2] ||
        date.hour != parts[3] ||
        date.minute != parts[4] ||
        date.second != parts[5]) {
      _invalid('publishedAt');
    }
    return date;
  }

  static Never _invalid(String field) =>
      throw FormatException('OfflinePackage: campo inválido ($field).');
}

/// Identity of a scope is independent of an installed or published package.
abstract interface class OfflineScope {
  String get systemId;
  String get systemSlug;
  String? get sectionId;
  String get scopeKey;
}

final class OfflineCatalogScope implements OfflineScope {
  @override
  final String systemId;
  @override
  final String systemSlug;
  @override
  final String? sectionId;

  OfflineCatalogScope({
    required this.systemId,
    required this.systemSlug,
    required this.sectionId,
  }) {
    if (!OfflinePackageMetadata._matches(OfflinePackageMetadata._uuid, systemId) ||
        !OfflinePackageMetadata.isValidSystemSlug(systemSlug) ||
        (sectionId != null &&
            !OfflinePackageMetadata._matches(OfflinePackageMetadata._uuid, sectionId!))) {
      throw const FormatException('Alcance de catálogo inválido.');
    }
  }

  @override
  String get scopeKey => _scopeKey(systemId, sectionId);
}

String _scopeKey(String systemId, String? sectionId) => sectionId == null
    ? '$systemId/sistema'
    : '$systemId/tramo/$sectionId';
