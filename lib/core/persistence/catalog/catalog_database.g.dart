// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_database.dart';

// ignore_for_file: type=lint
class CatalogScopes extends Table with TableInfo<CatalogScopes, CatalogScope> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CatalogScopes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeKeyMeta = const VerificationMeta(
    'scopeKey',
  );
  late final GeneratedColumn<String> scopeKey = GeneratedColumn<String>(
    'scope_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  late final GeneratedColumn<String> systemId = GeneratedColumn<String>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(system_id) = 36 AND system_id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(section_id) = 36 AND section_id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  @override
  List<GeneratedColumn> get $columns => [scopeKey, systemId, sectionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_scopes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogScope> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope_key')) {
      context.handle(
        _scopeKeyMeta,
        scopeKey.isAcceptableOrUnknown(data['scope_key']!, _scopeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeKeyMeta);
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scopeKey};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {systemId, sectionId},
  ];
  @override
  CatalogScope map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogScope(
      scopeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_key'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
    );
  }

  @override
  CatalogScopes createAlias(String alias) {
    return CatalogScopes(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(scope_key = CASE WHEN section_id IS NULL THEN system_id || \'/sistema\' ELSE system_id || \'/tramo/\' || section_id END)',
    'UNIQUE(system_id, section_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CatalogScope extends DataClass implements Insertable<CatalogScope> {
  final String scopeKey;
  final String systemId;
  final String? sectionId;
  const CatalogScope({
    required this.scopeKey,
    required this.systemId,
    this.sectionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope_key'] = Variable<String>(scopeKey);
    map['system_id'] = Variable<String>(systemId);
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    return map;
  }

  CatalogScopesCompanion toCompanion(bool nullToAbsent) {
    return CatalogScopesCompanion(
      scopeKey: Value(scopeKey),
      systemId: Value(systemId),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
    );
  }

  factory CatalogScope.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogScope(
      scopeKey: serializer.fromJson<String>(json['scope_key']),
      systemId: serializer.fromJson<String>(json['system_id']),
      sectionId: serializer.fromJson<String?>(json['section_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scope_key': serializer.toJson<String>(scopeKey),
      'system_id': serializer.toJson<String>(systemId),
      'section_id': serializer.toJson<String?>(sectionId),
    };
  }

  CatalogScope copyWith({
    String? scopeKey,
    String? systemId,
    Value<String?> sectionId = const Value.absent(),
  }) => CatalogScope(
    scopeKey: scopeKey ?? this.scopeKey,
    systemId: systemId ?? this.systemId,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
  );
  CatalogScope copyWithCompanion(CatalogScopesCompanion data) {
    return CatalogScope(
      scopeKey: data.scopeKey.present ? data.scopeKey.value : this.scopeKey,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogScope(')
          ..write('scopeKey: $scopeKey, ')
          ..write('systemId: $systemId, ')
          ..write('sectionId: $sectionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scopeKey, systemId, sectionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogScope &&
          other.scopeKey == this.scopeKey &&
          other.systemId == this.systemId &&
          other.sectionId == this.sectionId);
}

class CatalogScopesCompanion extends UpdateCompanion<CatalogScope> {
  final Value<String> scopeKey;
  final Value<String> systemId;
  final Value<String?> sectionId;
  final Value<int> rowid;
  const CatalogScopesCompanion({
    this.scopeKey = const Value.absent(),
    this.systemId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogScopesCompanion.insert({
    required String scopeKey,
    required String systemId,
    this.sectionId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : scopeKey = Value(scopeKey),
       systemId = Value(systemId);
  static Insertable<CatalogScope> custom({
    Expression<String>? scopeKey,
    Expression<String>? systemId,
    Expression<String>? sectionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scopeKey != null) 'scope_key': scopeKey,
      if (systemId != null) 'system_id': systemId,
      if (sectionId != null) 'section_id': sectionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogScopesCompanion copyWith({
    Value<String>? scopeKey,
    Value<String>? systemId,
    Value<String?>? sectionId,
    Value<int>? rowid,
  }) {
    return CatalogScopesCompanion(
      scopeKey: scopeKey ?? this.scopeKey,
      systemId: systemId ?? this.systemId,
      sectionId: sectionId ?? this.sectionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scopeKey.present) {
      map['scope_key'] = Variable<String>(scopeKey.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<String>(systemId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogScopesCompanion(')
          ..write('scopeKey: $scopeKey, ')
          ..write('systemId: $systemId, ')
          ..write('sectionId: $sectionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CatalogPackages extends Table
    with TableInfo<CatalogPackages, CatalogPackage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CatalogPackages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(package_id) = 36 AND package_id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _scopeKeyMeta = const VerificationMeta(
    'scopeKey',
  );
  late final GeneratedColumn<String> scopeKey = GeneratedColumn<String>(
    'scope_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_scopes(scope_key)',
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(version) BETWEEN 1 AND 19 AND version NOT GLOB \'*[^0-9]*\' AND substr(version, 1, 1) BETWEEN \'1\' AND \'9\' AND(length(version) < 19 OR version <= \'9223372036854775807\'))',
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(schema_version) = \'integer\' AND schema_version IN (1, 2))',
  );
  static const VerificationMeta _zipSha256Meta = const VerificationMeta(
    'zipSha256',
  );
  late final GeneratedColumn<String> zipSha256 = GeneratedColumn<String>(
    'zip_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(zip_sha256) = 64 AND zip_sha256 NOT GLOB \'*[^0-9a-f]*\')',
  );
  static const VerificationMeta _zipBytesMeta = const VerificationMeta(
    'zipBytes',
  );
  late final GeneratedColumn<int> zipBytes = GeneratedColumn<int>(
    'zip_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(zip_bytes) = \'integer\' AND zip_bytes BETWEEN 1 AND 268435456)',
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  late final GeneratedColumn<String> publishedAt = GeneratedColumn<String>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(published_at) > 0)',
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  late final GeneratedColumn<String> installedAt = GeneratedColumn<String>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(installed_at) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    scopeKey,
    version,
    schemaVersion,
    zipSha256,
    zipBytes,
    publishedAt,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_packages';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogPackage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('scope_key')) {
      context.handle(
        _scopeKeyMeta,
        scopeKey.isAcceptableOrUnknown(data['scope_key']!, _scopeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeKeyMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('zip_sha256')) {
      context.handle(
        _zipSha256Meta,
        zipSha256.isAcceptableOrUnknown(data['zip_sha256']!, _zipSha256Meta),
      );
    } else if (isInserting) {
      context.missing(_zipSha256Meta);
    }
    if (data.containsKey('zip_bytes')) {
      context.handle(
        _zipBytesMeta,
        zipBytes.isAcceptableOrUnknown(data['zip_bytes']!, _zipBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_zipBytesMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {scopeKey, version},
    {scopeKey, packageId},
  ];
  @override
  CatalogPackage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogPackage(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      scopeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_key'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      zipSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zip_sha256'],
      )!,
      zipBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zip_bytes'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}published_at'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  CatalogPackages createAlias(String alias) {
    return CatalogPackages(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(scope_key, version)',
    'UNIQUE(scope_key, package_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CatalogPackage extends DataClass implements Insertable<CatalogPackage> {
  final String packageId;
  final String scopeKey;
  final String version;
  final int schemaVersion;
  final String zipSha256;
  final int zipBytes;
  final String publishedAt;
  final String installedAt;
  const CatalogPackage({
    required this.packageId,
    required this.scopeKey,
    required this.version,
    required this.schemaVersion,
    required this.zipSha256,
    required this.zipBytes,
    required this.publishedAt,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['scope_key'] = Variable<String>(scopeKey);
    map['version'] = Variable<String>(version);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['zip_sha256'] = Variable<String>(zipSha256);
    map['zip_bytes'] = Variable<int>(zipBytes);
    map['published_at'] = Variable<String>(publishedAt);
    map['installed_at'] = Variable<String>(installedAt);
    return map;
  }

  CatalogPackagesCompanion toCompanion(bool nullToAbsent) {
    return CatalogPackagesCompanion(
      packageId: Value(packageId),
      scopeKey: Value(scopeKey),
      version: Value(version),
      schemaVersion: Value(schemaVersion),
      zipSha256: Value(zipSha256),
      zipBytes: Value(zipBytes),
      publishedAt: Value(publishedAt),
      installedAt: Value(installedAt),
    );
  }

  factory CatalogPackage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogPackage(
      packageId: serializer.fromJson<String>(json['package_id']),
      scopeKey: serializer.fromJson<String>(json['scope_key']),
      version: serializer.fromJson<String>(json['version']),
      schemaVersion: serializer.fromJson<int>(json['schema_version']),
      zipSha256: serializer.fromJson<String>(json['zip_sha256']),
      zipBytes: serializer.fromJson<int>(json['zip_bytes']),
      publishedAt: serializer.fromJson<String>(json['published_at']),
      installedAt: serializer.fromJson<String>(json['installed_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'scope_key': serializer.toJson<String>(scopeKey),
      'version': serializer.toJson<String>(version),
      'schema_version': serializer.toJson<int>(schemaVersion),
      'zip_sha256': serializer.toJson<String>(zipSha256),
      'zip_bytes': serializer.toJson<int>(zipBytes),
      'published_at': serializer.toJson<String>(publishedAt),
      'installed_at': serializer.toJson<String>(installedAt),
    };
  }

  CatalogPackage copyWith({
    String? packageId,
    String? scopeKey,
    String? version,
    int? schemaVersion,
    String? zipSha256,
    int? zipBytes,
    String? publishedAt,
    String? installedAt,
  }) => CatalogPackage(
    packageId: packageId ?? this.packageId,
    scopeKey: scopeKey ?? this.scopeKey,
    version: version ?? this.version,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    zipSha256: zipSha256 ?? this.zipSha256,
    zipBytes: zipBytes ?? this.zipBytes,
    publishedAt: publishedAt ?? this.publishedAt,
    installedAt: installedAt ?? this.installedAt,
  );
  CatalogPackage copyWithCompanion(CatalogPackagesCompanion data) {
    return CatalogPackage(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      scopeKey: data.scopeKey.present ? data.scopeKey.value : this.scopeKey,
      version: data.version.present ? data.version.value : this.version,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      zipSha256: data.zipSha256.present ? data.zipSha256.value : this.zipSha256,
      zipBytes: data.zipBytes.present ? data.zipBytes.value : this.zipBytes,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogPackage(')
          ..write('packageId: $packageId, ')
          ..write('scopeKey: $scopeKey, ')
          ..write('version: $version, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('zipSha256: $zipSha256, ')
          ..write('zipBytes: $zipBytes, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    scopeKey,
    version,
    schemaVersion,
    zipSha256,
    zipBytes,
    publishedAt,
    installedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogPackage &&
          other.packageId == this.packageId &&
          other.scopeKey == this.scopeKey &&
          other.version == this.version &&
          other.schemaVersion == this.schemaVersion &&
          other.zipSha256 == this.zipSha256 &&
          other.zipBytes == this.zipBytes &&
          other.publishedAt == this.publishedAt &&
          other.installedAt == this.installedAt);
}

class CatalogPackagesCompanion extends UpdateCompanion<CatalogPackage> {
  final Value<String> packageId;
  final Value<String> scopeKey;
  final Value<String> version;
  final Value<int> schemaVersion;
  final Value<String> zipSha256;
  final Value<int> zipBytes;
  final Value<String> publishedAt;
  final Value<String> installedAt;
  final Value<int> rowid;
  const CatalogPackagesCompanion({
    this.packageId = const Value.absent(),
    this.scopeKey = const Value.absent(),
    this.version = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.zipSha256 = const Value.absent(),
    this.zipBytes = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogPackagesCompanion.insert({
    required String packageId,
    required String scopeKey,
    required String version,
    required int schemaVersion,
    required String zipSha256,
    required int zipBytes,
    required String publishedAt,
    required String installedAt,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       scopeKey = Value(scopeKey),
       version = Value(version),
       schemaVersion = Value(schemaVersion),
       zipSha256 = Value(zipSha256),
       zipBytes = Value(zipBytes),
       publishedAt = Value(publishedAt),
       installedAt = Value(installedAt);
  static Insertable<CatalogPackage> custom({
    Expression<String>? packageId,
    Expression<String>? scopeKey,
    Expression<String>? version,
    Expression<int>? schemaVersion,
    Expression<String>? zipSha256,
    Expression<int>? zipBytes,
    Expression<String>? publishedAt,
    Expression<String>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (scopeKey != null) 'scope_key': scopeKey,
      if (version != null) 'version': version,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (zipSha256 != null) 'zip_sha256': zipSha256,
      if (zipBytes != null) 'zip_bytes': zipBytes,
      if (publishedAt != null) 'published_at': publishedAt,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogPackagesCompanion copyWith({
    Value<String>? packageId,
    Value<String>? scopeKey,
    Value<String>? version,
    Value<int>? schemaVersion,
    Value<String>? zipSha256,
    Value<int>? zipBytes,
    Value<String>? publishedAt,
    Value<String>? installedAt,
    Value<int>? rowid,
  }) {
    return CatalogPackagesCompanion(
      packageId: packageId ?? this.packageId,
      scopeKey: scopeKey ?? this.scopeKey,
      version: version ?? this.version,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      zipSha256: zipSha256 ?? this.zipSha256,
      zipBytes: zipBytes ?? this.zipBytes,
      publishedAt: publishedAt ?? this.publishedAt,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (scopeKey.present) {
      map['scope_key'] = Variable<String>(scopeKey.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (zipSha256.present) {
      map['zip_sha256'] = Variable<String>(zipSha256.value);
    }
    if (zipBytes.present) {
      map['zip_bytes'] = Variable<int>(zipBytes.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<String>(publishedAt.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<String>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogPackagesCompanion(')
          ..write('packageId: $packageId, ')
          ..write('scopeKey: $scopeKey, ')
          ..write('version: $version, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('zipSha256: $zipSha256, ')
          ..write('zipBytes: $zipBytes, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Categories extends Table with TableInfo<Categories, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Categories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(slug) > 0 AND slug NOT GLOB \'*[^a-z0-9-]*\' AND slug NOT GLOB \'-*\' AND slug NOT GLOB \'*-\' AND slug NOT GLOB \'*--*\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(sort_order) = \'integer\' AND sort_order BETWEEN 0 AND 2147483647)',
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  late final GeneratedColumn<int> active = GeneratedColumn<int>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(active) = \'integer\' AND active IN (0, 1))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    id,
    parentId,
    slug,
    name,
    sortOrder,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    } else if (isInserting) {
      context.missing(_activeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, slug},
  ];
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  Categories createAlias(String alias) {
    return Categories(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'UNIQUE(package_id, slug)',
    'FOREIGN KEY(package_id, parent_id)REFERENCES categories(package_id, id)',
    'CHECK(parent_id IS NULL OR parent_id <> id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Category extends DataClass implements Insertable<Category> {
  final String packageId;
  final String id;
  final String? parentId;
  final String slug;
  final String name;
  final int sortOrder;
  final int active;
  const Category({
    required this.packageId,
    required this.id,
    this.parentId,
    required this.slug,
    required this.name,
    required this.sortOrder,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['active'] = Variable<int>(active);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      packageId: Value(packageId),
      id: Value(id),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      slug: Value(slug),
      name: Value(name),
      sortOrder: Value(sortOrder),
      active: Value(active),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      parentId: serializer.fromJson<String?>(json['parent_id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      active: serializer.fromJson<int>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'parent_id': serializer.toJson<String?>(parentId),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'sort_order': serializer.toJson<int>(sortOrder),
      'active': serializer.toJson<int>(active),
    };
  }

  Category copyWith({
    String? packageId,
    String? id,
    Value<String?> parentId = const Value.absent(),
    String? slug,
    String? name,
    int? sortOrder,
    int? active,
  }) => Category(
    packageId: packageId ?? this.packageId,
    id: id ?? this.id,
    parentId: parentId.present ? parentId.value : this.parentId,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    active: active ?? this.active,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(packageId, id, parentId, slug, name, sortOrder, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.parentId == this.parentId &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.active == this.active);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String?> parentId;
  final Value<String> slug;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> active;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String packageId,
    required String id,
    this.parentId = const Value.absent(),
    required String slug,
    required String name,
    required int sortOrder,
    required int active,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       slug = Value(slug),
       name = Value(name),
       sortOrder = Value(sortOrder),
       active = Value(active);
  static Insertable<Category> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? parentId,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String?>? parentId,
    Value<String>? slug,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? active,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (active.present) {
      map['active'] = Variable<int>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class States extends Table with TableInfo<States, State> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  States(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(code) = 2 AND code GLOB \'[0-9][0-9]\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [packageId, id, code, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'states';
  @override
  VerificationContext validateIntegrity(
    Insertable<State> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, code},
    {packageId, id, code},
  ];
  @override
  State map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return State(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  States createAlias(String alias) {
    return States(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'UNIQUE(package_id, code)',
    'UNIQUE(package_id, id, code)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class State extends DataClass implements Insertable<State> {
  final String packageId;
  final String id;
  final String code;
  final String name;
  const State({
    required this.packageId,
    required this.id,
    required this.code,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    return map;
  }

  StatesCompanion toCompanion(bool nullToAbsent) {
    return StatesCompanion(
      packageId: Value(packageId),
      id: Value(id),
      code: Value(code),
      name: Value(name),
    );
  }

  factory State.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return State(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
    };
  }

  State copyWith({String? packageId, String? id, String? code, String? name}) =>
      State(
        packageId: packageId ?? this.packageId,
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
      );
  State copyWithCompanion(StatesCompanion data) {
    return State(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('State(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(packageId, id, code, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is State &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name);
}

class StatesCompanion extends UpdateCompanion<State> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<int> rowid;
  const StatesCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StatesCompanion.insert({
    required String packageId,
    required String id,
    required String code,
    required String name,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       code = Value(code),
       name = Value(name);
  static Insertable<State> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StatesCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return StatesCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatesCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Municipalities extends Table
    with TableInfo<Municipalities, Municipality> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Municipalities(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _stateIdMeta = const VerificationMeta(
    'stateId',
  );
  late final GeneratedColumn<String> stateId = GeneratedColumn<String>(
    'state_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(code) = 5 AND code GLOB \'[0-9][0-9][0-9][0-9][0-9]\')',
  );
  static const VerificationMeta _stateCodeMeta = const VerificationMeta(
    'stateCode',
  );
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
    'state_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(state_code) = 2 AND state_code GLOB \'[0-9][0-9]\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    id,
    stateId,
    code,
    stateCode,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'municipalities';
  @override
  VerificationContext validateIntegrity(
    Insertable<Municipality> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('state_id')) {
      context.handle(
        _stateIdMeta,
        stateId.isAcceptableOrUnknown(data['state_id']!, _stateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stateIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('state_code')) {
      context.handle(
        _stateCodeMeta,
        stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_stateCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, code},
  ];
  @override
  Municipality map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Municipality(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      stateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      stateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  Municipalities createAlias(String alias) {
    return Municipalities(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'UNIQUE(package_id, code)',
    'FOREIGN KEY(package_id, state_id, state_code)REFERENCES states(package_id, id, code)',
    'CHECK(substr(code, 1, 2) = state_code)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Municipality extends DataClass implements Insertable<Municipality> {
  final String packageId;
  final String id;
  final String stateId;
  final String code;
  final String stateCode;
  final String name;
  const Municipality({
    required this.packageId,
    required this.id,
    required this.stateId,
    required this.code,
    required this.stateCode,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    map['state_id'] = Variable<String>(stateId);
    map['code'] = Variable<String>(code);
    map['state_code'] = Variable<String>(stateCode);
    map['name'] = Variable<String>(name);
    return map;
  }

  MunicipalitiesCompanion toCompanion(bool nullToAbsent) {
    return MunicipalitiesCompanion(
      packageId: Value(packageId),
      id: Value(id),
      stateId: Value(stateId),
      code: Value(code),
      stateCode: Value(stateCode),
      name: Value(name),
    );
  }

  factory Municipality.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Municipality(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      stateId: serializer.fromJson<String>(json['state_id']),
      code: serializer.fromJson<String>(json['code']),
      stateCode: serializer.fromJson<String>(json['state_code']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'state_id': serializer.toJson<String>(stateId),
      'code': serializer.toJson<String>(code),
      'state_code': serializer.toJson<String>(stateCode),
      'name': serializer.toJson<String>(name),
    };
  }

  Municipality copyWith({
    String? packageId,
    String? id,
    String? stateId,
    String? code,
    String? stateCode,
    String? name,
  }) => Municipality(
    packageId: packageId ?? this.packageId,
    id: id ?? this.id,
    stateId: stateId ?? this.stateId,
    code: code ?? this.code,
    stateCode: stateCode ?? this.stateCode,
    name: name ?? this.name,
  );
  Municipality copyWithCompanion(MunicipalitiesCompanion data) {
    return Municipality(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      stateId: data.stateId.present ? data.stateId.value : this.stateId,
      code: data.code.present ? data.code.value : this.code,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Municipality(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('stateId: $stateId, ')
          ..write('code: $code, ')
          ..write('stateCode: $stateCode, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(packageId, id, stateId, code, stateCode, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Municipality &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.stateId == this.stateId &&
          other.code == this.code &&
          other.stateCode == this.stateCode &&
          other.name == this.name);
}

class MunicipalitiesCompanion extends UpdateCompanion<Municipality> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String> stateId;
  final Value<String> code;
  final Value<String> stateCode;
  final Value<String> name;
  final Value<int> rowid;
  const MunicipalitiesCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.stateId = const Value.absent(),
    this.code = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MunicipalitiesCompanion.insert({
    required String packageId,
    required String id,
    required String stateId,
    required String code,
    required String stateCode,
    required String name,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       stateId = Value(stateId),
       code = Value(code),
       stateCode = Value(stateCode),
       name = Value(name);
  static Insertable<Municipality> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? stateId,
    Expression<String>? code,
    Expression<String>? stateCode,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (stateId != null) 'state_id': stateId,
      if (code != null) 'code': code,
      if (stateCode != null) 'state_code': stateCode,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MunicipalitiesCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String>? stateId,
    Value<String>? code,
    Value<String>? stateCode,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return MunicipalitiesCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      stateId: stateId ?? this.stateId,
      code: code ?? this.code,
      stateCode: stateCode ?? this.stateCode,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (stateId.present) {
      map['state_id'] = Variable<String>(stateId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MunicipalitiesCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('stateId: $stateId, ')
          ..write('code: $code, ')
          ..write('stateCode: $stateCode, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Pois extends Table with TableInfo<Pois, Poi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Pois(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _municipalityIdMeta = const VerificationMeta(
    'municipalityId',
  );
  late final GeneratedColumn<String> municipalityId = GeneratedColumn<String>(
    'municipality_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(slug) > 0 AND slug NOT GLOB \'*[^a-z0-9-]*\' AND slug NOT GLOB \'-*\' AND slug NOT GLOB \'*-\' AND slug NOT GLOB \'*--*\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _locationTypeMeta = const VerificationMeta(
    'locationType',
  );
  late final GeneratedColumn<String> locationType = GeneratedColumn<String>(
    'location_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(location_type)) > 0)',
  );
  static const VerificationMeta _accessTypeMeta = const VerificationMeta(
    'accessType',
  );
  late final GeneratedColumn<String> accessType = GeneratedColumn<String>(
    'access_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(access_type)) > 0)',
  );
  static const VerificationMeta _accessStatusMeta = const VerificationMeta(
    'accessStatus',
  );
  late final GeneratedColumn<String> accessStatus = GeneratedColumn<String>(
    'access_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(access_status)) > 0)',
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta(
    'verification',
  );
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(verification)) > 0)',
  );
  static const VerificationMeta _publicationMeta = const VerificationMeta(
    'publication',
  );
  late final GeneratedColumn<String> publication = GeneratedColumn<String>(
    'publication',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (publication = \'publicado\')',
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(priority)) > 0)',
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(longitude) IN (\'integer\', \'real\') AND longitude BETWEEN -180 AND 180)',
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(latitude) IN (\'integer\', \'real\') AND latitude BETWEEN -90 AND 90)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    id,
    municipalityId,
    slug,
    name,
    categoryId,
    locationType,
    accessType,
    accessStatus,
    verification,
    publication,
    priority,
    longitude,
    latitude,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pois';
  @override
  VerificationContext validateIntegrity(
    Insertable<Poi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('municipality_id')) {
      context.handle(
        _municipalityIdMeta,
        municipalityId.isAcceptableOrUnknown(
          data['municipality_id']!,
          _municipalityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_municipalityIdMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('location_type')) {
      context.handle(
        _locationTypeMeta,
        locationType.isAcceptableOrUnknown(
          data['location_type']!,
          _locationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_locationTypeMeta);
    }
    if (data.containsKey('access_type')) {
      context.handle(
        _accessTypeMeta,
        accessType.isAcceptableOrUnknown(data['access_type']!, _accessTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_accessTypeMeta);
    }
    if (data.containsKey('access_status')) {
      context.handle(
        _accessStatusMeta,
        accessStatus.isAcceptableOrUnknown(
          data['access_status']!,
          _accessStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accessStatusMeta);
    }
    if (data.containsKey('verification')) {
      context.handle(
        _verificationMeta,
        verification.isAcceptableOrUnknown(
          data['verification']!,
          _verificationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationMeta);
    }
    if (data.containsKey('publication')) {
      context.handle(
        _publicationMeta,
        publication.isAcceptableOrUnknown(
          data['publication']!,
          _publicationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicationMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, slug},
  ];
  @override
  Poi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Poi(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      municipalityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}municipality_id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      locationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_type'],
      )!,
      accessType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_type'],
      )!,
      accessStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_status'],
      )!,
      verification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification'],
      )!,
      publication: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publication'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
    );
  }

  @override
  Pois createAlias(String alias) {
    return Pois(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'UNIQUE(package_id, slug)',
    'FOREIGN KEY(package_id, municipality_id)REFERENCES municipalities(package_id, id)',
    'FOREIGN KEY(package_id, category_id)REFERENCES categories(package_id, id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Poi extends DataClass implements Insertable<Poi> {
  final String packageId;
  final String id;
  final String municipalityId;
  final String slug;
  final String name;
  final String? categoryId;
  final String locationType;
  final String accessType;
  final String accessStatus;
  final String verification;
  final String publication;
  final String priority;
  final double longitude;
  final double latitude;
  const Poi({
    required this.packageId,
    required this.id,
    required this.municipalityId,
    required this.slug,
    required this.name,
    this.categoryId,
    required this.locationType,
    required this.accessType,
    required this.accessStatus,
    required this.verification,
    required this.publication,
    required this.priority,
    required this.longitude,
    required this.latitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    map['municipality_id'] = Variable<String>(municipalityId);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['location_type'] = Variable<String>(locationType);
    map['access_type'] = Variable<String>(accessType);
    map['access_status'] = Variable<String>(accessStatus);
    map['verification'] = Variable<String>(verification);
    map['publication'] = Variable<String>(publication);
    map['priority'] = Variable<String>(priority);
    map['longitude'] = Variable<double>(longitude);
    map['latitude'] = Variable<double>(latitude);
    return map;
  }

  PoisCompanion toCompanion(bool nullToAbsent) {
    return PoisCompanion(
      packageId: Value(packageId),
      id: Value(id),
      municipalityId: Value(municipalityId),
      slug: Value(slug),
      name: Value(name),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      locationType: Value(locationType),
      accessType: Value(accessType),
      accessStatus: Value(accessStatus),
      verification: Value(verification),
      publication: Value(publication),
      priority: Value(priority),
      longitude: Value(longitude),
      latitude: Value(latitude),
    );
  }

  factory Poi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Poi(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      municipalityId: serializer.fromJson<String>(json['municipality_id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String?>(json['category_id']),
      locationType: serializer.fromJson<String>(json['location_type']),
      accessType: serializer.fromJson<String>(json['access_type']),
      accessStatus: serializer.fromJson<String>(json['access_status']),
      verification: serializer.fromJson<String>(json['verification']),
      publication: serializer.fromJson<String>(json['publication']),
      priority: serializer.fromJson<String>(json['priority']),
      longitude: serializer.fromJson<double>(json['longitude']),
      latitude: serializer.fromJson<double>(json['latitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'municipality_id': serializer.toJson<String>(municipalityId),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'category_id': serializer.toJson<String?>(categoryId),
      'location_type': serializer.toJson<String>(locationType),
      'access_type': serializer.toJson<String>(accessType),
      'access_status': serializer.toJson<String>(accessStatus),
      'verification': serializer.toJson<String>(verification),
      'publication': serializer.toJson<String>(publication),
      'priority': serializer.toJson<String>(priority),
      'longitude': serializer.toJson<double>(longitude),
      'latitude': serializer.toJson<double>(latitude),
    };
  }

  Poi copyWith({
    String? packageId,
    String? id,
    String? municipalityId,
    String? slug,
    String? name,
    Value<String?> categoryId = const Value.absent(),
    String? locationType,
    String? accessType,
    String? accessStatus,
    String? verification,
    String? publication,
    String? priority,
    double? longitude,
    double? latitude,
  }) => Poi(
    packageId: packageId ?? this.packageId,
    id: id ?? this.id,
    municipalityId: municipalityId ?? this.municipalityId,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    locationType: locationType ?? this.locationType,
    accessType: accessType ?? this.accessType,
    accessStatus: accessStatus ?? this.accessStatus,
    verification: verification ?? this.verification,
    publication: publication ?? this.publication,
    priority: priority ?? this.priority,
    longitude: longitude ?? this.longitude,
    latitude: latitude ?? this.latitude,
  );
  Poi copyWithCompanion(PoisCompanion data) {
    return Poi(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      municipalityId: data.municipalityId.present
          ? data.municipalityId.value
          : this.municipalityId,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      locationType: data.locationType.present
          ? data.locationType.value
          : this.locationType,
      accessType: data.accessType.present
          ? data.accessType.value
          : this.accessType,
      accessStatus: data.accessStatus.present
          ? data.accessStatus.value
          : this.accessStatus,
      verification: data.verification.present
          ? data.verification.value
          : this.verification,
      publication: data.publication.present
          ? data.publication.value
          : this.publication,
      priority: data.priority.present ? data.priority.value : this.priority,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Poi(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('municipalityId: $municipalityId, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('locationType: $locationType, ')
          ..write('accessType: $accessType, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('verification: $verification, ')
          ..write('publication: $publication, ')
          ..write('priority: $priority, ')
          ..write('longitude: $longitude, ')
          ..write('latitude: $latitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    id,
    municipalityId,
    slug,
    name,
    categoryId,
    locationType,
    accessType,
    accessStatus,
    verification,
    publication,
    priority,
    longitude,
    latitude,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Poi &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.municipalityId == this.municipalityId &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.locationType == this.locationType &&
          other.accessType == this.accessType &&
          other.accessStatus == this.accessStatus &&
          other.verification == this.verification &&
          other.publication == this.publication &&
          other.priority == this.priority &&
          other.longitude == this.longitude &&
          other.latitude == this.latitude);
}

class PoisCompanion extends UpdateCompanion<Poi> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String> municipalityId;
  final Value<String> slug;
  final Value<String> name;
  final Value<String?> categoryId;
  final Value<String> locationType;
  final Value<String> accessType;
  final Value<String> accessStatus;
  final Value<String> verification;
  final Value<String> publication;
  final Value<String> priority;
  final Value<double> longitude;
  final Value<double> latitude;
  final Value<int> rowid;
  const PoisCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.municipalityId = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.locationType = const Value.absent(),
    this.accessType = const Value.absent(),
    this.accessStatus = const Value.absent(),
    this.verification = const Value.absent(),
    this.publication = const Value.absent(),
    this.priority = const Value.absent(),
    this.longitude = const Value.absent(),
    this.latitude = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoisCompanion.insert({
    required String packageId,
    required String id,
    required String municipalityId,
    required String slug,
    required String name,
    this.categoryId = const Value.absent(),
    required String locationType,
    required String accessType,
    required String accessStatus,
    required String verification,
    required String publication,
    required String priority,
    required double longitude,
    required double latitude,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       municipalityId = Value(municipalityId),
       slug = Value(slug),
       name = Value(name),
       locationType = Value(locationType),
       accessType = Value(accessType),
       accessStatus = Value(accessStatus),
       verification = Value(verification),
       publication = Value(publication),
       priority = Value(priority),
       longitude = Value(longitude),
       latitude = Value(latitude);
  static Insertable<Poi> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? municipalityId,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? locationType,
    Expression<String>? accessType,
    Expression<String>? accessStatus,
    Expression<String>? verification,
    Expression<String>? publication,
    Expression<String>? priority,
    Expression<double>? longitude,
    Expression<double>? latitude,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (municipalityId != null) 'municipality_id': municipalityId,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (locationType != null) 'location_type': locationType,
      if (accessType != null) 'access_type': accessType,
      if (accessStatus != null) 'access_status': accessStatus,
      if (verification != null) 'verification': verification,
      if (publication != null) 'publication': publication,
      if (priority != null) 'priority': priority,
      if (longitude != null) 'longitude': longitude,
      if (latitude != null) 'latitude': latitude,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoisCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String>? municipalityId,
    Value<String>? slug,
    Value<String>? name,
    Value<String?>? categoryId,
    Value<String>? locationType,
    Value<String>? accessType,
    Value<String>? accessStatus,
    Value<String>? verification,
    Value<String>? publication,
    Value<String>? priority,
    Value<double>? longitude,
    Value<double>? latitude,
    Value<int>? rowid,
  }) {
    return PoisCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      municipalityId: municipalityId ?? this.municipalityId,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      locationType: locationType ?? this.locationType,
      accessType: accessType ?? this.accessType,
      accessStatus: accessStatus ?? this.accessStatus,
      verification: verification ?? this.verification,
      publication: publication ?? this.publication,
      priority: priority ?? this.priority,
      longitude: longitude ?? this.longitude,
      latitude: latitude ?? this.latitude,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (municipalityId.present) {
      map['municipality_id'] = Variable<String>(municipalityId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (locationType.present) {
      map['location_type'] = Variable<String>(locationType.value);
    }
    if (accessType.present) {
      map['access_type'] = Variable<String>(accessType.value);
    }
    if (accessStatus.present) {
      map['access_status'] = Variable<String>(accessStatus.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (publication.present) {
      map['publication'] = Variable<String>(publication.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoisCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('municipalityId: $municipalityId, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('locationType: $locationType, ')
          ..write('accessType: $accessType, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('verification: $verification, ')
          ..write('publication: $publication, ')
          ..write('priority: $priority, ')
          ..write('longitude: $longitude, ')
          ..write('latitude: $latitude, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Stations extends Table with TableInfo<Stations, Station> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Stations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _municipalityIdMeta = const VerificationMeta(
    'municipalityId',
  );
  late final GeneratedColumn<String> municipalityId = GeneratedColumn<String>(
    'municipality_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(slug) > 0 AND slug NOT GLOB \'*[^a-z0-9-]*\' AND slug NOT GLOB \'-*\' AND slug NOT GLOB \'*-\' AND slug NOT GLOB \'*--*\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _referenceTypeMeta = const VerificationMeta(
    'referenceType',
  );
  late final GeneratedColumn<String> referenceType = GeneratedColumn<String>(
    'reference_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(reference_type)) > 0)',
  );
  static const VerificationMeta _operatingTypeMeta = const VerificationMeta(
    'operatingType',
  );
  late final GeneratedColumn<String> operatingType = GeneratedColumn<String>(
    'operating_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(operating_type)) > 0)',
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta(
    'verification',
  );
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (verification = \'verificado\')',
  );
  static const VerificationMeta _publicationMeta = const VerificationMeta(
    'publication',
  );
  late final GeneratedColumn<String> publication = GeneratedColumn<String>(
    'publication',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (publication = \'publicado\')',
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(longitude) IN (\'integer\', \'real\') AND longitude BETWEEN -180 AND 180)',
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(latitude) IN (\'integer\', \'real\') AND latitude BETWEEN -90 AND 90)',
  );
  static const VerificationMeta _pointRoleMeta = const VerificationMeta(
    'pointRole',
  );
  late final GeneratedColumn<String> pointRole = GeneratedColumn<String>(
    'point_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (point_role = \'referencia_cartografica_no_acceso\')',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    id,
    municipalityId,
    slug,
    name,
    referenceType,
    operatingType,
    verification,
    publication,
    longitude,
    latitude,
    pointRole,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Station> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('municipality_id')) {
      context.handle(
        _municipalityIdMeta,
        municipalityId.isAcceptableOrUnknown(
          data['municipality_id']!,
          _municipalityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_municipalityIdMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('reference_type')) {
      context.handle(
        _referenceTypeMeta,
        referenceType.isAcceptableOrUnknown(
          data['reference_type']!,
          _referenceTypeMeta,
        ),
      );
    }
    if (data.containsKey('operating_type')) {
      context.handle(
        _operatingTypeMeta,
        operatingType.isAcceptableOrUnknown(
          data['operating_type']!,
          _operatingTypeMeta,
        ),
      );
    }
    if (data.containsKey('verification')) {
      context.handle(
        _verificationMeta,
        verification.isAcceptableOrUnknown(
          data['verification']!,
          _verificationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationMeta);
    }
    if (data.containsKey('publication')) {
      context.handle(
        _publicationMeta,
        publication.isAcceptableOrUnknown(
          data['publication']!,
          _publicationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicationMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('point_role')) {
      context.handle(
        _pointRoleMeta,
        pointRole.isAcceptableOrUnknown(data['point_role']!, _pointRoleMeta),
      );
    } else if (isInserting) {
      context.missing(_pointRoleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, slug},
  ];
  @override
  Station map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Station(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      municipalityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}municipality_id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      referenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_type'],
      ),
      operatingType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operating_type'],
      ),
      verification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification'],
      )!,
      publication: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publication'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      pointRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}point_role'],
      )!,
    );
  }

  @override
  Stations createAlias(String alias) {
    return Stations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'UNIQUE(package_id, slug)',
    'FOREIGN KEY(package_id, municipality_id)REFERENCES municipalities(package_id, id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Station extends DataClass implements Insertable<Station> {
  final String packageId;
  final String id;
  final String municipalityId;
  final String slug;
  final String name;
  final String? referenceType;
  final String? operatingType;
  final String verification;
  final String publication;
  final double longitude;
  final double latitude;
  final String pointRole;
  const Station({
    required this.packageId,
    required this.id,
    required this.municipalityId,
    required this.slug,
    required this.name,
    this.referenceType,
    this.operatingType,
    required this.verification,
    required this.publication,
    required this.longitude,
    required this.latitude,
    required this.pointRole,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    map['municipality_id'] = Variable<String>(municipalityId);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || referenceType != null) {
      map['reference_type'] = Variable<String>(referenceType);
    }
    if (!nullToAbsent || operatingType != null) {
      map['operating_type'] = Variable<String>(operatingType);
    }
    map['verification'] = Variable<String>(verification);
    map['publication'] = Variable<String>(publication);
    map['longitude'] = Variable<double>(longitude);
    map['latitude'] = Variable<double>(latitude);
    map['point_role'] = Variable<String>(pointRole);
    return map;
  }

  StationsCompanion toCompanion(bool nullToAbsent) {
    return StationsCompanion(
      packageId: Value(packageId),
      id: Value(id),
      municipalityId: Value(municipalityId),
      slug: Value(slug),
      name: Value(name),
      referenceType: referenceType == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceType),
      operatingType: operatingType == null && nullToAbsent
          ? const Value.absent()
          : Value(operatingType),
      verification: Value(verification),
      publication: Value(publication),
      longitude: Value(longitude),
      latitude: Value(latitude),
      pointRole: Value(pointRole),
    );
  }

  factory Station.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Station(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      municipalityId: serializer.fromJson<String>(json['municipality_id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      referenceType: serializer.fromJson<String?>(json['reference_type']),
      operatingType: serializer.fromJson<String?>(json['operating_type']),
      verification: serializer.fromJson<String>(json['verification']),
      publication: serializer.fromJson<String>(json['publication']),
      longitude: serializer.fromJson<double>(json['longitude']),
      latitude: serializer.fromJson<double>(json['latitude']),
      pointRole: serializer.fromJson<String>(json['point_role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'municipality_id': serializer.toJson<String>(municipalityId),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'reference_type': serializer.toJson<String?>(referenceType),
      'operating_type': serializer.toJson<String?>(operatingType),
      'verification': serializer.toJson<String>(verification),
      'publication': serializer.toJson<String>(publication),
      'longitude': serializer.toJson<double>(longitude),
      'latitude': serializer.toJson<double>(latitude),
      'point_role': serializer.toJson<String>(pointRole),
    };
  }

  Station copyWith({
    String? packageId,
    String? id,
    String? municipalityId,
    String? slug,
    String? name,
    Value<String?> referenceType = const Value.absent(),
    Value<String?> operatingType = const Value.absent(),
    String? verification,
    String? publication,
    double? longitude,
    double? latitude,
    String? pointRole,
  }) => Station(
    packageId: packageId ?? this.packageId,
    id: id ?? this.id,
    municipalityId: municipalityId ?? this.municipalityId,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    referenceType: referenceType.present
        ? referenceType.value
        : this.referenceType,
    operatingType: operatingType.present
        ? operatingType.value
        : this.operatingType,
    verification: verification ?? this.verification,
    publication: publication ?? this.publication,
    longitude: longitude ?? this.longitude,
    latitude: latitude ?? this.latitude,
    pointRole: pointRole ?? this.pointRole,
  );
  Station copyWithCompanion(StationsCompanion data) {
    return Station(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      municipalityId: data.municipalityId.present
          ? data.municipalityId.value
          : this.municipalityId,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      referenceType: data.referenceType.present
          ? data.referenceType.value
          : this.referenceType,
      operatingType: data.operatingType.present
          ? data.operatingType.value
          : this.operatingType,
      verification: data.verification.present
          ? data.verification.value
          : this.verification,
      publication: data.publication.present
          ? data.publication.value
          : this.publication,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      pointRole: data.pointRole.present ? data.pointRole.value : this.pointRole,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Station(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('municipalityId: $municipalityId, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('referenceType: $referenceType, ')
          ..write('operatingType: $operatingType, ')
          ..write('verification: $verification, ')
          ..write('publication: $publication, ')
          ..write('longitude: $longitude, ')
          ..write('latitude: $latitude, ')
          ..write('pointRole: $pointRole')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    id,
    municipalityId,
    slug,
    name,
    referenceType,
    operatingType,
    verification,
    publication,
    longitude,
    latitude,
    pointRole,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Station &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.municipalityId == this.municipalityId &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.referenceType == this.referenceType &&
          other.operatingType == this.operatingType &&
          other.verification == this.verification &&
          other.publication == this.publication &&
          other.longitude == this.longitude &&
          other.latitude == this.latitude &&
          other.pointRole == this.pointRole);
}

class StationsCompanion extends UpdateCompanion<Station> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String> municipalityId;
  final Value<String> slug;
  final Value<String> name;
  final Value<String?> referenceType;
  final Value<String?> operatingType;
  final Value<String> verification;
  final Value<String> publication;
  final Value<double> longitude;
  final Value<double> latitude;
  final Value<String> pointRole;
  final Value<int> rowid;
  const StationsCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.municipalityId = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.referenceType = const Value.absent(),
    this.operatingType = const Value.absent(),
    this.verification = const Value.absent(),
    this.publication = const Value.absent(),
    this.longitude = const Value.absent(),
    this.latitude = const Value.absent(),
    this.pointRole = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StationsCompanion.insert({
    required String packageId,
    required String id,
    required String municipalityId,
    required String slug,
    required String name,
    this.referenceType = const Value.absent(),
    this.operatingType = const Value.absent(),
    required String verification,
    required String publication,
    required double longitude,
    required double latitude,
    required String pointRole,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       municipalityId = Value(municipalityId),
       slug = Value(slug),
       name = Value(name),
       verification = Value(verification),
       publication = Value(publication),
       longitude = Value(longitude),
       latitude = Value(latitude),
       pointRole = Value(pointRole);
  static Insertable<Station> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? municipalityId,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? referenceType,
    Expression<String>? operatingType,
    Expression<String>? verification,
    Expression<String>? publication,
    Expression<double>? longitude,
    Expression<double>? latitude,
    Expression<String>? pointRole,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (municipalityId != null) 'municipality_id': municipalityId,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (referenceType != null) 'reference_type': referenceType,
      if (operatingType != null) 'operating_type': operatingType,
      if (verification != null) 'verification': verification,
      if (publication != null) 'publication': publication,
      if (longitude != null) 'longitude': longitude,
      if (latitude != null) 'latitude': latitude,
      if (pointRole != null) 'point_role': pointRole,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StationsCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String>? municipalityId,
    Value<String>? slug,
    Value<String>? name,
    Value<String?>? referenceType,
    Value<String?>? operatingType,
    Value<String>? verification,
    Value<String>? publication,
    Value<double>? longitude,
    Value<double>? latitude,
    Value<String>? pointRole,
    Value<int>? rowid,
  }) {
    return StationsCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      municipalityId: municipalityId ?? this.municipalityId,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      referenceType: referenceType ?? this.referenceType,
      operatingType: operatingType ?? this.operatingType,
      verification: verification ?? this.verification,
      publication: publication ?? this.publication,
      longitude: longitude ?? this.longitude,
      latitude: latitude ?? this.latitude,
      pointRole: pointRole ?? this.pointRole,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (municipalityId.present) {
      map['municipality_id'] = Variable<String>(municipalityId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (referenceType.present) {
      map['reference_type'] = Variable<String>(referenceType.value);
    }
    if (operatingType.present) {
      map['operating_type'] = Variable<String>(operatingType.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (publication.present) {
      map['publication'] = Variable<String>(publication.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (pointRole.present) {
      map['point_role'] = Variable<String>(pointRole.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StationsCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('municipalityId: $municipalityId, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('referenceType: $referenceType, ')
          ..write('operatingType: $operatingType, ')
          ..write('verification: $verification, ')
          ..write('publication: $publication, ')
          ..write('longitude: $longitude, ')
          ..write('latitude: $latitude, ')
          ..write('pointRole: $pointRole, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PoiStationDistances extends Table
    with TableInfo<PoiStationDistances, PoiStationDistance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PoiStationDistances(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _poiIdMeta = const VerificationMeta('poiId');
  late final GeneratedColumn<String> poiId = GeneratedColumn<String>(
    'poi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _stationNameMeta = const VerificationMeta(
    'stationName',
  );
  late final GeneratedColumn<String> stationName = GeneratedColumn<String>(
    'station_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(station_name)) > 0)',
  );
  static const VerificationMeta _directMetersMeta = const VerificationMeta(
    'directMeters',
  );
  late final GeneratedColumn<double> directMeters = GeneratedColumn<double>(
    'direct_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(direct_meters) IN (\'integer\', \'real\') AND direct_meters >= 0 AND direct_meters <= CAST(\'1.7976931348623157e308\' AS REAL))',
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta(
    'verification',
  );
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(verification)) > 0)',
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (meaning = \'distancia_geodesica_no_recorrido\')',
  );
  static const VerificationMeta _recommendedMeta = const VerificationMeta(
    'recommended',
  );
  late final GeneratedColumn<int> recommended = GeneratedColumn<int>(
    'recommended',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (recommended = 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    poiId,
    stationId,
    stationName,
    directMeters,
    verification,
    meaning,
    recommended,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poi_station_distances';
  @override
  VerificationContext validateIntegrity(
    Insertable<PoiStationDistance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('poi_id')) {
      context.handle(
        _poiIdMeta,
        poiId.isAcceptableOrUnknown(data['poi_id']!, _poiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_poiIdMeta);
    }
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('station_name')) {
      context.handle(
        _stationNameMeta,
        stationName.isAcceptableOrUnknown(
          data['station_name']!,
          _stationNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stationNameMeta);
    }
    if (data.containsKey('direct_meters')) {
      context.handle(
        _directMetersMeta,
        directMeters.isAcceptableOrUnknown(
          data['direct_meters']!,
          _directMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_directMetersMeta);
    }
    if (data.containsKey('verification')) {
      context.handle(
        _verificationMeta,
        verification.isAcceptableOrUnknown(
          data['verification']!,
          _verificationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('recommended')) {
      context.handle(
        _recommendedMeta,
        recommended.isAcceptableOrUnknown(
          data['recommended']!,
          _recommendedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recommendedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, poiId, stationId};
  @override
  PoiStationDistance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoiStationDistance(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      poiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poi_id'],
      )!,
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      stationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_name'],
      )!,
      directMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}direct_meters'],
      )!,
      verification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      recommended: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recommended'],
      )!,
    );
  }

  @override
  PoiStationDistances createAlias(String alias) {
    return PoiStationDistances(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, poi_id, station_id)',
    'FOREIGN KEY(package_id, poi_id)REFERENCES pois(package_id, id)',
    'FOREIGN KEY(package_id, station_id)REFERENCES stations(package_id, id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PoiStationDistance extends DataClass
    implements Insertable<PoiStationDistance> {
  final String packageId;
  final String poiId;
  final String stationId;
  final String stationName;
  final double directMeters;
  final String verification;
  final String meaning;
  final int recommended;
  const PoiStationDistance({
    required this.packageId,
    required this.poiId,
    required this.stationId,
    required this.stationName,
    required this.directMeters,
    required this.verification,
    required this.meaning,
    required this.recommended,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['poi_id'] = Variable<String>(poiId);
    map['station_id'] = Variable<String>(stationId);
    map['station_name'] = Variable<String>(stationName);
    map['direct_meters'] = Variable<double>(directMeters);
    map['verification'] = Variable<String>(verification);
    map['meaning'] = Variable<String>(meaning);
    map['recommended'] = Variable<int>(recommended);
    return map;
  }

  PoiStationDistancesCompanion toCompanion(bool nullToAbsent) {
    return PoiStationDistancesCompanion(
      packageId: Value(packageId),
      poiId: Value(poiId),
      stationId: Value(stationId),
      stationName: Value(stationName),
      directMeters: Value(directMeters),
      verification: Value(verification),
      meaning: Value(meaning),
      recommended: Value(recommended),
    );
  }

  factory PoiStationDistance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoiStationDistance(
      packageId: serializer.fromJson<String>(json['package_id']),
      poiId: serializer.fromJson<String>(json['poi_id']),
      stationId: serializer.fromJson<String>(json['station_id']),
      stationName: serializer.fromJson<String>(json['station_name']),
      directMeters: serializer.fromJson<double>(json['direct_meters']),
      verification: serializer.fromJson<String>(json['verification']),
      meaning: serializer.fromJson<String>(json['meaning']),
      recommended: serializer.fromJson<int>(json['recommended']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'poi_id': serializer.toJson<String>(poiId),
      'station_id': serializer.toJson<String>(stationId),
      'station_name': serializer.toJson<String>(stationName),
      'direct_meters': serializer.toJson<double>(directMeters),
      'verification': serializer.toJson<String>(verification),
      'meaning': serializer.toJson<String>(meaning),
      'recommended': serializer.toJson<int>(recommended),
    };
  }

  PoiStationDistance copyWith({
    String? packageId,
    String? poiId,
    String? stationId,
    String? stationName,
    double? directMeters,
    String? verification,
    String? meaning,
    int? recommended,
  }) => PoiStationDistance(
    packageId: packageId ?? this.packageId,
    poiId: poiId ?? this.poiId,
    stationId: stationId ?? this.stationId,
    stationName: stationName ?? this.stationName,
    directMeters: directMeters ?? this.directMeters,
    verification: verification ?? this.verification,
    meaning: meaning ?? this.meaning,
    recommended: recommended ?? this.recommended,
  );
  PoiStationDistance copyWithCompanion(PoiStationDistancesCompanion data) {
    return PoiStationDistance(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      poiId: data.poiId.present ? data.poiId.value : this.poiId,
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      stationName: data.stationName.present
          ? data.stationName.value
          : this.stationName,
      directMeters: data.directMeters.present
          ? data.directMeters.value
          : this.directMeters,
      verification: data.verification.present
          ? data.verification.value
          : this.verification,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      recommended: data.recommended.present
          ? data.recommended.value
          : this.recommended,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoiStationDistance(')
          ..write('packageId: $packageId, ')
          ..write('poiId: $poiId, ')
          ..write('stationId: $stationId, ')
          ..write('stationName: $stationName, ')
          ..write('directMeters: $directMeters, ')
          ..write('verification: $verification, ')
          ..write('meaning: $meaning, ')
          ..write('recommended: $recommended')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    poiId,
    stationId,
    stationName,
    directMeters,
    verification,
    meaning,
    recommended,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoiStationDistance &&
          other.packageId == this.packageId &&
          other.poiId == this.poiId &&
          other.stationId == this.stationId &&
          other.stationName == this.stationName &&
          other.directMeters == this.directMeters &&
          other.verification == this.verification &&
          other.meaning == this.meaning &&
          other.recommended == this.recommended);
}

class PoiStationDistancesCompanion extends UpdateCompanion<PoiStationDistance> {
  final Value<String> packageId;
  final Value<String> poiId;
  final Value<String> stationId;
  final Value<String> stationName;
  final Value<double> directMeters;
  final Value<String> verification;
  final Value<String> meaning;
  final Value<int> recommended;
  final Value<int> rowid;
  const PoiStationDistancesCompanion({
    this.packageId = const Value.absent(),
    this.poiId = const Value.absent(),
    this.stationId = const Value.absent(),
    this.stationName = const Value.absent(),
    this.directMeters = const Value.absent(),
    this.verification = const Value.absent(),
    this.meaning = const Value.absent(),
    this.recommended = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoiStationDistancesCompanion.insert({
    required String packageId,
    required String poiId,
    required String stationId,
    required String stationName,
    required double directMeters,
    required String verification,
    required String meaning,
    required int recommended,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       poiId = Value(poiId),
       stationId = Value(stationId),
       stationName = Value(stationName),
       directMeters = Value(directMeters),
       verification = Value(verification),
       meaning = Value(meaning),
       recommended = Value(recommended);
  static Insertable<PoiStationDistance> custom({
    Expression<String>? packageId,
    Expression<String>? poiId,
    Expression<String>? stationId,
    Expression<String>? stationName,
    Expression<double>? directMeters,
    Expression<String>? verification,
    Expression<String>? meaning,
    Expression<int>? recommended,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (poiId != null) 'poi_id': poiId,
      if (stationId != null) 'station_id': stationId,
      if (stationName != null) 'station_name': stationName,
      if (directMeters != null) 'direct_meters': directMeters,
      if (verification != null) 'verification': verification,
      if (meaning != null) 'meaning': meaning,
      if (recommended != null) 'recommended': recommended,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoiStationDistancesCompanion copyWith({
    Value<String>? packageId,
    Value<String>? poiId,
    Value<String>? stationId,
    Value<String>? stationName,
    Value<double>? directMeters,
    Value<String>? verification,
    Value<String>? meaning,
    Value<int>? recommended,
    Value<int>? rowid,
  }) {
    return PoiStationDistancesCompanion(
      packageId: packageId ?? this.packageId,
      poiId: poiId ?? this.poiId,
      stationId: stationId ?? this.stationId,
      stationName: stationName ?? this.stationName,
      directMeters: directMeters ?? this.directMeters,
      verification: verification ?? this.verification,
      meaning: meaning ?? this.meaning,
      recommended: recommended ?? this.recommended,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (poiId.present) {
      map['poi_id'] = Variable<String>(poiId.value);
    }
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (stationName.present) {
      map['station_name'] = Variable<String>(stationName.value);
    }
    if (directMeters.present) {
      map['direct_meters'] = Variable<double>(directMeters.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (recommended.present) {
      map['recommended'] = Variable<int>(recommended.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoiStationDistancesCompanion(')
          ..write('packageId: $packageId, ')
          ..write('poiId: $poiId, ')
          ..write('stationId: $stationId, ')
          ..write('stationName: $stationName, ')
          ..write('directMeters: $directMeters, ')
          ..write('verification: $verification, ')
          ..write('meaning: $meaning, ')
          ..write('recommended: $recommended, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PoiSources extends Table with TableInfo<PoiSources, PoiSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PoiSources(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _poiIdMeta = const VerificationMeta('poiId');
  late final GeneratedColumn<String> poiId = GeneratedColumn<String>(
    'poi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(source_id) = 36 AND source_id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(title)) > 0)',
  );
  static const VerificationMeta _organizationMeta = const VerificationMeta(
    'organization',
  );
  late final GeneratedColumn<String> organization = GeneratedColumn<String>(
    'organization',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(organization)) > 0)',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (url LIKE \'https://_%\' OR url LIKE \'http://_%\')',
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(license)) > 0)',
  );
  static const VerificationMeta _consultedOnMeta = const VerificationMeta(
    'consultedOn',
  );
  late final GeneratedColumn<String> consultedOn = GeneratedColumn<String>(
    'consulted_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(reference)) > 0)',
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(scope)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    poiId,
    sourceId,
    title,
    organization,
    url,
    license,
    consultedOn,
    reference,
    scope,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poi_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<PoiSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('poi_id')) {
      context.handle(
        _poiIdMeta,
        poiId.isAcceptableOrUnknown(data['poi_id']!, _poiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_poiIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('organization')) {
      context.handle(
        _organizationMeta,
        organization.isAcceptableOrUnknown(
          data['organization']!,
          _organizationMeta,
        ),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    }
    if (data.containsKey('consulted_on')) {
      context.handle(
        _consultedOnMeta,
        consultedOn.isAcceptableOrUnknown(
          data['consulted_on']!,
          _consultedOnMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, poiId, sourceId};
  @override
  PoiSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoiSource(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      poiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poi_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      organization: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      ),
      consultedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consulted_on'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
    );
  }

  @override
  PoiSources createAlias(String alias) {
    return PoiSources(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, poi_id, source_id)',
    'FOREIGN KEY(package_id, poi_id)REFERENCES pois(package_id, id)',
    'CHECK(url IS NOT NULL OR reference IS NOT NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PoiSource extends DataClass implements Insertable<PoiSource> {
  final String packageId;
  final String poiId;
  final String sourceId;
  final String title;
  final String? organization;
  final String? url;
  final String? license;
  final String? consultedOn;
  final String? reference;
  final String scope;
  const PoiSource({
    required this.packageId,
    required this.poiId,
    required this.sourceId,
    required this.title,
    this.organization,
    this.url,
    this.license,
    this.consultedOn,
    this.reference,
    required this.scope,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['poi_id'] = Variable<String>(poiId);
    map['source_id'] = Variable<String>(sourceId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || organization != null) {
      map['organization'] = Variable<String>(organization);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || license != null) {
      map['license'] = Variable<String>(license);
    }
    if (!nullToAbsent || consultedOn != null) {
      map['consulted_on'] = Variable<String>(consultedOn);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['scope'] = Variable<String>(scope);
    return map;
  }

  PoiSourcesCompanion toCompanion(bool nullToAbsent) {
    return PoiSourcesCompanion(
      packageId: Value(packageId),
      poiId: Value(poiId),
      sourceId: Value(sourceId),
      title: Value(title),
      organization: organization == null && nullToAbsent
          ? const Value.absent()
          : Value(organization),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      license: license == null && nullToAbsent
          ? const Value.absent()
          : Value(license),
      consultedOn: consultedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(consultedOn),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      scope: Value(scope),
    );
  }

  factory PoiSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoiSource(
      packageId: serializer.fromJson<String>(json['package_id']),
      poiId: serializer.fromJson<String>(json['poi_id']),
      sourceId: serializer.fromJson<String>(json['source_id']),
      title: serializer.fromJson<String>(json['title']),
      organization: serializer.fromJson<String?>(json['organization']),
      url: serializer.fromJson<String?>(json['url']),
      license: serializer.fromJson<String?>(json['license']),
      consultedOn: serializer.fromJson<String?>(json['consulted_on']),
      reference: serializer.fromJson<String?>(json['reference']),
      scope: serializer.fromJson<String>(json['scope']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'poi_id': serializer.toJson<String>(poiId),
      'source_id': serializer.toJson<String>(sourceId),
      'title': serializer.toJson<String>(title),
      'organization': serializer.toJson<String?>(organization),
      'url': serializer.toJson<String?>(url),
      'license': serializer.toJson<String?>(license),
      'consulted_on': serializer.toJson<String?>(consultedOn),
      'reference': serializer.toJson<String?>(reference),
      'scope': serializer.toJson<String>(scope),
    };
  }

  PoiSource copyWith({
    String? packageId,
    String? poiId,
    String? sourceId,
    String? title,
    Value<String?> organization = const Value.absent(),
    Value<String?> url = const Value.absent(),
    Value<String?> license = const Value.absent(),
    Value<String?> consultedOn = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    String? scope,
  }) => PoiSource(
    packageId: packageId ?? this.packageId,
    poiId: poiId ?? this.poiId,
    sourceId: sourceId ?? this.sourceId,
    title: title ?? this.title,
    organization: organization.present ? organization.value : this.organization,
    url: url.present ? url.value : this.url,
    license: license.present ? license.value : this.license,
    consultedOn: consultedOn.present ? consultedOn.value : this.consultedOn,
    reference: reference.present ? reference.value : this.reference,
    scope: scope ?? this.scope,
  );
  PoiSource copyWithCompanion(PoiSourcesCompanion data) {
    return PoiSource(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      poiId: data.poiId.present ? data.poiId.value : this.poiId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      title: data.title.present ? data.title.value : this.title,
      organization: data.organization.present
          ? data.organization.value
          : this.organization,
      url: data.url.present ? data.url.value : this.url,
      license: data.license.present ? data.license.value : this.license,
      consultedOn: data.consultedOn.present
          ? data.consultedOn.value
          : this.consultedOn,
      reference: data.reference.present ? data.reference.value : this.reference,
      scope: data.scope.present ? data.scope.value : this.scope,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoiSource(')
          ..write('packageId: $packageId, ')
          ..write('poiId: $poiId, ')
          ..write('sourceId: $sourceId, ')
          ..write('title: $title, ')
          ..write('organization: $organization, ')
          ..write('url: $url, ')
          ..write('license: $license, ')
          ..write('consultedOn: $consultedOn, ')
          ..write('reference: $reference, ')
          ..write('scope: $scope')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    poiId,
    sourceId,
    title,
    organization,
    url,
    license,
    consultedOn,
    reference,
    scope,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoiSource &&
          other.packageId == this.packageId &&
          other.poiId == this.poiId &&
          other.sourceId == this.sourceId &&
          other.title == this.title &&
          other.organization == this.organization &&
          other.url == this.url &&
          other.license == this.license &&
          other.consultedOn == this.consultedOn &&
          other.reference == this.reference &&
          other.scope == this.scope);
}

class PoiSourcesCompanion extends UpdateCompanion<PoiSource> {
  final Value<String> packageId;
  final Value<String> poiId;
  final Value<String> sourceId;
  final Value<String> title;
  final Value<String?> organization;
  final Value<String?> url;
  final Value<String?> license;
  final Value<String?> consultedOn;
  final Value<String?> reference;
  final Value<String> scope;
  final Value<int> rowid;
  const PoiSourcesCompanion({
    this.packageId = const Value.absent(),
    this.poiId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.title = const Value.absent(),
    this.organization = const Value.absent(),
    this.url = const Value.absent(),
    this.license = const Value.absent(),
    this.consultedOn = const Value.absent(),
    this.reference = const Value.absent(),
    this.scope = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoiSourcesCompanion.insert({
    required String packageId,
    required String poiId,
    required String sourceId,
    required String title,
    this.organization = const Value.absent(),
    this.url = const Value.absent(),
    this.license = const Value.absent(),
    this.consultedOn = const Value.absent(),
    this.reference = const Value.absent(),
    required String scope,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       poiId = Value(poiId),
       sourceId = Value(sourceId),
       title = Value(title),
       scope = Value(scope);
  static Insertable<PoiSource> custom({
    Expression<String>? packageId,
    Expression<String>? poiId,
    Expression<String>? sourceId,
    Expression<String>? title,
    Expression<String>? organization,
    Expression<String>? url,
    Expression<String>? license,
    Expression<String>? consultedOn,
    Expression<String>? reference,
    Expression<String>? scope,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (poiId != null) 'poi_id': poiId,
      if (sourceId != null) 'source_id': sourceId,
      if (title != null) 'title': title,
      if (organization != null) 'organization': organization,
      if (url != null) 'url': url,
      if (license != null) 'license': license,
      if (consultedOn != null) 'consulted_on': consultedOn,
      if (reference != null) 'reference': reference,
      if (scope != null) 'scope': scope,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoiSourcesCompanion copyWith({
    Value<String>? packageId,
    Value<String>? poiId,
    Value<String>? sourceId,
    Value<String>? title,
    Value<String?>? organization,
    Value<String?>? url,
    Value<String?>? license,
    Value<String?>? consultedOn,
    Value<String?>? reference,
    Value<String>? scope,
    Value<int>? rowid,
  }) {
    return PoiSourcesCompanion(
      packageId: packageId ?? this.packageId,
      poiId: poiId ?? this.poiId,
      sourceId: sourceId ?? this.sourceId,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      url: url ?? this.url,
      license: license ?? this.license,
      consultedOn: consultedOn ?? this.consultedOn,
      reference: reference ?? this.reference,
      scope: scope ?? this.scope,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (poiId.present) {
      map['poi_id'] = Variable<String>(poiId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (organization.present) {
      map['organization'] = Variable<String>(organization.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (consultedOn.present) {
      map['consulted_on'] = Variable<String>(consultedOn.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoiSourcesCompanion(')
          ..write('packageId: $packageId, ')
          ..write('poiId: $poiId, ')
          ..write('sourceId: $sourceId, ')
          ..write('title: $title, ')
          ..write('organization: $organization, ')
          ..write('url: $url, ')
          ..write('license: $license, ')
          ..write('consultedOn: $consultedOn, ')
          ..write('reference: $reference, ')
          ..write('scope: $scope, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PoiImages extends Table with TableInfo<PoiImages, PoiImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PoiImages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _poiIdMeta = const VerificationMeta('poiId');
  late final GeneratedColumn<String> poiId = GeneratedColumn<String>(
    'poi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(source_id) = 36 AND source_id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(author)) > 0)',
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(license)) > 0)',
  );
  static const VerificationMeta _licenseUrlMeta = const VerificationMeta(
    'licenseUrl',
  );
  late final GeneratedColumn<String> licenseUrl = GeneratedColumn<String>(
    'license_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (license_url LIKE \'https://_%\' OR license_url LIKE \'http://_%\')',
  );
  static const VerificationMeta _attributionMeta = const VerificationMeta(
    'attribution',
  );
  late final GeneratedColumn<String> attribution = GeneratedColumn<String>(
    'attribution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(attribution)) > 0)',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(sort_order) = \'integer\' AND sort_order BETWEEN 0 AND 2147483647)',
  );
  static const VerificationMeta _coverMeta = const VerificationMeta('cover');
  late final GeneratedColumn<int> cover = GeneratedColumn<int>(
    'cover',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(cover) = \'integer\' AND cover IN (0, 1))',
  );
  static const VerificationMeta _reviewMeta = const VerificationMeta('review');
  late final GeneratedColumn<String> review = GeneratedColumn<String>(
    'review',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (review = \'aprobado\')',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    id,
    poiId,
    sourceId,
    sourceUrl,
    author,
    license,
    licenseUrl,
    attribution,
    sortOrder,
    cover,
    review,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poi_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<PoiImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('poi_id')) {
      context.handle(
        _poiIdMeta,
        poiId.isAcceptableOrUnknown(data['poi_id']!, _poiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_poiIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    } else if (isInserting) {
      context.missing(_authorMeta);
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('license_url')) {
      context.handle(
        _licenseUrlMeta,
        licenseUrl.isAcceptableOrUnknown(data['license_url']!, _licenseUrlMeta),
      );
    }
    if (data.containsKey('attribution')) {
      context.handle(
        _attributionMeta,
        attribution.isAcceptableOrUnknown(
          data['attribution']!,
          _attributionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attributionMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('cover')) {
      context.handle(
        _coverMeta,
        cover.isAcceptableOrUnknown(data['cover']!, _coverMeta),
      );
    } else if (isInserting) {
      context.missing(_coverMeta);
    }
    if (data.containsKey('review')) {
      context.handle(
        _reviewMeta,
        review.isAcceptableOrUnknown(data['review']!, _reviewMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  PoiImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoiImage(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      poiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poi_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      licenseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_url'],
      ),
      attribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribution'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      cover: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cover'],
      )!,
      review: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review'],
      )!,
    );
  }

  @override
  PoiImages createAlias(String alias) {
    return PoiImages(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'FOREIGN KEY(package_id, poi_id)REFERENCES pois(package_id, id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PoiImage extends DataClass implements Insertable<PoiImage> {
  final String packageId;
  final String id;
  final String poiId;
  final String sourceId;
  final String? sourceUrl;
  final String author;
  final String license;
  final String? licenseUrl;
  final String attribution;
  final int sortOrder;
  final int cover;
  final String review;
  const PoiImage({
    required this.packageId,
    required this.id,
    required this.poiId,
    required this.sourceId,
    this.sourceUrl,
    required this.author,
    required this.license,
    this.licenseUrl,
    required this.attribution,
    required this.sortOrder,
    required this.cover,
    required this.review,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    map['poi_id'] = Variable<String>(poiId);
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    map['author'] = Variable<String>(author);
    map['license'] = Variable<String>(license);
    if (!nullToAbsent || licenseUrl != null) {
      map['license_url'] = Variable<String>(licenseUrl);
    }
    map['attribution'] = Variable<String>(attribution);
    map['sort_order'] = Variable<int>(sortOrder);
    map['cover'] = Variable<int>(cover);
    map['review'] = Variable<String>(review);
    return map;
  }

  PoiImagesCompanion toCompanion(bool nullToAbsent) {
    return PoiImagesCompanion(
      packageId: Value(packageId),
      id: Value(id),
      poiId: Value(poiId),
      sourceId: Value(sourceId),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      author: Value(author),
      license: Value(license),
      licenseUrl: licenseUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(licenseUrl),
      attribution: Value(attribution),
      sortOrder: Value(sortOrder),
      cover: Value(cover),
      review: Value(review),
    );
  }

  factory PoiImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoiImage(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      poiId: serializer.fromJson<String>(json['poi_id']),
      sourceId: serializer.fromJson<String>(json['source_id']),
      sourceUrl: serializer.fromJson<String?>(json['source_url']),
      author: serializer.fromJson<String>(json['author']),
      license: serializer.fromJson<String>(json['license']),
      licenseUrl: serializer.fromJson<String?>(json['license_url']),
      attribution: serializer.fromJson<String>(json['attribution']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      cover: serializer.fromJson<int>(json['cover']),
      review: serializer.fromJson<String>(json['review']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'poi_id': serializer.toJson<String>(poiId),
      'source_id': serializer.toJson<String>(sourceId),
      'source_url': serializer.toJson<String?>(sourceUrl),
      'author': serializer.toJson<String>(author),
      'license': serializer.toJson<String>(license),
      'license_url': serializer.toJson<String?>(licenseUrl),
      'attribution': serializer.toJson<String>(attribution),
      'sort_order': serializer.toJson<int>(sortOrder),
      'cover': serializer.toJson<int>(cover),
      'review': serializer.toJson<String>(review),
    };
  }

  PoiImage copyWith({
    String? packageId,
    String? id,
    String? poiId,
    String? sourceId,
    Value<String?> sourceUrl = const Value.absent(),
    String? author,
    String? license,
    Value<String?> licenseUrl = const Value.absent(),
    String? attribution,
    int? sortOrder,
    int? cover,
    String? review,
  }) => PoiImage(
    packageId: packageId ?? this.packageId,
    id: id ?? this.id,
    poiId: poiId ?? this.poiId,
    sourceId: sourceId ?? this.sourceId,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    author: author ?? this.author,
    license: license ?? this.license,
    licenseUrl: licenseUrl.present ? licenseUrl.value : this.licenseUrl,
    attribution: attribution ?? this.attribution,
    sortOrder: sortOrder ?? this.sortOrder,
    cover: cover ?? this.cover,
    review: review ?? this.review,
  );
  PoiImage copyWithCompanion(PoiImagesCompanion data) {
    return PoiImage(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      poiId: data.poiId.present ? data.poiId.value : this.poiId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      author: data.author.present ? data.author.value : this.author,
      license: data.license.present ? data.license.value : this.license,
      licenseUrl: data.licenseUrl.present
          ? data.licenseUrl.value
          : this.licenseUrl,
      attribution: data.attribution.present
          ? data.attribution.value
          : this.attribution,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      cover: data.cover.present ? data.cover.value : this.cover,
      review: data.review.present ? data.review.value : this.review,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoiImage(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('poiId: $poiId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('author: $author, ')
          ..write('license: $license, ')
          ..write('licenseUrl: $licenseUrl, ')
          ..write('attribution: $attribution, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('cover: $cover, ')
          ..write('review: $review')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    id,
    poiId,
    sourceId,
    sourceUrl,
    author,
    license,
    licenseUrl,
    attribution,
    sortOrder,
    cover,
    review,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoiImage &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.poiId == this.poiId &&
          other.sourceId == this.sourceId &&
          other.sourceUrl == this.sourceUrl &&
          other.author == this.author &&
          other.license == this.license &&
          other.licenseUrl == this.licenseUrl &&
          other.attribution == this.attribution &&
          other.sortOrder == this.sortOrder &&
          other.cover == this.cover &&
          other.review == this.review);
}

class PoiImagesCompanion extends UpdateCompanion<PoiImage> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String> poiId;
  final Value<String> sourceId;
  final Value<String?> sourceUrl;
  final Value<String> author;
  final Value<String> license;
  final Value<String?> licenseUrl;
  final Value<String> attribution;
  final Value<int> sortOrder;
  final Value<int> cover;
  final Value<String> review;
  final Value<int> rowid;
  const PoiImagesCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.poiId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.author = const Value.absent(),
    this.license = const Value.absent(),
    this.licenseUrl = const Value.absent(),
    this.attribution = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.cover = const Value.absent(),
    this.review = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoiImagesCompanion.insert({
    required String packageId,
    required String id,
    required String poiId,
    required String sourceId,
    this.sourceUrl = const Value.absent(),
    required String author,
    required String license,
    this.licenseUrl = const Value.absent(),
    required String attribution,
    required int sortOrder,
    required int cover,
    required String review,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       poiId = Value(poiId),
       sourceId = Value(sourceId),
       author = Value(author),
       license = Value(license),
       attribution = Value(attribution),
       sortOrder = Value(sortOrder),
       cover = Value(cover),
       review = Value(review);
  static Insertable<PoiImage> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? poiId,
    Expression<String>? sourceId,
    Expression<String>? sourceUrl,
    Expression<String>? author,
    Expression<String>? license,
    Expression<String>? licenseUrl,
    Expression<String>? attribution,
    Expression<int>? sortOrder,
    Expression<int>? cover,
    Expression<String>? review,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (poiId != null) 'poi_id': poiId,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (author != null) 'author': author,
      if (license != null) 'license': license,
      if (licenseUrl != null) 'license_url': licenseUrl,
      if (attribution != null) 'attribution': attribution,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (cover != null) 'cover': cover,
      if (review != null) 'review': review,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoiImagesCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String>? poiId,
    Value<String>? sourceId,
    Value<String?>? sourceUrl,
    Value<String>? author,
    Value<String>? license,
    Value<String?>? licenseUrl,
    Value<String>? attribution,
    Value<int>? sortOrder,
    Value<int>? cover,
    Value<String>? review,
    Value<int>? rowid,
  }) {
    return PoiImagesCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      poiId: poiId ?? this.poiId,
      sourceId: sourceId ?? this.sourceId,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      author: author ?? this.author,
      license: license ?? this.license,
      licenseUrl: licenseUrl ?? this.licenseUrl,
      attribution: attribution ?? this.attribution,
      sortOrder: sortOrder ?? this.sortOrder,
      cover: cover ?? this.cover,
      review: review ?? this.review,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (poiId.present) {
      map['poi_id'] = Variable<String>(poiId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (licenseUrl.present) {
      map['license_url'] = Variable<String>(licenseUrl.value);
    }
    if (attribution.present) {
      map['attribution'] = Variable<String>(attribution.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (cover.present) {
      map['cover'] = Variable<int>(cover.value);
    }
    if (review.present) {
      map['review'] = Variable<String>(review.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoiImagesCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('poiId: $poiId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('author: $author, ')
          ..write('license: $license, ')
          ..write('licenseUrl: $licenseUrl, ')
          ..write('attribution: $attribution, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('cover: $cover, ')
          ..write('review: $review, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MediaObjects extends Table with TableInfo<MediaObjects, MediaObject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MediaObjects(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(sha256) = 64 AND sha256 NOT GLOB \'*[^0-9a-f]*\')',
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(bytes) = \'integer\' AND bytes BETWEEN 1 AND 67108864)',
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE CHECK (relative_path = \'media/objects/\' || sha256 || \'.webp\')',
  );
  @override
  List<GeneratedColumn> get $columns => [sha256, bytes, relativePath];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_objects';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaObject> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sha256};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sha256, bytes},
  ];
  @override
  MediaObject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaObject(
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
    );
  }

  @override
  MediaObjects createAlias(String alias) {
    return MediaObjects(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(sha256, bytes)'];
  @override
  bool get dontWriteConstraints => true;
}

class MediaObject extends DataClass implements Insertable<MediaObject> {
  final String sha256;
  final int bytes;
  final String relativePath;
  const MediaObject({
    required this.sha256,
    required this.bytes,
    required this.relativePath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sha256'] = Variable<String>(sha256);
    map['bytes'] = Variable<int>(bytes);
    map['relative_path'] = Variable<String>(relativePath);
    return map;
  }

  MediaObjectsCompanion toCompanion(bool nullToAbsent) {
    return MediaObjectsCompanion(
      sha256: Value(sha256),
      bytes: Value(bytes),
      relativePath: Value(relativePath),
    );
  }

  factory MediaObject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaObject(
      sha256: serializer.fromJson<String>(json['sha256']),
      bytes: serializer.fromJson<int>(json['bytes']),
      relativePath: serializer.fromJson<String>(json['relative_path']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sha256': serializer.toJson<String>(sha256),
      'bytes': serializer.toJson<int>(bytes),
      'relative_path': serializer.toJson<String>(relativePath),
    };
  }

  MediaObject copyWith({String? sha256, int? bytes, String? relativePath}) =>
      MediaObject(
        sha256: sha256 ?? this.sha256,
        bytes: bytes ?? this.bytes,
        relativePath: relativePath ?? this.relativePath,
      );
  MediaObject copyWithCompanion(MediaObjectsCompanion data) {
    return MediaObject(
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaObject(')
          ..write('sha256: $sha256, ')
          ..write('bytes: $bytes, ')
          ..write('relativePath: $relativePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sha256, bytes, relativePath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaObject &&
          other.sha256 == this.sha256 &&
          other.bytes == this.bytes &&
          other.relativePath == this.relativePath);
}

class MediaObjectsCompanion extends UpdateCompanion<MediaObject> {
  final Value<String> sha256;
  final Value<int> bytes;
  final Value<String> relativePath;
  final Value<int> rowid;
  const MediaObjectsCompanion({
    this.sha256 = const Value.absent(),
    this.bytes = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaObjectsCompanion.insert({
    required String sha256,
    required int bytes,
    required String relativePath,
    this.rowid = const Value.absent(),
  }) : sha256 = Value(sha256),
       bytes = Value(bytes),
       relativePath = Value(relativePath);
  static Insertable<MediaObject> custom({
    Expression<String>? sha256,
    Expression<int>? bytes,
    Expression<String>? relativePath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sha256 != null) 'sha256': sha256,
      if (bytes != null) 'bytes': bytes,
      if (relativePath != null) 'relative_path': relativePath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaObjectsCompanion copyWith({
    Value<String>? sha256,
    Value<int>? bytes,
    Value<String>? relativePath,
    Value<int>? rowid,
  }) {
    return MediaObjectsCompanion(
      sha256: sha256 ?? this.sha256,
      bytes: bytes ?? this.bytes,
      relativePath: relativePath ?? this.relativePath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaObjectsCompanion(')
          ..write('sha256: $sha256, ')
          ..write('bytes: $bytes, ')
          ..write('relativePath: $relativePath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ImageVariants extends Table with TableInfo<ImageVariants, ImageVariant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ImageVariants(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  late final GeneratedColumn<String> imageId = GeneratedColumn<String>(
    'image_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'portada\', \'miniatura\'))',
  );
  static const VerificationMeta _uriMeta = const VerificationMeta('uri');
  late final GeneratedColumn<String> uri = GeneratedColumn<String>(
    'uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (uri GLOB \'[a-z0-9]*\' AND uri NOT GLOB \'*//*\' AND substr(uri, 1, length(uri) - 5) NOT GLOB \'*[^a-z0-9/_-]*\' AND uri GLOB(\'*/\' || sha256 || \'/\' || kind || \'.webp\'))',
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (mime = \'image/webp\')',
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(width) = \'integer\' AND width BETWEEN 1 AND 2147483647)',
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(height) = \'integer\' AND height BETWEEN 1 AND 2147483647)',
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(bytes) = \'integer\' AND bytes BETWEEN 1 AND 67108864)',
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(sha256) = 64 AND sha256 NOT GLOB \'*[^0-9a-f]*\')',
  );
  static const VerificationMeta _changesMeta = const VerificationMeta(
    'changes',
  );
  late final GeneratedColumn<String> changes = GeneratedColumn<String>(
    'changes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(changes)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    imageId,
    kind,
    uri,
    mime,
    width,
    height,
    bytes,
    sha256,
    changes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'image_variants';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImageVariant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_imageIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('uri')) {
      context.handle(
        _uriMeta,
        uri.isAcceptableOrUnknown(data['uri']!, _uriMeta),
      );
    } else if (isInserting) {
      context.missing(_uriMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('changes')) {
      context.handle(
        _changesMeta,
        changes.isAcceptableOrUnknown(data['changes']!, _changesMeta),
      );
    } else if (isInserting) {
      context.missing(_changesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, imageId, kind};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, uri},
  ];
  @override
  ImageVariant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImageVariant(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      uri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uri'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      changes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changes'],
      )!,
    );
  }

  @override
  ImageVariants createAlias(String alias) {
    return ImageVariants(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, image_id, kind)',
    'UNIQUE(package_id, uri)',
    'FOREIGN KEY(package_id, image_id)REFERENCES poi_images(package_id, id)',
    'FOREIGN KEY(sha256, bytes)REFERENCES media_objects(sha256, bytes)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ImageVariant extends DataClass implements Insertable<ImageVariant> {
  final String packageId;
  final String imageId;
  final String kind;
  final String uri;
  final String mime;
  final int width;
  final int height;
  final int bytes;
  final String sha256;
  final String changes;
  const ImageVariant({
    required this.packageId,
    required this.imageId,
    required this.kind,
    required this.uri,
    required this.mime,
    required this.width,
    required this.height,
    required this.bytes,
    required this.sha256,
    required this.changes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['image_id'] = Variable<String>(imageId);
    map['kind'] = Variable<String>(kind);
    map['uri'] = Variable<String>(uri);
    map['mime'] = Variable<String>(mime);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['bytes'] = Variable<int>(bytes);
    map['sha256'] = Variable<String>(sha256);
    map['changes'] = Variable<String>(changes);
    return map;
  }

  ImageVariantsCompanion toCompanion(bool nullToAbsent) {
    return ImageVariantsCompanion(
      packageId: Value(packageId),
      imageId: Value(imageId),
      kind: Value(kind),
      uri: Value(uri),
      mime: Value(mime),
      width: Value(width),
      height: Value(height),
      bytes: Value(bytes),
      sha256: Value(sha256),
      changes: Value(changes),
    );
  }

  factory ImageVariant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImageVariant(
      packageId: serializer.fromJson<String>(json['package_id']),
      imageId: serializer.fromJson<String>(json['image_id']),
      kind: serializer.fromJson<String>(json['kind']),
      uri: serializer.fromJson<String>(json['uri']),
      mime: serializer.fromJson<String>(json['mime']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      bytes: serializer.fromJson<int>(json['bytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      changes: serializer.fromJson<String>(json['changes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'image_id': serializer.toJson<String>(imageId),
      'kind': serializer.toJson<String>(kind),
      'uri': serializer.toJson<String>(uri),
      'mime': serializer.toJson<String>(mime),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'bytes': serializer.toJson<int>(bytes),
      'sha256': serializer.toJson<String>(sha256),
      'changes': serializer.toJson<String>(changes),
    };
  }

  ImageVariant copyWith({
    String? packageId,
    String? imageId,
    String? kind,
    String? uri,
    String? mime,
    int? width,
    int? height,
    int? bytes,
    String? sha256,
    String? changes,
  }) => ImageVariant(
    packageId: packageId ?? this.packageId,
    imageId: imageId ?? this.imageId,
    kind: kind ?? this.kind,
    uri: uri ?? this.uri,
    mime: mime ?? this.mime,
    width: width ?? this.width,
    height: height ?? this.height,
    bytes: bytes ?? this.bytes,
    sha256: sha256 ?? this.sha256,
    changes: changes ?? this.changes,
  );
  ImageVariant copyWithCompanion(ImageVariantsCompanion data) {
    return ImageVariant(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      kind: data.kind.present ? data.kind.value : this.kind,
      uri: data.uri.present ? data.uri.value : this.uri,
      mime: data.mime.present ? data.mime.value : this.mime,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      changes: data.changes.present ? data.changes.value : this.changes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImageVariant(')
          ..write('packageId: $packageId, ')
          ..write('imageId: $imageId, ')
          ..write('kind: $kind, ')
          ..write('uri: $uri, ')
          ..write('mime: $mime, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('bytes: $bytes, ')
          ..write('sha256: $sha256, ')
          ..write('changes: $changes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    imageId,
    kind,
    uri,
    mime,
    width,
    height,
    bytes,
    sha256,
    changes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImageVariant &&
          other.packageId == this.packageId &&
          other.imageId == this.imageId &&
          other.kind == this.kind &&
          other.uri == this.uri &&
          other.mime == this.mime &&
          other.width == this.width &&
          other.height == this.height &&
          other.bytes == this.bytes &&
          other.sha256 == this.sha256 &&
          other.changes == this.changes);
}

class ImageVariantsCompanion extends UpdateCompanion<ImageVariant> {
  final Value<String> packageId;
  final Value<String> imageId;
  final Value<String> kind;
  final Value<String> uri;
  final Value<String> mime;
  final Value<int> width;
  final Value<int> height;
  final Value<int> bytes;
  final Value<String> sha256;
  final Value<String> changes;
  final Value<int> rowid;
  const ImageVariantsCompanion({
    this.packageId = const Value.absent(),
    this.imageId = const Value.absent(),
    this.kind = const Value.absent(),
    this.uri = const Value.absent(),
    this.mime = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.bytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.changes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImageVariantsCompanion.insert({
    required String packageId,
    required String imageId,
    required String kind,
    required String uri,
    required String mime,
    required int width,
    required int height,
    required int bytes,
    required String sha256,
    required String changes,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       imageId = Value(imageId),
       kind = Value(kind),
       uri = Value(uri),
       mime = Value(mime),
       width = Value(width),
       height = Value(height),
       bytes = Value(bytes),
       sha256 = Value(sha256),
       changes = Value(changes);
  static Insertable<ImageVariant> custom({
    Expression<String>? packageId,
    Expression<String>? imageId,
    Expression<String>? kind,
    Expression<String>? uri,
    Expression<String>? mime,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? bytes,
    Expression<String>? sha256,
    Expression<String>? changes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (imageId != null) 'image_id': imageId,
      if (kind != null) 'kind': kind,
      if (uri != null) 'uri': uri,
      if (mime != null) 'mime': mime,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (bytes != null) 'bytes': bytes,
      if (sha256 != null) 'sha256': sha256,
      if (changes != null) 'changes': changes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImageVariantsCompanion copyWith({
    Value<String>? packageId,
    Value<String>? imageId,
    Value<String>? kind,
    Value<String>? uri,
    Value<String>? mime,
    Value<int>? width,
    Value<int>? height,
    Value<int>? bytes,
    Value<String>? sha256,
    Value<String>? changes,
    Value<int>? rowid,
  }) {
    return ImageVariantsCompanion(
      packageId: packageId ?? this.packageId,
      imageId: imageId ?? this.imageId,
      kind: kind ?? this.kind,
      uri: uri ?? this.uri,
      mime: mime ?? this.mime,
      width: width ?? this.width,
      height: height ?? this.height,
      bytes: bytes ?? this.bytes,
      sha256: sha256 ?? this.sha256,
      changes: changes ?? this.changes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (imageId.present) {
      map['image_id'] = Variable<String>(imageId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (uri.present) {
      map['uri'] = Variable<String>(uri.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (changes.present) {
      map['changes'] = Variable<String>(changes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImageVariantsCompanion(')
          ..write('packageId: $packageId, ')
          ..write('imageId: $imageId, ')
          ..write('kind: $kind, ')
          ..write('uri: $uri, ')
          ..write('mime: $mime, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('bytes: $bytes, ')
          ..write('sha256: $sha256, ')
          ..write('changes: $changes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PoiTranslations extends Table
    with TableInfo<PoiTranslations, PoiTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PoiTranslations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _poiIdMeta = const VerificationMeta('poiId');
  late final GeneratedColumn<String> poiId = GeneratedColumn<String>(
    'poi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (language GLOB \'[a-z][a-z]\' AND length(language) = 2)',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0 AND length(CAST(name AS BLOB)) <= 512 AND instr(name, char(0)) = 0)',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(description)) > 0 AND length(CAST(description AS BLOB)) <= 16384 AND instr(description, char(0)) = 0)',
  );
  static const VerificationMeta _relevanceMeta = const VerificationMeta(
    'relevance',
  );
  late final GeneratedColumn<String> relevance = GeneratedColumn<String>(
    'relevance',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(relevance)) > 0 AND length(CAST(relevance AS BLOB)) <= 16384 AND instr(relevance, char(0)) = 0)',
  );
  static const VerificationMeta _recommendationsMeta = const VerificationMeta(
    'recommendations',
  );
  late final GeneratedColumn<String> recommendations = GeneratedColumn<String>(
    'recommendations',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(recommendations)) > 0 AND length(CAST(recommendations AS BLOB)) <= 16384 AND instr(recommendations, char(0)) = 0)',
  );
  static const VerificationMeta _visitInfoMeta = const VerificationMeta(
    'visitInfo',
  );
  late final GeneratedColumn<String> visitInfo = GeneratedColumn<String>(
    'visit_info',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(trim(visit_info)) > 0 AND length(CAST(visit_info AS BLOB)) <= 16384 AND instr(visit_info, char(0)) = 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    poiId,
    language,
    name,
    description,
    relevance,
    recommendations,
    visitInfo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poi_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PoiTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('poi_id')) {
      context.handle(
        _poiIdMeta,
        poiId.isAcceptableOrUnknown(data['poi_id']!, _poiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_poiIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('relevance')) {
      context.handle(
        _relevanceMeta,
        relevance.isAcceptableOrUnknown(data['relevance']!, _relevanceMeta),
      );
    }
    if (data.containsKey('recommendations')) {
      context.handle(
        _recommendationsMeta,
        recommendations.isAcceptableOrUnknown(
          data['recommendations']!,
          _recommendationsMeta,
        ),
      );
    }
    if (data.containsKey('visit_info')) {
      context.handle(
        _visitInfoMeta,
        visitInfo.isAcceptableOrUnknown(data['visit_info']!, _visitInfoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, poiId, language};
  @override
  PoiTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoiTranslation(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      poiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poi_id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      relevance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relevance'],
      ),
      recommendations: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recommendations'],
      ),
      visitInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_info'],
      ),
    );
  }

  @override
  PoiTranslations createAlias(String alias) {
    return PoiTranslations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, poi_id, language)',
    'FOREIGN KEY(package_id, poi_id)REFERENCES pois(package_id, id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PoiTranslation extends DataClass implements Insertable<PoiTranslation> {
  final String packageId;
  final String poiId;
  final String language;
  final String name;
  final String description;
  final String? relevance;
  final String? recommendations;
  final String? visitInfo;
  const PoiTranslation({
    required this.packageId,
    required this.poiId,
    required this.language,
    required this.name,
    required this.description,
    this.relevance,
    this.recommendations,
    this.visitInfo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['poi_id'] = Variable<String>(poiId);
    map['language'] = Variable<String>(language);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || relevance != null) {
      map['relevance'] = Variable<String>(relevance);
    }
    if (!nullToAbsent || recommendations != null) {
      map['recommendations'] = Variable<String>(recommendations);
    }
    if (!nullToAbsent || visitInfo != null) {
      map['visit_info'] = Variable<String>(visitInfo);
    }
    return map;
  }

  PoiTranslationsCompanion toCompanion(bool nullToAbsent) {
    return PoiTranslationsCompanion(
      packageId: Value(packageId),
      poiId: Value(poiId),
      language: Value(language),
      name: Value(name),
      description: Value(description),
      relevance: relevance == null && nullToAbsent
          ? const Value.absent()
          : Value(relevance),
      recommendations: recommendations == null && nullToAbsent
          ? const Value.absent()
          : Value(recommendations),
      visitInfo: visitInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(visitInfo),
    );
  }

  factory PoiTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoiTranslation(
      packageId: serializer.fromJson<String>(json['package_id']),
      poiId: serializer.fromJson<String>(json['poi_id']),
      language: serializer.fromJson<String>(json['language']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      relevance: serializer.fromJson<String?>(json['relevance']),
      recommendations: serializer.fromJson<String?>(json['recommendations']),
      visitInfo: serializer.fromJson<String?>(json['visit_info']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'poi_id': serializer.toJson<String>(poiId),
      'language': serializer.toJson<String>(language),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'relevance': serializer.toJson<String?>(relevance),
      'recommendations': serializer.toJson<String?>(recommendations),
      'visit_info': serializer.toJson<String?>(visitInfo),
    };
  }

  PoiTranslation copyWith({
    String? packageId,
    String? poiId,
    String? language,
    String? name,
    String? description,
    Value<String?> relevance = const Value.absent(),
    Value<String?> recommendations = const Value.absent(),
    Value<String?> visitInfo = const Value.absent(),
  }) => PoiTranslation(
    packageId: packageId ?? this.packageId,
    poiId: poiId ?? this.poiId,
    language: language ?? this.language,
    name: name ?? this.name,
    description: description ?? this.description,
    relevance: relevance.present ? relevance.value : this.relevance,
    recommendations: recommendations.present
        ? recommendations.value
        : this.recommendations,
    visitInfo: visitInfo.present ? visitInfo.value : this.visitInfo,
  );
  PoiTranslation copyWithCompanion(PoiTranslationsCompanion data) {
    return PoiTranslation(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      poiId: data.poiId.present ? data.poiId.value : this.poiId,
      language: data.language.present ? data.language.value : this.language,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      relevance: data.relevance.present ? data.relevance.value : this.relevance,
      recommendations: data.recommendations.present
          ? data.recommendations.value
          : this.recommendations,
      visitInfo: data.visitInfo.present ? data.visitInfo.value : this.visitInfo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoiTranslation(')
          ..write('packageId: $packageId, ')
          ..write('poiId: $poiId, ')
          ..write('language: $language, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('relevance: $relevance, ')
          ..write('recommendations: $recommendations, ')
          ..write('visitInfo: $visitInfo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    poiId,
    language,
    name,
    description,
    relevance,
    recommendations,
    visitInfo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoiTranslation &&
          other.packageId == this.packageId &&
          other.poiId == this.poiId &&
          other.language == this.language &&
          other.name == this.name &&
          other.description == this.description &&
          other.relevance == this.relevance &&
          other.recommendations == this.recommendations &&
          other.visitInfo == this.visitInfo);
}

class PoiTranslationsCompanion extends UpdateCompanion<PoiTranslation> {
  final Value<String> packageId;
  final Value<String> poiId;
  final Value<String> language;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> relevance;
  final Value<String?> recommendations;
  final Value<String?> visitInfo;
  final Value<int> rowid;
  const PoiTranslationsCompanion({
    this.packageId = const Value.absent(),
    this.poiId = const Value.absent(),
    this.language = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.relevance = const Value.absent(),
    this.recommendations = const Value.absent(),
    this.visitInfo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoiTranslationsCompanion.insert({
    required String packageId,
    required String poiId,
    required String language,
    required String name,
    required String description,
    this.relevance = const Value.absent(),
    this.recommendations = const Value.absent(),
    this.visitInfo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       poiId = Value(poiId),
       language = Value(language),
       name = Value(name),
       description = Value(description);
  static Insertable<PoiTranslation> custom({
    Expression<String>? packageId,
    Expression<String>? poiId,
    Expression<String>? language,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? relevance,
    Expression<String>? recommendations,
    Expression<String>? visitInfo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (poiId != null) 'poi_id': poiId,
      if (language != null) 'language': language,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (relevance != null) 'relevance': relevance,
      if (recommendations != null) 'recommendations': recommendations,
      if (visitInfo != null) 'visit_info': visitInfo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoiTranslationsCompanion copyWith({
    Value<String>? packageId,
    Value<String>? poiId,
    Value<String>? language,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? relevance,
    Value<String?>? recommendations,
    Value<String?>? visitInfo,
    Value<int>? rowid,
  }) {
    return PoiTranslationsCompanion(
      packageId: packageId ?? this.packageId,
      poiId: poiId ?? this.poiId,
      language: language ?? this.language,
      name: name ?? this.name,
      description: description ?? this.description,
      relevance: relevance ?? this.relevance,
      recommendations: recommendations ?? this.recommendations,
      visitInfo: visitInfo ?? this.visitInfo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (poiId.present) {
      map['poi_id'] = Variable<String>(poiId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (relevance.present) {
      map['relevance'] = Variable<String>(relevance.value);
    }
    if (recommendations.present) {
      map['recommendations'] = Variable<String>(recommendations.value);
    }
    if (visitInfo.present) {
      map['visit_info'] = Variable<String>(visitInfo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoiTranslationsCompanion(')
          ..write('packageId: $packageId, ')
          ..write('poiId: $poiId, ')
          ..write('language: $language, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('relevance: $relevance, ')
          ..write('recommendations: $recommendations, ')
          ..write('visitInfo: $visitInfo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Systems extends Table with TableInfo<Systems, System> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Systems(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(slug) > 0 AND slug NOT GLOB \'*[^a-z0-9-]*\' AND slug NOT GLOB \'-*\' AND slug NOT GLOB \'*-\' AND slug NOT GLOB \'*--*\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  late final GeneratedColumn<int> phase = GeneratedColumn<int>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(phase) = \'integer\' AND phase BETWEEN 1 AND 32767)',
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  late final GeneratedColumn<int> active = GeneratedColumn<int>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (active = 1)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    id,
    slug,
    name,
    phase,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'systems';
  @override
  VerificationContext validateIntegrity(
    Insertable<System> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    } else if (isInserting) {
      context.missing(_activeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId},
    {packageId, id, slug},
  ];
  @override
  System map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return System(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}phase'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  Systems createAlias(String alias) {
    return Systems(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'UNIQUE(package_id)',
    'UNIQUE(package_id, id, slug)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class System extends DataClass implements Insertable<System> {
  final String packageId;
  final String id;
  final String slug;
  final String name;
  final int phase;
  final int active;
  const System({
    required this.packageId,
    required this.id,
    required this.slug,
    required this.name,
    required this.phase,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    map['phase'] = Variable<int>(phase);
    map['active'] = Variable<int>(active);
    return map;
  }

  SystemsCompanion toCompanion(bool nullToAbsent) {
    return SystemsCompanion(
      packageId: Value(packageId),
      id: Value(id),
      slug: Value(slug),
      name: Value(name),
      phase: Value(phase),
      active: Value(active),
    );
  }

  factory System.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return System(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      phase: serializer.fromJson<int>(json['phase']),
      active: serializer.fromJson<int>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'phase': serializer.toJson<int>(phase),
      'active': serializer.toJson<int>(active),
    };
  }

  System copyWith({
    String? packageId,
    String? id,
    String? slug,
    String? name,
    int? phase,
    int? active,
  }) => System(
    packageId: packageId ?? this.packageId,
    id: id ?? this.id,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    phase: phase ?? this.phase,
    active: active ?? this.active,
  );
  System copyWithCompanion(SystemsCompanion data) {
    return System(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      phase: data.phase.present ? data.phase.value : this.phase,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('System(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('phase: $phase, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(packageId, id, slug, name, phase, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is System &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.phase == this.phase &&
          other.active == this.active);
}

class SystemsCompanion extends UpdateCompanion<System> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String> slug;
  final Value<String> name;
  final Value<int> phase;
  final Value<int> active;
  final Value<int> rowid;
  const SystemsCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.phase = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SystemsCompanion.insert({
    required String packageId,
    required String id,
    required String slug,
    required String name,
    required int phase,
    required int active,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       slug = Value(slug),
       name = Value(name),
       phase = Value(phase),
       active = Value(active);
  static Insertable<System> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<int>? phase,
    Expression<int>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (phase != null) 'phase': phase,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SystemsCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String>? slug,
    Value<String>? name,
    Value<int>? phase,
    Value<int>? active,
    Value<int>? rowid,
  }) {
    return SystemsCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      phase: phase ?? this.phase,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phase.present) {
      map['phase'] = Variable<int>(phase.value);
    }
    if (active.present) {
      map['active'] = Variable<int>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SystemsCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('phase: $phase, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Sections extends Table with TableInfo<Sections, Section> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sections(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) = 36 AND id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
  );
  static const VerificationMeta _systemIdMeta = const VerificationMeta(
    'systemId',
  );
  late final GeneratedColumn<String> systemId = GeneratedColumn<String>(
    'system_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _systemSlugMeta = const VerificationMeta(
    'systemSlug',
  );
  late final GeneratedColumn<String> systemSlug = GeneratedColumn<String>(
    'system_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(code)) > 0)',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _publicationMeta = const VerificationMeta(
    'publication',
  );
  late final GeneratedColumn<String> publication = GeneratedColumn<String>(
    'publication',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (publication = \'publicado\')',
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(operation)) > 0)',
  );
  static const VerificationMeta _geometryJsonMeta = const VerificationMeta(
    'geometryJson',
  );
  late final GeneratedColumn<String> geometryJson = GeneratedColumn<String>(
    'geometry_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(geometry_json)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    id,
    systemId,
    systemSlug,
    code,
    name,
    publication,
    operation,
    geometryJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Section> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('system_id')) {
      context.handle(
        _systemIdMeta,
        systemId.isAcceptableOrUnknown(data['system_id']!, _systemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_systemIdMeta);
    }
    if (data.containsKey('system_slug')) {
      context.handle(
        _systemSlugMeta,
        systemSlug.isAcceptableOrUnknown(data['system_slug']!, _systemSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_systemSlugMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('publication')) {
      context.handle(
        _publicationMeta,
        publication.isAcceptableOrUnknown(
          data['publication']!,
          _publicationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicationMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('geometry_json')) {
      context.handle(
        _geometryJsonMeta,
        geometryJson.isAcceptableOrUnknown(
          data['geometry_json']!,
          _geometryJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_geometryJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, systemId, code},
  ];
  @override
  Section map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Section(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      systemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_id'],
      )!,
      systemSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_slug'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      publication: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publication'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      geometryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geometry_json'],
      )!,
    );
  }

  @override
  Sections createAlias(String alias) {
    return Sections(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, id)',
    'UNIQUE(package_id, system_id, code)',
    'FOREIGN KEY(package_id, system_id, system_slug)REFERENCES systems(package_id, id, slug)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Section extends DataClass implements Insertable<Section> {
  final String packageId;
  final String id;
  final String systemId;
  final String systemSlug;
  final String code;
  final String name;
  final String publication;
  final String operation;
  final String geometryJson;
  const Section({
    required this.packageId,
    required this.id,
    required this.systemId,
    required this.systemSlug,
    required this.code,
    required this.name,
    required this.publication,
    required this.operation,
    required this.geometryJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['id'] = Variable<String>(id);
    map['system_id'] = Variable<String>(systemId);
    map['system_slug'] = Variable<String>(systemSlug);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['publication'] = Variable<String>(publication);
    map['operation'] = Variable<String>(operation);
    map['geometry_json'] = Variable<String>(geometryJson);
    return map;
  }

  SectionsCompanion toCompanion(bool nullToAbsent) {
    return SectionsCompanion(
      packageId: Value(packageId),
      id: Value(id),
      systemId: Value(systemId),
      systemSlug: Value(systemSlug),
      code: Value(code),
      name: Value(name),
      publication: Value(publication),
      operation: Value(operation),
      geometryJson: Value(geometryJson),
    );
  }

  factory Section.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Section(
      packageId: serializer.fromJson<String>(json['package_id']),
      id: serializer.fromJson<String>(json['id']),
      systemId: serializer.fromJson<String>(json['system_id']),
      systemSlug: serializer.fromJson<String>(json['system_slug']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      publication: serializer.fromJson<String>(json['publication']),
      operation: serializer.fromJson<String>(json['operation']),
      geometryJson: serializer.fromJson<String>(json['geometry_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'id': serializer.toJson<String>(id),
      'system_id': serializer.toJson<String>(systemId),
      'system_slug': serializer.toJson<String>(systemSlug),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'publication': serializer.toJson<String>(publication),
      'operation': serializer.toJson<String>(operation),
      'geometry_json': serializer.toJson<String>(geometryJson),
    };
  }

  Section copyWith({
    String? packageId,
    String? id,
    String? systemId,
    String? systemSlug,
    String? code,
    String? name,
    String? publication,
    String? operation,
    String? geometryJson,
  }) => Section(
    packageId: packageId ?? this.packageId,
    id: id ?? this.id,
    systemId: systemId ?? this.systemId,
    systemSlug: systemSlug ?? this.systemSlug,
    code: code ?? this.code,
    name: name ?? this.name,
    publication: publication ?? this.publication,
    operation: operation ?? this.operation,
    geometryJson: geometryJson ?? this.geometryJson,
  );
  Section copyWithCompanion(SectionsCompanion data) {
    return Section(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      id: data.id.present ? data.id.value : this.id,
      systemId: data.systemId.present ? data.systemId.value : this.systemId,
      systemSlug: data.systemSlug.present
          ? data.systemSlug.value
          : this.systemSlug,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      publication: data.publication.present
          ? data.publication.value
          : this.publication,
      operation: data.operation.present ? data.operation.value : this.operation,
      geometryJson: data.geometryJson.present
          ? data.geometryJson.value
          : this.geometryJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Section(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('systemId: $systemId, ')
          ..write('systemSlug: $systemSlug, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('publication: $publication, ')
          ..write('operation: $operation, ')
          ..write('geometryJson: $geometryJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    id,
    systemId,
    systemSlug,
    code,
    name,
    publication,
    operation,
    geometryJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Section &&
          other.packageId == this.packageId &&
          other.id == this.id &&
          other.systemId == this.systemId &&
          other.systemSlug == this.systemSlug &&
          other.code == this.code &&
          other.name == this.name &&
          other.publication == this.publication &&
          other.operation == this.operation &&
          other.geometryJson == this.geometryJson);
}

class SectionsCompanion extends UpdateCompanion<Section> {
  final Value<String> packageId;
  final Value<String> id;
  final Value<String> systemId;
  final Value<String> systemSlug;
  final Value<String> code;
  final Value<String> name;
  final Value<String> publication;
  final Value<String> operation;
  final Value<String> geometryJson;
  final Value<int> rowid;
  const SectionsCompanion({
    this.packageId = const Value.absent(),
    this.id = const Value.absent(),
    this.systemId = const Value.absent(),
    this.systemSlug = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.publication = const Value.absent(),
    this.operation = const Value.absent(),
    this.geometryJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SectionsCompanion.insert({
    required String packageId,
    required String id,
    required String systemId,
    required String systemSlug,
    required String code,
    required String name,
    required String publication,
    required String operation,
    required String geometryJson,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       id = Value(id),
       systemId = Value(systemId),
       systemSlug = Value(systemSlug),
       code = Value(code),
       name = Value(name),
       publication = Value(publication),
       operation = Value(operation),
       geometryJson = Value(geometryJson);
  static Insertable<Section> custom({
    Expression<String>? packageId,
    Expression<String>? id,
    Expression<String>? systemId,
    Expression<String>? systemSlug,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? publication,
    Expression<String>? operation,
    Expression<String>? geometryJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (id != null) 'id': id,
      if (systemId != null) 'system_id': systemId,
      if (systemSlug != null) 'system_slug': systemSlug,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (publication != null) 'publication': publication,
      if (operation != null) 'operation': operation,
      if (geometryJson != null) 'geometry_json': geometryJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SectionsCompanion copyWith({
    Value<String>? packageId,
    Value<String>? id,
    Value<String>? systemId,
    Value<String>? systemSlug,
    Value<String>? code,
    Value<String>? name,
    Value<String>? publication,
    Value<String>? operation,
    Value<String>? geometryJson,
    Value<int>? rowid,
  }) {
    return SectionsCompanion(
      packageId: packageId ?? this.packageId,
      id: id ?? this.id,
      systemId: systemId ?? this.systemId,
      systemSlug: systemSlug ?? this.systemSlug,
      code: code ?? this.code,
      name: name ?? this.name,
      publication: publication ?? this.publication,
      operation: operation ?? this.operation,
      geometryJson: geometryJson ?? this.geometryJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (systemId.present) {
      map['system_id'] = Variable<String>(systemId.value);
    }
    if (systemSlug.present) {
      map['system_slug'] = Variable<String>(systemSlug.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (publication.present) {
      map['publication'] = Variable<String>(publication.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (geometryJson.present) {
      map['geometry_json'] = Variable<String>(geometryJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SectionsCompanion(')
          ..write('packageId: $packageId, ')
          ..write('id: $id, ')
          ..write('systemId: $systemId, ')
          ..write('systemSlug: $systemSlug, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('publication: $publication, ')
          ..write('operation: $operation, ')
          ..write('geometryJson: $geometryJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SectionStations extends Table
    with TableInfo<SectionStations, SectionStation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SectionStations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES catalog_packages(package_id)',
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _editorialOrderMeta = const VerificationMeta(
    'editorialOrder',
  );
  late final GeneratedColumn<int> editorialOrder = GeneratedColumn<int>(
    'editorial_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(editorial_order) = \'integer\' AND editorial_order BETWEEN 1 AND 2147483647)',
  );
  static const VerificationMeta _relationMeta = const VerificationMeta(
    'relation',
  );
  late final GeneratedColumn<String> relation = GeneratedColumn<String>(
    'relation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (relation IN (\'ubicacion_cartografica\', \'extremo_corredor\'))',
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta(
    'verification',
  );
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (verification = \'verificado\')',
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageId,
    sectionId,
    stationId,
    editorialOrder,
    relation,
    verification,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'section_stations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SectionStation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('editorial_order')) {
      context.handle(
        _editorialOrderMeta,
        editorialOrder.isAcceptableOrUnknown(
          data['editorial_order']!,
          _editorialOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_editorialOrderMeta);
    }
    if (data.containsKey('relation')) {
      context.handle(
        _relationMeta,
        relation.isAcceptableOrUnknown(data['relation']!, _relationMeta),
      );
    } else if (isInserting) {
      context.missing(_relationMeta);
    }
    if (data.containsKey('verification')) {
      context.handle(
        _verificationMeta,
        verification.isAcceptableOrUnknown(
          data['verification']!,
          _verificationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageId, sectionId, stationId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageId, sectionId, editorialOrder},
  ];
  @override
  SectionStation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SectionStation(
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      )!,
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      editorialOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}editorial_order'],
      )!,
      relation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relation'],
      )!,
      verification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification'],
      )!,
    );
  }

  @override
  SectionStations createAlias(String alias) {
    return SectionStations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(package_id, section_id, station_id)',
    'UNIQUE(package_id, section_id, editorial_order)',
    'FOREIGN KEY(package_id, section_id)REFERENCES sections(package_id, id)',
    'FOREIGN KEY(package_id, station_id)REFERENCES stations(package_id, id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SectionStation extends DataClass implements Insertable<SectionStation> {
  final String packageId;
  final String sectionId;
  final String stationId;
  final int editorialOrder;
  final String relation;
  final String verification;
  const SectionStation({
    required this.packageId,
    required this.sectionId,
    required this.stationId,
    required this.editorialOrder,
    required this.relation,
    required this.verification,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_id'] = Variable<String>(packageId);
    map['section_id'] = Variable<String>(sectionId);
    map['station_id'] = Variable<String>(stationId);
    map['editorial_order'] = Variable<int>(editorialOrder);
    map['relation'] = Variable<String>(relation);
    map['verification'] = Variable<String>(verification);
    return map;
  }

  SectionStationsCompanion toCompanion(bool nullToAbsent) {
    return SectionStationsCompanion(
      packageId: Value(packageId),
      sectionId: Value(sectionId),
      stationId: Value(stationId),
      editorialOrder: Value(editorialOrder),
      relation: Value(relation),
      verification: Value(verification),
    );
  }

  factory SectionStation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SectionStation(
      packageId: serializer.fromJson<String>(json['package_id']),
      sectionId: serializer.fromJson<String>(json['section_id']),
      stationId: serializer.fromJson<String>(json['station_id']),
      editorialOrder: serializer.fromJson<int>(json['editorial_order']),
      relation: serializer.fromJson<String>(json['relation']),
      verification: serializer.fromJson<String>(json['verification']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'package_id': serializer.toJson<String>(packageId),
      'section_id': serializer.toJson<String>(sectionId),
      'station_id': serializer.toJson<String>(stationId),
      'editorial_order': serializer.toJson<int>(editorialOrder),
      'relation': serializer.toJson<String>(relation),
      'verification': serializer.toJson<String>(verification),
    };
  }

  SectionStation copyWith({
    String? packageId,
    String? sectionId,
    String? stationId,
    int? editorialOrder,
    String? relation,
    String? verification,
  }) => SectionStation(
    packageId: packageId ?? this.packageId,
    sectionId: sectionId ?? this.sectionId,
    stationId: stationId ?? this.stationId,
    editorialOrder: editorialOrder ?? this.editorialOrder,
    relation: relation ?? this.relation,
    verification: verification ?? this.verification,
  );
  SectionStation copyWithCompanion(SectionStationsCompanion data) {
    return SectionStation(
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      editorialOrder: data.editorialOrder.present
          ? data.editorialOrder.value
          : this.editorialOrder,
      relation: data.relation.present ? data.relation.value : this.relation,
      verification: data.verification.present
          ? data.verification.value
          : this.verification,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SectionStation(')
          ..write('packageId: $packageId, ')
          ..write('sectionId: $sectionId, ')
          ..write('stationId: $stationId, ')
          ..write('editorialOrder: $editorialOrder, ')
          ..write('relation: $relation, ')
          ..write('verification: $verification')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageId,
    sectionId,
    stationId,
    editorialOrder,
    relation,
    verification,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SectionStation &&
          other.packageId == this.packageId &&
          other.sectionId == this.sectionId &&
          other.stationId == this.stationId &&
          other.editorialOrder == this.editorialOrder &&
          other.relation == this.relation &&
          other.verification == this.verification);
}

class SectionStationsCompanion extends UpdateCompanion<SectionStation> {
  final Value<String> packageId;
  final Value<String> sectionId;
  final Value<String> stationId;
  final Value<int> editorialOrder;
  final Value<String> relation;
  final Value<String> verification;
  final Value<int> rowid;
  const SectionStationsCompanion({
    this.packageId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.stationId = const Value.absent(),
    this.editorialOrder = const Value.absent(),
    this.relation = const Value.absent(),
    this.verification = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SectionStationsCompanion.insert({
    required String packageId,
    required String sectionId,
    required String stationId,
    required int editorialOrder,
    required String relation,
    required String verification,
    this.rowid = const Value.absent(),
  }) : packageId = Value(packageId),
       sectionId = Value(sectionId),
       stationId = Value(stationId),
       editorialOrder = Value(editorialOrder),
       relation = Value(relation),
       verification = Value(verification);
  static Insertable<SectionStation> custom({
    Expression<String>? packageId,
    Expression<String>? sectionId,
    Expression<String>? stationId,
    Expression<int>? editorialOrder,
    Expression<String>? relation,
    Expression<String>? verification,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageId != null) 'package_id': packageId,
      if (sectionId != null) 'section_id': sectionId,
      if (stationId != null) 'station_id': stationId,
      if (editorialOrder != null) 'editorial_order': editorialOrder,
      if (relation != null) 'relation': relation,
      if (verification != null) 'verification': verification,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SectionStationsCompanion copyWith({
    Value<String>? packageId,
    Value<String>? sectionId,
    Value<String>? stationId,
    Value<int>? editorialOrder,
    Value<String>? relation,
    Value<String>? verification,
    Value<int>? rowid,
  }) {
    return SectionStationsCompanion(
      packageId: packageId ?? this.packageId,
      sectionId: sectionId ?? this.sectionId,
      stationId: stationId ?? this.stationId,
      editorialOrder: editorialOrder ?? this.editorialOrder,
      relation: relation ?? this.relation,
      verification: verification ?? this.verification,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (editorialOrder.present) {
      map['editorial_order'] = Variable<int>(editorialOrder.value);
    }
    if (relation.present) {
      map['relation'] = Variable<String>(relation.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SectionStationsCompanion(')
          ..write('packageId: $packageId, ')
          ..write('sectionId: $sectionId, ')
          ..write('stationId: $stationId, ')
          ..write('editorialOrder: $editorialOrder, ')
          ..write('relation: $relation, ')
          ..write('verification: $verification, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CatalogHeads extends Table with TableInfo<CatalogHeads, CatalogHead> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CatalogHeads(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeKeyMeta = const VerificationMeta(
    'scopeKey',
  );
  late final GeneratedColumn<String> scopeKey = GeneratedColumn<String>(
    'scope_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY REFERENCES catalog_scopes(scope_key)',
  );
  static const VerificationMeta _activePackageIdMeta = const VerificationMeta(
    'activePackageId',
  );
  late final GeneratedColumn<String> activePackageId = GeneratedColumn<String>(
    'active_package_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _previousPackageIdMeta = const VerificationMeta(
    'previousPackageId',
  );
  late final GeneratedColumn<String> previousPackageId =
      GeneratedColumn<String>(
        'previous_package_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _highestActivatedVersionMeta =
      const VerificationMeta('highestActivatedVersion');
  late final GeneratedColumn<String> highestActivatedVersion =
      GeneratedColumn<String>(
        'highest_activated_version',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (length(highest_activated_version) BETWEEN 1 AND 19 AND highest_activated_version NOT GLOB \'*[^0-9]*\' AND substr(highest_activated_version, 1, 1) BETWEEN \'1\' AND \'9\' AND(length(highest_activated_version) < 19 OR highest_activated_version <= \'9223372036854775807\'))',
      );
  static const VerificationMeta _highestActivatedPackageIdMeta =
      const VerificationMeta('highestActivatedPackageId');
  late final GeneratedColumn<String> highestActivatedPackageId =
      GeneratedColumn<String>(
        'highest_activated_package_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (length(highest_activated_package_id) = 36 AND highest_activated_package_id GLOB \'[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]\')',
      );
  static const VerificationMeta _highestActivatedSha256Meta =
      const VerificationMeta('highestActivatedSha256');
  late final GeneratedColumn<String> highestActivatedSha256 =
      GeneratedColumn<String>(
        'highest_activated_sha256',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (length(highest_activated_sha256) = 64 AND highest_activated_sha256 NOT GLOB \'*[^0-9a-f]*\')',
      );
  static const VerificationMeta _lastInventoryCheckAtMeta =
      const VerificationMeta('lastInventoryCheckAt');
  late final GeneratedColumn<String> lastInventoryCheckAt =
      GeneratedColumn<String>(
        'last_inventory_check_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _inventoryStateMeta = const VerificationMeta(
    'inventoryState',
  );
  late final GeneratedColumn<String> inventoryState = GeneratedColumn<String>(
    'inventory_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'unknown\' CHECK (inventory_state IN (\'unknown\', \'listed\', \'not_listed\'))',
    defaultValue: const CustomExpression('\'unknown\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    scopeKey,
    activePackageId,
    previousPackageId,
    highestActivatedVersion,
    highestActivatedPackageId,
    highestActivatedSha256,
    lastInventoryCheckAt,
    inventoryState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_heads';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogHead> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope_key')) {
      context.handle(
        _scopeKeyMeta,
        scopeKey.isAcceptableOrUnknown(data['scope_key']!, _scopeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeKeyMeta);
    }
    if (data.containsKey('active_package_id')) {
      context.handle(
        _activePackageIdMeta,
        activePackageId.isAcceptableOrUnknown(
          data['active_package_id']!,
          _activePackageIdMeta,
        ),
      );
    }
    if (data.containsKey('previous_package_id')) {
      context.handle(
        _previousPackageIdMeta,
        previousPackageId.isAcceptableOrUnknown(
          data['previous_package_id']!,
          _previousPackageIdMeta,
        ),
      );
    }
    if (data.containsKey('highest_activated_version')) {
      context.handle(
        _highestActivatedVersionMeta,
        highestActivatedVersion.isAcceptableOrUnknown(
          data['highest_activated_version']!,
          _highestActivatedVersionMeta,
        ),
      );
    }
    if (data.containsKey('highest_activated_package_id')) {
      context.handle(
        _highestActivatedPackageIdMeta,
        highestActivatedPackageId.isAcceptableOrUnknown(
          data['highest_activated_package_id']!,
          _highestActivatedPackageIdMeta,
        ),
      );
    }
    if (data.containsKey('highest_activated_sha256')) {
      context.handle(
        _highestActivatedSha256Meta,
        highestActivatedSha256.isAcceptableOrUnknown(
          data['highest_activated_sha256']!,
          _highestActivatedSha256Meta,
        ),
      );
    }
    if (data.containsKey('last_inventory_check_at')) {
      context.handle(
        _lastInventoryCheckAtMeta,
        lastInventoryCheckAt.isAcceptableOrUnknown(
          data['last_inventory_check_at']!,
          _lastInventoryCheckAtMeta,
        ),
      );
    }
    if (data.containsKey('inventory_state')) {
      context.handle(
        _inventoryStateMeta,
        inventoryState.isAcceptableOrUnknown(
          data['inventory_state']!,
          _inventoryStateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scopeKey};
  @override
  CatalogHead map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogHead(
      scopeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_key'],
      )!,
      activePackageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_package_id'],
      ),
      previousPackageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_package_id'],
      ),
      highestActivatedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}highest_activated_version'],
      ),
      highestActivatedPackageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}highest_activated_package_id'],
      ),
      highestActivatedSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}highest_activated_sha256'],
      ),
      lastInventoryCheckAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_inventory_check_at'],
      ),
      inventoryState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_state'],
      )!,
    );
  }

  @override
  CatalogHeads createAlias(String alias) {
    return CatalogHeads(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(scope_key, active_package_id)REFERENCES catalog_packages(scope_key, package_id)',
    'FOREIGN KEY(scope_key, previous_package_id)REFERENCES catalog_packages(scope_key, package_id)',
    'CHECK(active_package_id IS NULL OR previous_package_id IS NULL OR active_package_id <> previous_package_id)',
    'CHECK((highest_activated_version IS NULL AND highest_activated_package_id IS NULL AND highest_activated_sha256 IS NULL)OR(highest_activated_version IS NOT NULL AND highest_activated_package_id IS NOT NULL AND highest_activated_sha256 IS NOT NULL))',
    'CHECK((active_package_id IS NULL AND previous_package_id IS NULL)OR highest_activated_version IS NOT NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CatalogHead extends DataClass implements Insertable<CatalogHead> {
  final String scopeKey;
  final String? activePackageId;
  final String? previousPackageId;
  final String? highestActivatedVersion;
  final String? highestActivatedPackageId;
  final String? highestActivatedSha256;
  final String? lastInventoryCheckAt;
  final String inventoryState;
  const CatalogHead({
    required this.scopeKey,
    this.activePackageId,
    this.previousPackageId,
    this.highestActivatedVersion,
    this.highestActivatedPackageId,
    this.highestActivatedSha256,
    this.lastInventoryCheckAt,
    required this.inventoryState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope_key'] = Variable<String>(scopeKey);
    if (!nullToAbsent || activePackageId != null) {
      map['active_package_id'] = Variable<String>(activePackageId);
    }
    if (!nullToAbsent || previousPackageId != null) {
      map['previous_package_id'] = Variable<String>(previousPackageId);
    }
    if (!nullToAbsent || highestActivatedVersion != null) {
      map['highest_activated_version'] = Variable<String>(
        highestActivatedVersion,
      );
    }
    if (!nullToAbsent || highestActivatedPackageId != null) {
      map['highest_activated_package_id'] = Variable<String>(
        highestActivatedPackageId,
      );
    }
    if (!nullToAbsent || highestActivatedSha256 != null) {
      map['highest_activated_sha256'] = Variable<String>(
        highestActivatedSha256,
      );
    }
    if (!nullToAbsent || lastInventoryCheckAt != null) {
      map['last_inventory_check_at'] = Variable<String>(lastInventoryCheckAt);
    }
    map['inventory_state'] = Variable<String>(inventoryState);
    return map;
  }

  CatalogHeadsCompanion toCompanion(bool nullToAbsent) {
    return CatalogHeadsCompanion(
      scopeKey: Value(scopeKey),
      activePackageId: activePackageId == null && nullToAbsent
          ? const Value.absent()
          : Value(activePackageId),
      previousPackageId: previousPackageId == null && nullToAbsent
          ? const Value.absent()
          : Value(previousPackageId),
      highestActivatedVersion: highestActivatedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(highestActivatedVersion),
      highestActivatedPackageId:
          highestActivatedPackageId == null && nullToAbsent
          ? const Value.absent()
          : Value(highestActivatedPackageId),
      highestActivatedSha256: highestActivatedSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(highestActivatedSha256),
      lastInventoryCheckAt: lastInventoryCheckAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastInventoryCheckAt),
      inventoryState: Value(inventoryState),
    );
  }

  factory CatalogHead.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogHead(
      scopeKey: serializer.fromJson<String>(json['scope_key']),
      activePackageId: serializer.fromJson<String?>(json['active_package_id']),
      previousPackageId: serializer.fromJson<String?>(
        json['previous_package_id'],
      ),
      highestActivatedVersion: serializer.fromJson<String?>(
        json['highest_activated_version'],
      ),
      highestActivatedPackageId: serializer.fromJson<String?>(
        json['highest_activated_package_id'],
      ),
      highestActivatedSha256: serializer.fromJson<String?>(
        json['highest_activated_sha256'],
      ),
      lastInventoryCheckAt: serializer.fromJson<String?>(
        json['last_inventory_check_at'],
      ),
      inventoryState: serializer.fromJson<String>(json['inventory_state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scope_key': serializer.toJson<String>(scopeKey),
      'active_package_id': serializer.toJson<String?>(activePackageId),
      'previous_package_id': serializer.toJson<String?>(previousPackageId),
      'highest_activated_version': serializer.toJson<String?>(
        highestActivatedVersion,
      ),
      'highest_activated_package_id': serializer.toJson<String?>(
        highestActivatedPackageId,
      ),
      'highest_activated_sha256': serializer.toJson<String?>(
        highestActivatedSha256,
      ),
      'last_inventory_check_at': serializer.toJson<String?>(
        lastInventoryCheckAt,
      ),
      'inventory_state': serializer.toJson<String>(inventoryState),
    };
  }

  CatalogHead copyWith({
    String? scopeKey,
    Value<String?> activePackageId = const Value.absent(),
    Value<String?> previousPackageId = const Value.absent(),
    Value<String?> highestActivatedVersion = const Value.absent(),
    Value<String?> highestActivatedPackageId = const Value.absent(),
    Value<String?> highestActivatedSha256 = const Value.absent(),
    Value<String?> lastInventoryCheckAt = const Value.absent(),
    String? inventoryState,
  }) => CatalogHead(
    scopeKey: scopeKey ?? this.scopeKey,
    activePackageId: activePackageId.present
        ? activePackageId.value
        : this.activePackageId,
    previousPackageId: previousPackageId.present
        ? previousPackageId.value
        : this.previousPackageId,
    highestActivatedVersion: highestActivatedVersion.present
        ? highestActivatedVersion.value
        : this.highestActivatedVersion,
    highestActivatedPackageId: highestActivatedPackageId.present
        ? highestActivatedPackageId.value
        : this.highestActivatedPackageId,
    highestActivatedSha256: highestActivatedSha256.present
        ? highestActivatedSha256.value
        : this.highestActivatedSha256,
    lastInventoryCheckAt: lastInventoryCheckAt.present
        ? lastInventoryCheckAt.value
        : this.lastInventoryCheckAt,
    inventoryState: inventoryState ?? this.inventoryState,
  );
  CatalogHead copyWithCompanion(CatalogHeadsCompanion data) {
    return CatalogHead(
      scopeKey: data.scopeKey.present ? data.scopeKey.value : this.scopeKey,
      activePackageId: data.activePackageId.present
          ? data.activePackageId.value
          : this.activePackageId,
      previousPackageId: data.previousPackageId.present
          ? data.previousPackageId.value
          : this.previousPackageId,
      highestActivatedVersion: data.highestActivatedVersion.present
          ? data.highestActivatedVersion.value
          : this.highestActivatedVersion,
      highestActivatedPackageId: data.highestActivatedPackageId.present
          ? data.highestActivatedPackageId.value
          : this.highestActivatedPackageId,
      highestActivatedSha256: data.highestActivatedSha256.present
          ? data.highestActivatedSha256.value
          : this.highestActivatedSha256,
      lastInventoryCheckAt: data.lastInventoryCheckAt.present
          ? data.lastInventoryCheckAt.value
          : this.lastInventoryCheckAt,
      inventoryState: data.inventoryState.present
          ? data.inventoryState.value
          : this.inventoryState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogHead(')
          ..write('scopeKey: $scopeKey, ')
          ..write('activePackageId: $activePackageId, ')
          ..write('previousPackageId: $previousPackageId, ')
          ..write('highestActivatedVersion: $highestActivatedVersion, ')
          ..write('highestActivatedPackageId: $highestActivatedPackageId, ')
          ..write('highestActivatedSha256: $highestActivatedSha256, ')
          ..write('lastInventoryCheckAt: $lastInventoryCheckAt, ')
          ..write('inventoryState: $inventoryState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    scopeKey,
    activePackageId,
    previousPackageId,
    highestActivatedVersion,
    highestActivatedPackageId,
    highestActivatedSha256,
    lastInventoryCheckAt,
    inventoryState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogHead &&
          other.scopeKey == this.scopeKey &&
          other.activePackageId == this.activePackageId &&
          other.previousPackageId == this.previousPackageId &&
          other.highestActivatedVersion == this.highestActivatedVersion &&
          other.highestActivatedPackageId == this.highestActivatedPackageId &&
          other.highestActivatedSha256 == this.highestActivatedSha256 &&
          other.lastInventoryCheckAt == this.lastInventoryCheckAt &&
          other.inventoryState == this.inventoryState);
}

class CatalogHeadsCompanion extends UpdateCompanion<CatalogHead> {
  final Value<String> scopeKey;
  final Value<String?> activePackageId;
  final Value<String?> previousPackageId;
  final Value<String?> highestActivatedVersion;
  final Value<String?> highestActivatedPackageId;
  final Value<String?> highestActivatedSha256;
  final Value<String?> lastInventoryCheckAt;
  final Value<String> inventoryState;
  final Value<int> rowid;
  const CatalogHeadsCompanion({
    this.scopeKey = const Value.absent(),
    this.activePackageId = const Value.absent(),
    this.previousPackageId = const Value.absent(),
    this.highestActivatedVersion = const Value.absent(),
    this.highestActivatedPackageId = const Value.absent(),
    this.highestActivatedSha256 = const Value.absent(),
    this.lastInventoryCheckAt = const Value.absent(),
    this.inventoryState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogHeadsCompanion.insert({
    required String scopeKey,
    this.activePackageId = const Value.absent(),
    this.previousPackageId = const Value.absent(),
    this.highestActivatedVersion = const Value.absent(),
    this.highestActivatedPackageId = const Value.absent(),
    this.highestActivatedSha256 = const Value.absent(),
    this.lastInventoryCheckAt = const Value.absent(),
    this.inventoryState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : scopeKey = Value(scopeKey);
  static Insertable<CatalogHead> custom({
    Expression<String>? scopeKey,
    Expression<String>? activePackageId,
    Expression<String>? previousPackageId,
    Expression<String>? highestActivatedVersion,
    Expression<String>? highestActivatedPackageId,
    Expression<String>? highestActivatedSha256,
    Expression<String>? lastInventoryCheckAt,
    Expression<String>? inventoryState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scopeKey != null) 'scope_key': scopeKey,
      if (activePackageId != null) 'active_package_id': activePackageId,
      if (previousPackageId != null) 'previous_package_id': previousPackageId,
      if (highestActivatedVersion != null)
        'highest_activated_version': highestActivatedVersion,
      if (highestActivatedPackageId != null)
        'highest_activated_package_id': highestActivatedPackageId,
      if (highestActivatedSha256 != null)
        'highest_activated_sha256': highestActivatedSha256,
      if (lastInventoryCheckAt != null)
        'last_inventory_check_at': lastInventoryCheckAt,
      if (inventoryState != null) 'inventory_state': inventoryState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogHeadsCompanion copyWith({
    Value<String>? scopeKey,
    Value<String?>? activePackageId,
    Value<String?>? previousPackageId,
    Value<String?>? highestActivatedVersion,
    Value<String?>? highestActivatedPackageId,
    Value<String?>? highestActivatedSha256,
    Value<String?>? lastInventoryCheckAt,
    Value<String>? inventoryState,
    Value<int>? rowid,
  }) {
    return CatalogHeadsCompanion(
      scopeKey: scopeKey ?? this.scopeKey,
      activePackageId: activePackageId ?? this.activePackageId,
      previousPackageId: previousPackageId ?? this.previousPackageId,
      highestActivatedVersion:
          highestActivatedVersion ?? this.highestActivatedVersion,
      highestActivatedPackageId:
          highestActivatedPackageId ?? this.highestActivatedPackageId,
      highestActivatedSha256:
          highestActivatedSha256 ?? this.highestActivatedSha256,
      lastInventoryCheckAt: lastInventoryCheckAt ?? this.lastInventoryCheckAt,
      inventoryState: inventoryState ?? this.inventoryState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scopeKey.present) {
      map['scope_key'] = Variable<String>(scopeKey.value);
    }
    if (activePackageId.present) {
      map['active_package_id'] = Variable<String>(activePackageId.value);
    }
    if (previousPackageId.present) {
      map['previous_package_id'] = Variable<String>(previousPackageId.value);
    }
    if (highestActivatedVersion.present) {
      map['highest_activated_version'] = Variable<String>(
        highestActivatedVersion.value,
      );
    }
    if (highestActivatedPackageId.present) {
      map['highest_activated_package_id'] = Variable<String>(
        highestActivatedPackageId.value,
      );
    }
    if (highestActivatedSha256.present) {
      map['highest_activated_sha256'] = Variable<String>(
        highestActivatedSha256.value,
      );
    }
    if (lastInventoryCheckAt.present) {
      map['last_inventory_check_at'] = Variable<String>(
        lastInventoryCheckAt.value,
      );
    }
    if (inventoryState.present) {
      map['inventory_state'] = Variable<String>(inventoryState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogHeadsCompanion(')
          ..write('scopeKey: $scopeKey, ')
          ..write('activePackageId: $activePackageId, ')
          ..write('previousPackageId: $previousPackageId, ')
          ..write('highestActivatedVersion: $highestActivatedVersion, ')
          ..write('highestActivatedPackageId: $highestActivatedPackageId, ')
          ..write('highestActivatedSha256: $highestActivatedSha256, ')
          ..write('lastInventoryCheckAt: $lastInventoryCheckAt, ')
          ..write('inventoryState: $inventoryState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CatalogDatabase extends GeneratedDatabase {
  _$CatalogDatabase(QueryExecutor e) : super(e);
  $CatalogDatabaseManager get managers => $CatalogDatabaseManager(this);
  late final CatalogScopes catalogScopes = CatalogScopes(this);
  late final CatalogPackages catalogPackages = CatalogPackages(this);
  late final Categories categories = Categories(this);
  late final States states = States(this);
  late final Municipalities municipalities = Municipalities(this);
  late final Pois pois = Pois(this);
  late final Stations stations = Stations(this);
  late final PoiStationDistances poiStationDistances = PoiStationDistances(
    this,
  );
  late final PoiSources poiSources = PoiSources(this);
  late final PoiImages poiImages = PoiImages(this);
  late final MediaObjects mediaObjects = MediaObjects(this);
  late final ImageVariants imageVariants = ImageVariants(this);
  late final Index categoriesByParent = Index(
    'categories_by_parent',
    'CREATE INDEX categories_by_parent ON categories (package_id, parent_id)',
  );
  late final Index poisByMunicipality = Index(
    'pois_by_municipality',
    'CREATE INDEX pois_by_municipality ON pois (package_id, municipality_id)',
  );
  late final Index poisByCategory = Index(
    'pois_by_category',
    'CREATE INDEX pois_by_category ON pois (package_id, category_id)',
  );
  late final Index distancesByStation = Index(
    'distances_by_station',
    'CREATE INDEX distances_by_station ON poi_station_distances (package_id, station_id, direct_meters)',
  );
  late final Index imagesByPoi = Index(
    'images_by_poi',
    'CREATE INDEX images_by_poi ON poi_images (package_id, poi_id, sort_order)',
  );
  late final Index imagesCoverPerPoi = Index(
    'images_cover_per_poi',
    'CREATE UNIQUE INDEX images_cover_per_poi ON poi_images (package_id, poi_id) WHERE cover = 1',
  );
  late final Index variantsByObject = Index(
    'variants_by_object',
    'CREATE INDEX variants_by_object ON image_variants (sha256, bytes)',
  );
  late final PoiTranslations poiTranslations = PoiTranslations(this);
  late final Systems systems = Systems(this);
  late final Sections sections = Sections(this);
  late final SectionStations sectionStations = SectionStations(this);
  late final Index stationsByMunicipality = Index(
    'stations_by_municipality',
    'CREATE INDEX stations_by_municipality ON stations (package_id, municipality_id)',
  );
  late final Index sectionStationsByStation = Index(
    'section_stations_by_station',
    'CREATE INDEX section_stations_by_station ON section_stations (package_id, station_id)',
  );
  late final Index municipalitiesByState = Index(
    'municipalities_by_state',
    'CREATE INDEX municipalities_by_state ON municipalities (package_id, state_id)',
  );
  late final Index catalogScopesSystemUnique = Index(
    'catalog_scopes_system_unique',
    'CREATE UNIQUE INDEX catalog_scopes_system_unique ON catalog_scopes (system_id) WHERE section_id IS NULL',
  );
  late final CatalogHeads catalogHeads = CatalogHeads(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    catalogScopes,
    catalogPackages,
    categories,
    states,
    municipalities,
    pois,
    stations,
    poiStationDistances,
    poiSources,
    poiImages,
    mediaObjects,
    imageVariants,
    categoriesByParent,
    poisByMunicipality,
    poisByCategory,
    distancesByStation,
    imagesByPoi,
    imagesCoverPerPoi,
    variantsByObject,
    poiTranslations,
    systems,
    sections,
    sectionStations,
    stationsByMunicipality,
    sectionStationsByStation,
    municipalitiesByState,
    catalogScopesSystemUnique,
    catalogHeads,
  ];
}

typedef $CatalogScopesCreateCompanionBuilder = CatalogScopesCompanion Function({
  required String scopeKey,
  required String systemId,
  Value<String?> sectionId,
  Value<int> rowid,
});
typedef $CatalogScopesUpdateCompanionBuilder = CatalogScopesCompanion Function({
  Value<String> scopeKey,
  Value<String> systemId,
  Value<String?> sectionId,
  Value<int> rowid,
});

final class $CatalogScopesReferences
    extends BaseReferences<_$CatalogDatabase, CatalogScopes, CatalogScope> {
  $CatalogScopesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<CatalogPackages, List<CatalogPackage>>
  _catalogPackagesRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.catalogPackages,
        aliasName: 'catalog_scopes__scope_key__catalog_packages__scope_key',
      );

  $CatalogPackagesProcessedTableManager get catalogPackagesRefs {
    final manager = $CatalogPackagesTableManager($_db, $_db.catalogPackages)
        .filter(
          (f) =>
              f.scopeKey.scopeKey.sqlEquals($_itemColumn<String>('scope_key')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _catalogPackagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CatalogHeads, List<CatalogHead>>
  _catalogHeadsRefsTable(_$CatalogDatabase db) => MultiTypedResultKey.fromTable(
    db.catalogHeads,
    aliasName: 'catalog_scopes__scope_key__catalog_heads__scope_key',
  );

  $CatalogHeadsProcessedTableManager get catalogHeadsRefs {
    final manager = $CatalogHeadsTableManager($_db, $_db.catalogHeads).filter(
      (f) => f.scopeKey.scopeKey.sqlEquals($_itemColumn<String>('scope_key')!),
    );

    final cache = $_typedResult.readTableOrNull(_catalogHeadsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CatalogScopesFilterComposer
    extends Composer<_$CatalogDatabase, CatalogScopes> {
  $CatalogScopesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> catalogPackagesRefs(
    Expression<bool> Function($CatalogPackagesFilterComposer f) f,
  ) {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> catalogHeadsRefs(
    Expression<bool> Function($CatalogHeadsFilterComposer f) f,
  ) {
    final $CatalogHeadsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogHeads,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogHeadsFilterComposer(
            $db: $db,
            $table: $db.catalogHeads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CatalogScopesOrderingComposer
    extends Composer<_$CatalogDatabase, CatalogScopes> {
  $CatalogScopesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CatalogScopesAnnotationComposer
    extends Composer<_$CatalogDatabase, CatalogScopes> {
  $CatalogScopesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scopeKey =>
      $composableBuilder(column: $table.scopeKey, builder: (column) => column);

  GeneratedColumn<String> get systemId =>
      $composableBuilder(column: $table.systemId, builder: (column) => column);

  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  Expression<T> catalogPackagesRefs<T extends Object>(
    Expression<T> Function($CatalogPackagesAnnotationComposer a) f,
  ) {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> catalogHeadsRefs<T extends Object>(
    Expression<T> Function($CatalogHeadsAnnotationComposer a) f,
  ) {
    final $CatalogHeadsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogHeads,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogHeadsAnnotationComposer(
            $db: $db,
            $table: $db.catalogHeads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CatalogScopesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          CatalogScopes,
          CatalogScope,
          $CatalogScopesFilterComposer,
          $CatalogScopesOrderingComposer,
          $CatalogScopesAnnotationComposer,
          $CatalogScopesCreateCompanionBuilder,
          $CatalogScopesUpdateCompanionBuilder,
          (CatalogScope, $CatalogScopesReferences),
          CatalogScope,
          PrefetchHooks Function({
            bool catalogPackagesRefs,
            bool catalogHeadsRefs,
          })
        > {
  $CatalogScopesTableManager(_$CatalogDatabase db, CatalogScopes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CatalogScopesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CatalogScopesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CatalogScopesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scopeKey = const Value.absent(),
                Value<String> systemId = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogScopesCompanion(
                scopeKey: scopeKey,
                systemId: systemId,
                sectionId: sectionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scopeKey,
                required String systemId,
                Value<String?> sectionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogScopesCompanion.insert(
                scopeKey: scopeKey,
                systemId: systemId,
                sectionId: sectionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CatalogScopes, CatalogScope>(table),
                  $CatalogScopesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({catalogPackagesRefs = false, catalogHeadsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (catalogPackagesRefs) db.catalogPackages,
                    if (catalogHeadsRefs) db.catalogHeads,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (catalogPackagesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogScope,
                          CatalogScopes,
                          CatalogPackage,
                          CatalogPackages
                        >(
                          currentTable: table,
                          referencedTable: $CatalogScopesReferences
                              ._catalogPackagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogScopesReferences(
                                db,
                                table,
                                p0,
                              ).catalogPackagesRefs,
                          currentColumn: 'scope_key',
                          referencedColumn: 'scope_key',
                          typedResults: items,
                        ),
                      if (catalogHeadsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogScope,
                          CatalogScopes,
                          CatalogHead,
                          CatalogHeads
                        >(
                          currentTable: table,
                          referencedTable: $CatalogScopesReferences
                              ._catalogHeadsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogScopesReferences(
                                db,
                                table,
                                p0,
                              ).catalogHeadsRefs,
                          currentColumn: 'scope_key',
                          referencedColumn: 'scope_key',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CatalogScopesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      CatalogScopes,
      CatalogScope,
      $CatalogScopesFilterComposer,
      $CatalogScopesOrderingComposer,
      $CatalogScopesAnnotationComposer,
      $CatalogScopesCreateCompanionBuilder,
      $CatalogScopesUpdateCompanionBuilder,
      (CatalogScope, $CatalogScopesReferences),
      CatalogScope,
      PrefetchHooks Function({bool catalogPackagesRefs, bool catalogHeadsRefs})
    >;
typedef $CatalogPackagesCreateCompanionBuilder =
    CatalogPackagesCompanion Function({
      required String packageId,
      required String scopeKey,
      required String version,
      required int schemaVersion,
      required String zipSha256,
      required int zipBytes,
      required String publishedAt,
      required String installedAt,
      Value<int> rowid,
    });
typedef $CatalogPackagesUpdateCompanionBuilder =
    CatalogPackagesCompanion Function({
      Value<String> packageId,
      Value<String> scopeKey,
      Value<String> version,
      Value<int> schemaVersion,
      Value<String> zipSha256,
      Value<int> zipBytes,
      Value<String> publishedAt,
      Value<String> installedAt,
      Value<int> rowid,
    });

final class $CatalogPackagesReferences
    extends BaseReferences<_$CatalogDatabase, CatalogPackages, CatalogPackage> {
  $CatalogPackagesReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogScopes _scopeKeyTable(_$CatalogDatabase db) => db.catalogScopes
      .createAlias('catalog_packages__scope_key__catalog_scopes__scope_key');

  $CatalogScopesProcessedTableManager get scopeKey {
    final $_column = $_itemColumn<String>('scope_key')!;

    final manager = $CatalogScopesTableManager(
      $_db,
      $_db.catalogScopes,
    ).filter((f) => f.scopeKey.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scopeKeyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Categories, List<Category>> _categoriesRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.categories,
    aliasName: 'catalog_packages__package_id__categories__package_id',
  );

  $CategoriesProcessedTableManager get categoriesRefs {
    final manager = $CategoriesTableManager($_db, $_db.categories).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_categoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<States, List<State>> _statesRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.states,
    aliasName: 'catalog_packages__package_id__states__package_id',
  );

  $StatesProcessedTableManager get statesRefs {
    final manager = $StatesTableManager($_db, $_db.states).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_statesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Municipalities, List<Municipality>>
  _municipalitiesRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.municipalities,
        aliasName: 'catalog_packages__package_id__municipalities__package_id',
      );

  $MunicipalitiesProcessedTableManager get municipalitiesRefs {
    final manager = $MunicipalitiesTableManager($_db, $_db.municipalities)
        .filter(
          (f) => f.packageId.packageId.sqlEquals(
            $_itemColumn<String>('package_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_municipalitiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Pois, List<Poi>> _poisRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pois,
    aliasName: 'catalog_packages__package_id__pois__package_id',
  );

  $PoisProcessedTableManager get poisRefs {
    final manager = $PoisTableManager($_db, $_db.pois).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_poisRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Stations, List<Station>> _stationsRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.stations,
    aliasName: 'catalog_packages__package_id__stations__package_id',
  );

  $StationsProcessedTableManager get stationsRefs {
    final manager = $StationsTableManager($_db, $_db.stations).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_stationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PoiStationDistances, List<PoiStationDistance>>
  _poiStationDistancesRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.poiStationDistances,
        aliasName:
            'catalog_packages__package_id__poi_station_distances__package_id',
      );

  $PoiStationDistancesProcessedTableManager get poiStationDistancesRefs {
    final manager =
        $PoiStationDistancesTableManager($_db, $_db.poiStationDistances).filter(
          (f) => f.packageId.packageId.sqlEquals(
            $_itemColumn<String>('package_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _poiStationDistancesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PoiSources, List<PoiSource>> _poiSourcesRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.poiSources,
    aliasName: 'catalog_packages__package_id__poi_sources__package_id',
  );

  $PoiSourcesProcessedTableManager get poiSourcesRefs {
    final manager = $PoiSourcesTableManager($_db, $_db.poiSources).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_poiSourcesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PoiImages, List<PoiImage>> _poiImagesRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.poiImages,
    aliasName: 'catalog_packages__package_id__poi_images__package_id',
  );

  $PoiImagesProcessedTableManager get poiImagesRefs {
    final manager = $PoiImagesTableManager($_db, $_db.poiImages).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_poiImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<ImageVariants, List<ImageVariant>>
  _imageVariantsRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.imageVariants,
        aliasName: 'catalog_packages__package_id__image_variants__package_id',
      );

  $ImageVariantsProcessedTableManager get imageVariantsRefs {
    final manager = $ImageVariantsTableManager($_db, $_db.imageVariants).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_imageVariantsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Systems, List<System>> _systemsRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.systems,
    aliasName: 'catalog_packages__package_id__systems__package_id',
  );

  $SystemsProcessedTableManager get systemsRefs {
    final manager = $SystemsTableManager($_db, $_db.systems).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_systemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Sections, List<Section>> _sectionsRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sections,
    aliasName: 'catalog_packages__package_id__sections__package_id',
  );

  $SectionsProcessedTableManager get sectionsRefs {
    final manager = $SectionsTableManager($_db, $_db.sections).filter(
      (f) =>
          f.packageId.packageId.sqlEquals($_itemColumn<String>('package_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_sectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<SectionStations, List<SectionStation>>
  _sectionStationsRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sectionStations,
        aliasName: 'catalog_packages__package_id__section_stations__package_id',
      );

  $SectionStationsProcessedTableManager get sectionStationsRefs {
    final manager = $SectionStationsTableManager($_db, $_db.sectionStations)
        .filter(
          (f) => f.packageId.packageId.sqlEquals(
            $_itemColumn<String>('package_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _sectionStationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CatalogPackagesFilterComposer
    extends Composer<_$CatalogDatabase, CatalogPackages> {
  $CatalogPackagesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageId => $composableBuilder(
    column: $table.packageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zipSha256 => $composableBuilder(
    column: $table.zipSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zipBytes => $composableBuilder(
    column: $table.zipBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogScopesFilterComposer get scopeKey {
    final $CatalogScopesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogScopes,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogScopesFilterComposer(
            $db: $db,
            $table: $db.catalogScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> categoriesRefs(
    Expression<bool> Function($CategoriesFilterComposer f) f,
  ) {
    final $CategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> statesRefs(
    Expression<bool> Function($StatesFilterComposer f) f,
  ) {
    final $StatesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.states,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StatesFilterComposer(
            $db: $db,
            $table: $db.states,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> municipalitiesRefs(
    Expression<bool> Function($MunicipalitiesFilterComposer f) f,
  ) {
    final $MunicipalitiesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.municipalities,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MunicipalitiesFilterComposer(
            $db: $db,
            $table: $db.municipalities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> poisRefs(
    Expression<bool> Function($PoisFilterComposer f) f,
  ) {
    final $PoisFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.pois,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoisFilterComposer(
            $db: $db,
            $table: $db.pois,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stationsRefs(
    Expression<bool> Function($StationsFilterComposer f) f,
  ) {
    final $StationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.stations,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StationsFilterComposer(
            $db: $db,
            $table: $db.stations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> poiStationDistancesRefs(
    Expression<bool> Function($PoiStationDistancesFilterComposer f) f,
  ) {
    final $PoiStationDistancesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.poiStationDistances,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoiStationDistancesFilterComposer(
            $db: $db,
            $table: $db.poiStationDistances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> poiSourcesRefs(
    Expression<bool> Function($PoiSourcesFilterComposer f) f,
  ) {
    final $PoiSourcesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.poiSources,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoiSourcesFilterComposer(
            $db: $db,
            $table: $db.poiSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> poiImagesRefs(
    Expression<bool> Function($PoiImagesFilterComposer f) f,
  ) {
    final $PoiImagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.poiImages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoiImagesFilterComposer(
            $db: $db,
            $table: $db.poiImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> imageVariantsRefs(
    Expression<bool> Function($ImageVariantsFilterComposer f) f,
  ) {
    final $ImageVariantsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.imageVariants,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ImageVariantsFilterComposer(
            $db: $db,
            $table: $db.imageVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> systemsRefs(
    Expression<bool> Function($SystemsFilterComposer f) f,
  ) {
    final $SystemsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.systems,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SystemsFilterComposer(
            $db: $db,
            $table: $db.systems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sectionsRefs(
    Expression<bool> Function($SectionsFilterComposer f) f,
  ) {
    final $SectionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SectionsFilterComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sectionStationsRefs(
    Expression<bool> Function($SectionStationsFilterComposer f) f,
  ) {
    final $SectionStationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.sectionStations,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SectionStationsFilterComposer(
            $db: $db,
            $table: $db.sectionStations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CatalogPackagesOrderingComposer
    extends Composer<_$CatalogDatabase, CatalogPackages> {
  $CatalogPackagesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageId => $composableBuilder(
    column: $table.packageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zipSha256 => $composableBuilder(
    column: $table.zipSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zipBytes => $composableBuilder(
    column: $table.zipBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogScopesOrderingComposer get scopeKey {
    final $CatalogScopesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogScopes,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogScopesOrderingComposer(
            $db: $db,
            $table: $db.catalogScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CatalogPackagesAnnotationComposer
    extends Composer<_$CatalogDatabase, CatalogPackages> {
  $CatalogPackagesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageId =>
      $composableBuilder(column: $table.packageId, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get zipSha256 =>
      $composableBuilder(column: $table.zipSha256, builder: (column) => column);

  GeneratedColumn<int> get zipBytes =>
      $composableBuilder(column: $table.zipBytes, builder: (column) => column);

  GeneratedColumn<String> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );

  $CatalogScopesAnnotationComposer get scopeKey {
    final $CatalogScopesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogScopes,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogScopesAnnotationComposer(
            $db: $db,
            $table: $db.catalogScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> categoriesRefs<T extends Object>(
    Expression<T> Function($CategoriesAnnotationComposer a) f,
  ) {
    final $CategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> statesRefs<T extends Object>(
    Expression<T> Function($StatesAnnotationComposer a) f,
  ) {
    final $StatesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.states,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StatesAnnotationComposer(
            $db: $db,
            $table: $db.states,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> municipalitiesRefs<T extends Object>(
    Expression<T> Function($MunicipalitiesAnnotationComposer a) f,
  ) {
    final $MunicipalitiesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.municipalities,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MunicipalitiesAnnotationComposer(
            $db: $db,
            $table: $db.municipalities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> poisRefs<T extends Object>(
    Expression<T> Function($PoisAnnotationComposer a) f,
  ) {
    final $PoisAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.pois,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoisAnnotationComposer(
            $db: $db,
            $table: $db.pois,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stationsRefs<T extends Object>(
    Expression<T> Function($StationsAnnotationComposer a) f,
  ) {
    final $StationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.stations,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StationsAnnotationComposer(
            $db: $db,
            $table: $db.stations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> poiStationDistancesRefs<T extends Object>(
    Expression<T> Function($PoiStationDistancesAnnotationComposer a) f,
  ) {
    final $PoiStationDistancesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.poiStationDistances,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoiStationDistancesAnnotationComposer(
            $db: $db,
            $table: $db.poiStationDistances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> poiSourcesRefs<T extends Object>(
    Expression<T> Function($PoiSourcesAnnotationComposer a) f,
  ) {
    final $PoiSourcesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.poiSources,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoiSourcesAnnotationComposer(
            $db: $db,
            $table: $db.poiSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> poiImagesRefs<T extends Object>(
    Expression<T> Function($PoiImagesAnnotationComposer a) f,
  ) {
    final $PoiImagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.poiImages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PoiImagesAnnotationComposer(
            $db: $db,
            $table: $db.poiImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> imageVariantsRefs<T extends Object>(
    Expression<T> Function($ImageVariantsAnnotationComposer a) f,
  ) {
    final $ImageVariantsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.imageVariants,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ImageVariantsAnnotationComposer(
            $db: $db,
            $table: $db.imageVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> systemsRefs<T extends Object>(
    Expression<T> Function($SystemsAnnotationComposer a) f,
  ) {
    final $SystemsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.systems,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SystemsAnnotationComposer(
            $db: $db,
            $table: $db.systems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sectionsRefs<T extends Object>(
    Expression<T> Function($SectionsAnnotationComposer a) f,
  ) {
    final $SectionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SectionsAnnotationComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sectionStationsRefs<T extends Object>(
    Expression<T> Function($SectionStationsAnnotationComposer a) f,
  ) {
    final $SectionStationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.sectionStations,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SectionStationsAnnotationComposer(
            $db: $db,
            $table: $db.sectionStations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CatalogPackagesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          CatalogPackages,
          CatalogPackage,
          $CatalogPackagesFilterComposer,
          $CatalogPackagesOrderingComposer,
          $CatalogPackagesAnnotationComposer,
          $CatalogPackagesCreateCompanionBuilder,
          $CatalogPackagesUpdateCompanionBuilder,
          (CatalogPackage, $CatalogPackagesReferences),
          CatalogPackage,
          PrefetchHooks Function({
            bool scopeKey,
            bool categoriesRefs,
            bool statesRefs,
            bool municipalitiesRefs,
            bool poisRefs,
            bool stationsRefs,
            bool poiStationDistancesRefs,
            bool poiSourcesRefs,
            bool poiImagesRefs,
            bool imageVariantsRefs,
            bool systemsRefs,
            bool sectionsRefs,
            bool sectionStationsRefs,
          })
        > {
  $CatalogPackagesTableManager(_$CatalogDatabase db, CatalogPackages table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CatalogPackagesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CatalogPackagesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CatalogPackagesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> scopeKey = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> zipSha256 = const Value.absent(),
                Value<int> zipBytes = const Value.absent(),
                Value<String> publishedAt = const Value.absent(),
                Value<String> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogPackagesCompanion(
                packageId: packageId,
                scopeKey: scopeKey,
                version: version,
                schemaVersion: schemaVersion,
                zipSha256: zipSha256,
                zipBytes: zipBytes,
                publishedAt: publishedAt,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String scopeKey,
                required String version,
                required int schemaVersion,
                required String zipSha256,
                required int zipBytes,
                required String publishedAt,
                required String installedAt,
                Value<int> rowid = const Value.absent(),
              }) => CatalogPackagesCompanion.insert(
                packageId: packageId,
                scopeKey: scopeKey,
                version: version,
                schemaVersion: schemaVersion,
                zipSha256: zipSha256,
                zipBytes: zipBytes,
                publishedAt: publishedAt,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CatalogPackages, CatalogPackage>(table),
                  $CatalogPackagesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                scopeKey = false,
                categoriesRefs = false,
                statesRefs = false,
                municipalitiesRefs = false,
                poisRefs = false,
                stationsRefs = false,
                poiStationDistancesRefs = false,
                poiSourcesRefs = false,
                poiImagesRefs = false,
                imageVariantsRefs = false,
                systemsRefs = false,
                sectionsRefs = false,
                sectionStationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (categoriesRefs) db.categories,
                    if (statesRefs) db.states,
                    if (municipalitiesRefs) db.municipalities,
                    if (poisRefs) db.pois,
                    if (stationsRefs) db.stations,
                    if (poiStationDistancesRefs) db.poiStationDistances,
                    if (poiSourcesRefs) db.poiSources,
                    if (poiImagesRefs) db.poiImages,
                    if (imageVariantsRefs) db.imageVariants,
                    if (systemsRefs) db.systems,
                    if (sectionsRefs) db.sections,
                    if (sectionStationsRefs) db.sectionStations,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (scopeKey) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.scopeKey,
                            referencedTable: $CatalogPackagesReferences
                                ._scopeKeyTable(db),
                            referencedColumn: $CatalogPackagesReferences
                                ._scopeKeyTable(db)
                                .scopeKey,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (categoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          Category,
                          Categories
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._categoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).categoriesRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (statesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          State,
                          States
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._statesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).statesRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (municipalitiesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          Municipality,
                          Municipalities
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._municipalitiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).municipalitiesRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (poisRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          Poi,
                          Pois
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._poisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).poisRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (stationsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          Station,
                          Stations
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._stationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).stationsRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (poiStationDistancesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          PoiStationDistance,
                          PoiStationDistances
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._poiStationDistancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).poiStationDistancesRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (poiSourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          PoiSource,
                          PoiSources
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._poiSourcesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).poiSourcesRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (poiImagesRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          PoiImage,
                          PoiImages
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._poiImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).poiImagesRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (imageVariantsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          ImageVariant,
                          ImageVariants
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._imageVariantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).imageVariantsRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (systemsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          System,
                          Systems
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._systemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).systemsRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (sectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          Section,
                          Sections
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._sectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).sectionsRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                      if (sectionStationsRefs)
                        await $_getPrefetchedDataByColumns<
                          CatalogPackage,
                          CatalogPackages,
                          SectionStation,
                          SectionStations
                        >(
                          currentTable: table,
                          referencedTable: $CatalogPackagesReferences
                              ._sectionStationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CatalogPackagesReferences(
                                db,
                                table,
                                p0,
                              ).sectionStationsRefs,
                          currentColumn: 'package_id',
                          referencedColumn: 'package_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CatalogPackagesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      CatalogPackages,
      CatalogPackage,
      $CatalogPackagesFilterComposer,
      $CatalogPackagesOrderingComposer,
      $CatalogPackagesAnnotationComposer,
      $CatalogPackagesCreateCompanionBuilder,
      $CatalogPackagesUpdateCompanionBuilder,
      (CatalogPackage, $CatalogPackagesReferences),
      CatalogPackage,
      PrefetchHooks Function({
        bool scopeKey,
        bool categoriesRefs,
        bool statesRefs,
        bool municipalitiesRefs,
        bool poisRefs,
        bool stationsRefs,
        bool poiStationDistancesRefs,
        bool poiSourcesRefs,
        bool poiImagesRefs,
        bool imageVariantsRefs,
        bool systemsRefs,
        bool sectionsRefs,
        bool sectionStationsRefs,
      })
    >;
typedef $CategoriesCreateCompanionBuilder = CategoriesCompanion Function({
  required String packageId,
  required String id,
  Value<String?> parentId,
  required String slug,
  required String name,
  required int sortOrder,
  required int active,
  Value<int> rowid,
});
typedef $CategoriesUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> packageId,
  Value<String> id,
  Value<String?> parentId,
  Value<String> slug,
  Value<String> name,
  Value<int> sortOrder,
  Value<int> active,
  Value<int> rowid,
});

final class $CategoriesReferences
    extends BaseReferences<_$CatalogDatabase, Categories, Category> {
  $CategoriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('categories__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CategoriesFilterComposer
    extends Composer<_$CatalogDatabase, Categories> {
  $CategoriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CategoriesOrderingComposer
    extends Composer<_$CatalogDatabase, Categories> {
  $CategoriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CategoriesAnnotationComposer
    extends Composer<_$CatalogDatabase, Categories> {
  $CategoriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CategoriesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Categories,
          Category,
          $CategoriesFilterComposer,
          $CategoriesOrderingComposer,
          $CategoriesAnnotationComposer,
          $CategoriesCreateCompanionBuilder,
          $CategoriesUpdateCompanionBuilder,
          (Category, $CategoriesReferences),
          Category,
          PrefetchHooks Function({bool packageId})
        > {
  $CategoriesTableManager(_$CatalogDatabase db, Categories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                packageId: packageId,
                id: id,
                parentId: parentId,
                slug: slug,
                name: name,
                sortOrder: sortOrder,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                Value<String?> parentId = const Value.absent(),
                required String slug,
                required String name,
                required int sortOrder,
                required int active,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                packageId: packageId,
                id: id,
                parentId: parentId,
                slug: slug,
                name: name,
                sortOrder: sortOrder,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Categories, Category>(table),
                  $CategoriesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $CategoriesReferences._packageIdTable(
                          db,
                        ),
                        referencedColumn: $CategoriesReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $CategoriesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Categories,
      Category,
      $CategoriesFilterComposer,
      $CategoriesOrderingComposer,
      $CategoriesAnnotationComposer,
      $CategoriesCreateCompanionBuilder,
      $CategoriesUpdateCompanionBuilder,
      (Category, $CategoriesReferences),
      Category,
      PrefetchHooks Function({bool packageId})
    >;
typedef $StatesCreateCompanionBuilder = StatesCompanion Function({
  required String packageId,
  required String id,
  required String code,
  required String name,
  Value<int> rowid,
});
typedef $StatesUpdateCompanionBuilder = StatesCompanion Function({
  Value<String> packageId,
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<int> rowid,
});

final class $StatesReferences
    extends BaseReferences<_$CatalogDatabase, States, State> {
  $StatesReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('states__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $StatesFilterComposer extends Composer<_$CatalogDatabase, States> {
  $StatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StatesOrderingComposer extends Composer<_$CatalogDatabase, States> {
  $StatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StatesAnnotationComposer extends Composer<_$CatalogDatabase, States> {
  $StatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StatesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          States,
          State,
          $StatesFilterComposer,
          $StatesOrderingComposer,
          $StatesAnnotationComposer,
          $StatesCreateCompanionBuilder,
          $StatesUpdateCompanionBuilder,
          (State, $StatesReferences),
          State,
          PrefetchHooks Function({bool packageId})
        > {
  $StatesTableManager(_$CatalogDatabase db, States table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $StatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $StatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $StatesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StatesCompanion(
                packageId: packageId,
                id: id,
                code: code,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                required String code,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => StatesCompanion.insert(
                packageId: packageId,
                id: id,
                code: code,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<States, State>(table),
                  $StatesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $StatesReferences._packageIdTable(db),
                        referencedColumn: $StatesReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $StatesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      States,
      State,
      $StatesFilterComposer,
      $StatesOrderingComposer,
      $StatesAnnotationComposer,
      $StatesCreateCompanionBuilder,
      $StatesUpdateCompanionBuilder,
      (State, $StatesReferences),
      State,
      PrefetchHooks Function({bool packageId})
    >;
typedef $MunicipalitiesCreateCompanionBuilder =
    MunicipalitiesCompanion Function({
      required String packageId,
      required String id,
      required String stateId,
      required String code,
      required String stateCode,
      required String name,
      Value<int> rowid,
    });
typedef $MunicipalitiesUpdateCompanionBuilder =
    MunicipalitiesCompanion Function({
      Value<String> packageId,
      Value<String> id,
      Value<String> stateId,
      Value<String> code,
      Value<String> stateCode,
      Value<String> name,
      Value<int> rowid,
    });

final class $MunicipalitiesReferences
    extends BaseReferences<_$CatalogDatabase, Municipalities, Municipality> {
  $MunicipalitiesReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('municipalities__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MunicipalitiesFilterComposer
    extends Composer<_$CatalogDatabase, Municipalities> {
  $MunicipalitiesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateId => $composableBuilder(
    column: $table.stateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MunicipalitiesOrderingComposer
    extends Composer<_$CatalogDatabase, Municipalities> {
  $MunicipalitiesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateId => $composableBuilder(
    column: $table.stateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MunicipalitiesAnnotationComposer
    extends Composer<_$CatalogDatabase, Municipalities> {
  $MunicipalitiesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stateId =>
      $composableBuilder(column: $table.stateId, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MunicipalitiesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Municipalities,
          Municipality,
          $MunicipalitiesFilterComposer,
          $MunicipalitiesOrderingComposer,
          $MunicipalitiesAnnotationComposer,
          $MunicipalitiesCreateCompanionBuilder,
          $MunicipalitiesUpdateCompanionBuilder,
          (Municipality, $MunicipalitiesReferences),
          Municipality,
          PrefetchHooks Function({bool packageId})
        > {
  $MunicipalitiesTableManager(_$CatalogDatabase db, Municipalities table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MunicipalitiesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MunicipalitiesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MunicipalitiesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> stateId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> stateCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MunicipalitiesCompanion(
                packageId: packageId,
                id: id,
                stateId: stateId,
                code: code,
                stateCode: stateCode,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                required String stateId,
                required String code,
                required String stateCode,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => MunicipalitiesCompanion.insert(
                packageId: packageId,
                id: id,
                stateId: stateId,
                code: code,
                stateCode: stateCode,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Municipalities, Municipality>(table),
                  $MunicipalitiesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $MunicipalitiesReferences
                            ._packageIdTable(db),
                        referencedColumn: $MunicipalitiesReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $MunicipalitiesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Municipalities,
      Municipality,
      $MunicipalitiesFilterComposer,
      $MunicipalitiesOrderingComposer,
      $MunicipalitiesAnnotationComposer,
      $MunicipalitiesCreateCompanionBuilder,
      $MunicipalitiesUpdateCompanionBuilder,
      (Municipality, $MunicipalitiesReferences),
      Municipality,
      PrefetchHooks Function({bool packageId})
    >;
typedef $PoisCreateCompanionBuilder = PoisCompanion Function({
  required String packageId,
  required String id,
  required String municipalityId,
  required String slug,
  required String name,
  Value<String?> categoryId,
  required String locationType,
  required String accessType,
  required String accessStatus,
  required String verification,
  required String publication,
  required String priority,
  required double longitude,
  required double latitude,
  Value<int> rowid,
});
typedef $PoisUpdateCompanionBuilder = PoisCompanion Function({
  Value<String> packageId,
  Value<String> id,
  Value<String> municipalityId,
  Value<String> slug,
  Value<String> name,
  Value<String?> categoryId,
  Value<String> locationType,
  Value<String> accessType,
  Value<String> accessStatus,
  Value<String> verification,
  Value<String> publication,
  Value<String> priority,
  Value<double> longitude,
  Value<double> latitude,
  Value<int> rowid,
});

final class $PoisReferences
    extends BaseReferences<_$CatalogDatabase, Pois, Poi> {
  $PoisReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('pois__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PoisFilterComposer extends Composer<_$CatalogDatabase, Pois> {
  $PoisFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get municipalityId => $composableBuilder(
    column: $table.municipalityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessType => $composableBuilder(
    column: $table.accessType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoisOrderingComposer extends Composer<_$CatalogDatabase, Pois> {
  $PoisOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get municipalityId => $composableBuilder(
    column: $table.municipalityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessType => $composableBuilder(
    column: $table.accessType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoisAnnotationComposer extends Composer<_$CatalogDatabase, Pois> {
  $PoisAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get municipalityId => $composableBuilder(
    column: $table.municipalityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessType => $composableBuilder(
    column: $table.accessType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoisTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Pois,
          Poi,
          $PoisFilterComposer,
          $PoisOrderingComposer,
          $PoisAnnotationComposer,
          $PoisCreateCompanionBuilder,
          $PoisUpdateCompanionBuilder,
          (Poi, $PoisReferences),
          Poi,
          PrefetchHooks Function({bool packageId})
        > {
  $PoisTableManager(_$CatalogDatabase db, Pois table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PoisFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PoisOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PoisAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> municipalityId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> locationType = const Value.absent(),
                Value<String> accessType = const Value.absent(),
                Value<String> accessStatus = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<String> publication = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoisCompanion(
                packageId: packageId,
                id: id,
                municipalityId: municipalityId,
                slug: slug,
                name: name,
                categoryId: categoryId,
                locationType: locationType,
                accessType: accessType,
                accessStatus: accessStatus,
                verification: verification,
                publication: publication,
                priority: priority,
                longitude: longitude,
                latitude: latitude,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                required String municipalityId,
                required String slug,
                required String name,
                Value<String?> categoryId = const Value.absent(),
                required String locationType,
                required String accessType,
                required String accessStatus,
                required String verification,
                required String publication,
                required String priority,
                required double longitude,
                required double latitude,
                Value<int> rowid = const Value.absent(),
              }) => PoisCompanion.insert(
                packageId: packageId,
                id: id,
                municipalityId: municipalityId,
                slug: slug,
                name: name,
                categoryId: categoryId,
                locationType: locationType,
                accessType: accessType,
                accessStatus: accessStatus,
                verification: verification,
                publication: publication,
                priority: priority,
                longitude: longitude,
                latitude: latitude,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Pois, Poi>(table),
                  $PoisReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $PoisReferences._packageIdTable(db),
                        referencedColumn: $PoisReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PoisProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Pois,
      Poi,
      $PoisFilterComposer,
      $PoisOrderingComposer,
      $PoisAnnotationComposer,
      $PoisCreateCompanionBuilder,
      $PoisUpdateCompanionBuilder,
      (Poi, $PoisReferences),
      Poi,
      PrefetchHooks Function({bool packageId})
    >;
typedef $StationsCreateCompanionBuilder = StationsCompanion Function({
  required String packageId,
  required String id,
  required String municipalityId,
  required String slug,
  required String name,
  Value<String?> referenceType,
  Value<String?> operatingType,
  required String verification,
  required String publication,
  required double longitude,
  required double latitude,
  required String pointRole,
  Value<int> rowid,
});
typedef $StationsUpdateCompanionBuilder = StationsCompanion Function({
  Value<String> packageId,
  Value<String> id,
  Value<String> municipalityId,
  Value<String> slug,
  Value<String> name,
  Value<String?> referenceType,
  Value<String?> operatingType,
  Value<String> verification,
  Value<String> publication,
  Value<double> longitude,
  Value<double> latitude,
  Value<String> pointRole,
  Value<int> rowid,
});

final class $StationsReferences
    extends BaseReferences<_$CatalogDatabase, Stations, Station> {
  $StationsReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('stations__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $StationsFilterComposer extends Composer<_$CatalogDatabase, Stations> {
  $StationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get municipalityId => $composableBuilder(
    column: $table.municipalityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operatingType => $composableBuilder(
    column: $table.operatingType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pointRole => $composableBuilder(
    column: $table.pointRole,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StationsOrderingComposer extends Composer<_$CatalogDatabase, Stations> {
  $StationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get municipalityId => $composableBuilder(
    column: $table.municipalityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operatingType => $composableBuilder(
    column: $table.operatingType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pointRole => $composableBuilder(
    column: $table.pointRole,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StationsAnnotationComposer
    extends Composer<_$CatalogDatabase, Stations> {
  $StationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get municipalityId => $composableBuilder(
    column: $table.municipalityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operatingType => $composableBuilder(
    column: $table.operatingType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => column,
  );

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<String> get pointRole =>
      $composableBuilder(column: $table.pointRole, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StationsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Stations,
          Station,
          $StationsFilterComposer,
          $StationsOrderingComposer,
          $StationsAnnotationComposer,
          $StationsCreateCompanionBuilder,
          $StationsUpdateCompanionBuilder,
          (Station, $StationsReferences),
          Station,
          PrefetchHooks Function({bool packageId})
        > {
  $StationsTableManager(_$CatalogDatabase db, Stations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $StationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $StationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $StationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> municipalityId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> referenceType = const Value.absent(),
                Value<String?> operatingType = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<String> publication = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<String> pointRole = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StationsCompanion(
                packageId: packageId,
                id: id,
                municipalityId: municipalityId,
                slug: slug,
                name: name,
                referenceType: referenceType,
                operatingType: operatingType,
                verification: verification,
                publication: publication,
                longitude: longitude,
                latitude: latitude,
                pointRole: pointRole,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                required String municipalityId,
                required String slug,
                required String name,
                Value<String?> referenceType = const Value.absent(),
                Value<String?> operatingType = const Value.absent(),
                required String verification,
                required String publication,
                required double longitude,
                required double latitude,
                required String pointRole,
                Value<int> rowid = const Value.absent(),
              }) => StationsCompanion.insert(
                packageId: packageId,
                id: id,
                municipalityId: municipalityId,
                slug: slug,
                name: name,
                referenceType: referenceType,
                operatingType: operatingType,
                verification: verification,
                publication: publication,
                longitude: longitude,
                latitude: latitude,
                pointRole: pointRole,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Stations, Station>(table),
                  $StationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $StationsReferences._packageIdTable(
                          db,
                        ),
                        referencedColumn: $StationsReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $StationsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Stations,
      Station,
      $StationsFilterComposer,
      $StationsOrderingComposer,
      $StationsAnnotationComposer,
      $StationsCreateCompanionBuilder,
      $StationsUpdateCompanionBuilder,
      (Station, $StationsReferences),
      Station,
      PrefetchHooks Function({bool packageId})
    >;
typedef $PoiStationDistancesCreateCompanionBuilder =
    PoiStationDistancesCompanion Function({
      required String packageId,
      required String poiId,
      required String stationId,
      required String stationName,
      required double directMeters,
      required String verification,
      required String meaning,
      required int recommended,
      Value<int> rowid,
    });
typedef $PoiStationDistancesUpdateCompanionBuilder =
    PoiStationDistancesCompanion Function({
      Value<String> packageId,
      Value<String> poiId,
      Value<String> stationId,
      Value<String> stationName,
      Value<double> directMeters,
      Value<String> verification,
      Value<String> meaning,
      Value<int> recommended,
      Value<int> rowid,
    });

final class $PoiStationDistancesReferences
    extends
        BaseReferences<
          _$CatalogDatabase,
          PoiStationDistances,
          PoiStationDistance
        > {
  $PoiStationDistancesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) =>
      db.catalogPackages.createAlias(
        'poi_station_distances__package_id__catalog_packages__package_id',
      );

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PoiStationDistancesFilterComposer
    extends Composer<_$CatalogDatabase, PoiStationDistances> {
  $PoiStationDistancesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get directMeters => $composableBuilder(
    column: $table.directMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recommended => $composableBuilder(
    column: $table.recommended,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiStationDistancesOrderingComposer
    extends Composer<_$CatalogDatabase, PoiStationDistances> {
  $PoiStationDistancesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get directMeters => $composableBuilder(
    column: $table.directMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recommended => $composableBuilder(
    column: $table.recommended,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiStationDistancesAnnotationComposer
    extends Composer<_$CatalogDatabase, PoiStationDistances> {
  $PoiStationDistancesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get poiId =>
      $composableBuilder(column: $table.poiId, builder: (column) => column);

  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get directMeters => $composableBuilder(
    column: $table.directMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<int> get recommended => $composableBuilder(
    column: $table.recommended,
    builder: (column) => column,
  );

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiStationDistancesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          PoiStationDistances,
          PoiStationDistance,
          $PoiStationDistancesFilterComposer,
          $PoiStationDistancesOrderingComposer,
          $PoiStationDistancesAnnotationComposer,
          $PoiStationDistancesCreateCompanionBuilder,
          $PoiStationDistancesUpdateCompanionBuilder,
          (PoiStationDistance, $PoiStationDistancesReferences),
          PoiStationDistance,
          PrefetchHooks Function({bool packageId})
        > {
  $PoiStationDistancesTableManager(
    _$CatalogDatabase db,
    PoiStationDistances table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PoiStationDistancesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PoiStationDistancesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PoiStationDistancesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> poiId = const Value.absent(),
                Value<String> stationId = const Value.absent(),
                Value<String> stationName = const Value.absent(),
                Value<double> directMeters = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<int> recommended = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoiStationDistancesCompanion(
                packageId: packageId,
                poiId: poiId,
                stationId: stationId,
                stationName: stationName,
                directMeters: directMeters,
                verification: verification,
                meaning: meaning,
                recommended: recommended,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String poiId,
                required String stationId,
                required String stationName,
                required double directMeters,
                required String verification,
                required String meaning,
                required int recommended,
                Value<int> rowid = const Value.absent(),
              }) => PoiStationDistancesCompanion.insert(
                packageId: packageId,
                poiId: poiId,
                stationId: stationId,
                stationName: stationName,
                directMeters: directMeters,
                verification: verification,
                meaning: meaning,
                recommended: recommended,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PoiStationDistances, PoiStationDistance>(table),
                  $PoiStationDistancesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $PoiStationDistancesReferences
                            ._packageIdTable(db),
                        referencedColumn: $PoiStationDistancesReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PoiStationDistancesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      PoiStationDistances,
      PoiStationDistance,
      $PoiStationDistancesFilterComposer,
      $PoiStationDistancesOrderingComposer,
      $PoiStationDistancesAnnotationComposer,
      $PoiStationDistancesCreateCompanionBuilder,
      $PoiStationDistancesUpdateCompanionBuilder,
      (PoiStationDistance, $PoiStationDistancesReferences),
      PoiStationDistance,
      PrefetchHooks Function({bool packageId})
    >;
typedef $PoiSourcesCreateCompanionBuilder = PoiSourcesCompanion Function({
  required String packageId,
  required String poiId,
  required String sourceId,
  required String title,
  Value<String?> organization,
  Value<String?> url,
  Value<String?> license,
  Value<String?> consultedOn,
  Value<String?> reference,
  required String scope,
  Value<int> rowid,
});
typedef $PoiSourcesUpdateCompanionBuilder = PoiSourcesCompanion Function({
  Value<String> packageId,
  Value<String> poiId,
  Value<String> sourceId,
  Value<String> title,
  Value<String?> organization,
  Value<String?> url,
  Value<String?> license,
  Value<String?> consultedOn,
  Value<String?> reference,
  Value<String> scope,
  Value<int> rowid,
});

final class $PoiSourcesReferences
    extends BaseReferences<_$CatalogDatabase, PoiSources, PoiSource> {
  $PoiSourcesReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('poi_sources__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PoiSourcesFilterComposer
    extends Composer<_$CatalogDatabase, PoiSources> {
  $PoiSourcesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consultedOn => $composableBuilder(
    column: $table.consultedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiSourcesOrderingComposer
    extends Composer<_$CatalogDatabase, PoiSources> {
  $PoiSourcesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consultedOn => $composableBuilder(
    column: $table.consultedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiSourcesAnnotationComposer
    extends Composer<_$CatalogDatabase, PoiSources> {
  $PoiSourcesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get poiId =>
      $composableBuilder(column: $table.poiId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => column,
  );

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<String> get consultedOn => $composableBuilder(
    column: $table.consultedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiSourcesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          PoiSources,
          PoiSource,
          $PoiSourcesFilterComposer,
          $PoiSourcesOrderingComposer,
          $PoiSourcesAnnotationComposer,
          $PoiSourcesCreateCompanionBuilder,
          $PoiSourcesUpdateCompanionBuilder,
          (PoiSource, $PoiSourcesReferences),
          PoiSource,
          PrefetchHooks Function({bool packageId})
        > {
  $PoiSourcesTableManager(_$CatalogDatabase db, PoiSources table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PoiSourcesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PoiSourcesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PoiSourcesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> poiId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> organization = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> license = const Value.absent(),
                Value<String?> consultedOn = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoiSourcesCompanion(
                packageId: packageId,
                poiId: poiId,
                sourceId: sourceId,
                title: title,
                organization: organization,
                url: url,
                license: license,
                consultedOn: consultedOn,
                reference: reference,
                scope: scope,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String poiId,
                required String sourceId,
                required String title,
                Value<String?> organization = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> license = const Value.absent(),
                Value<String?> consultedOn = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                required String scope,
                Value<int> rowid = const Value.absent(),
              }) => PoiSourcesCompanion.insert(
                packageId: packageId,
                poiId: poiId,
                sourceId: sourceId,
                title: title,
                organization: organization,
                url: url,
                license: license,
                consultedOn: consultedOn,
                reference: reference,
                scope: scope,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PoiSources, PoiSource>(table),
                  $PoiSourcesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $PoiSourcesReferences._packageIdTable(
                          db,
                        ),
                        referencedColumn: $PoiSourcesReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PoiSourcesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      PoiSources,
      PoiSource,
      $PoiSourcesFilterComposer,
      $PoiSourcesOrderingComposer,
      $PoiSourcesAnnotationComposer,
      $PoiSourcesCreateCompanionBuilder,
      $PoiSourcesUpdateCompanionBuilder,
      (PoiSource, $PoiSourcesReferences),
      PoiSource,
      PrefetchHooks Function({bool packageId})
    >;
typedef $PoiImagesCreateCompanionBuilder = PoiImagesCompanion Function({
  required String packageId,
  required String id,
  required String poiId,
  required String sourceId,
  Value<String?> sourceUrl,
  required String author,
  required String license,
  Value<String?> licenseUrl,
  required String attribution,
  required int sortOrder,
  required int cover,
  required String review,
  Value<int> rowid,
});
typedef $PoiImagesUpdateCompanionBuilder = PoiImagesCompanion Function({
  Value<String> packageId,
  Value<String> id,
  Value<String> poiId,
  Value<String> sourceId,
  Value<String?> sourceUrl,
  Value<String> author,
  Value<String> license,
  Value<String?> licenseUrl,
  Value<String> attribution,
  Value<int> sortOrder,
  Value<int> cover,
  Value<String> review,
  Value<int> rowid,
});

final class $PoiImagesReferences
    extends BaseReferences<_$CatalogDatabase, PoiImages, PoiImage> {
  $PoiImagesReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('poi_images__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PoiImagesFilterComposer extends Composer<_$CatalogDatabase, PoiImages> {
  $PoiImagesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenseUrl => $composableBuilder(
    column: $table.licenseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiImagesOrderingComposer
    extends Composer<_$CatalogDatabase, PoiImages> {
  $PoiImagesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenseUrl => $composableBuilder(
    column: $table.licenseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiImagesAnnotationComposer
    extends Composer<_$CatalogDatabase, PoiImages> {
  $PoiImagesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get poiId =>
      $composableBuilder(column: $table.poiId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<String> get licenseUrl => $composableBuilder(
    column: $table.licenseUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get cover =>
      $composableBuilder(column: $table.cover, builder: (column) => column);

  GeneratedColumn<String> get review =>
      $composableBuilder(column: $table.review, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PoiImagesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          PoiImages,
          PoiImage,
          $PoiImagesFilterComposer,
          $PoiImagesOrderingComposer,
          $PoiImagesAnnotationComposer,
          $PoiImagesCreateCompanionBuilder,
          $PoiImagesUpdateCompanionBuilder,
          (PoiImage, $PoiImagesReferences),
          PoiImage,
          PrefetchHooks Function({bool packageId})
        > {
  $PoiImagesTableManager(_$CatalogDatabase db, PoiImages table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PoiImagesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PoiImagesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PoiImagesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> poiId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> license = const Value.absent(),
                Value<String?> licenseUrl = const Value.absent(),
                Value<String> attribution = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> cover = const Value.absent(),
                Value<String> review = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoiImagesCompanion(
                packageId: packageId,
                id: id,
                poiId: poiId,
                sourceId: sourceId,
                sourceUrl: sourceUrl,
                author: author,
                license: license,
                licenseUrl: licenseUrl,
                attribution: attribution,
                sortOrder: sortOrder,
                cover: cover,
                review: review,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                required String poiId,
                required String sourceId,
                Value<String?> sourceUrl = const Value.absent(),
                required String author,
                required String license,
                Value<String?> licenseUrl = const Value.absent(),
                required String attribution,
                required int sortOrder,
                required int cover,
                required String review,
                Value<int> rowid = const Value.absent(),
              }) => PoiImagesCompanion.insert(
                packageId: packageId,
                id: id,
                poiId: poiId,
                sourceId: sourceId,
                sourceUrl: sourceUrl,
                author: author,
                license: license,
                licenseUrl: licenseUrl,
                attribution: attribution,
                sortOrder: sortOrder,
                cover: cover,
                review: review,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PoiImages, PoiImage>(table),
                  $PoiImagesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $PoiImagesReferences._packageIdTable(
                          db,
                        ),
                        referencedColumn: $PoiImagesReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PoiImagesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      PoiImages,
      PoiImage,
      $PoiImagesFilterComposer,
      $PoiImagesOrderingComposer,
      $PoiImagesAnnotationComposer,
      $PoiImagesCreateCompanionBuilder,
      $PoiImagesUpdateCompanionBuilder,
      (PoiImage, $PoiImagesReferences),
      PoiImage,
      PrefetchHooks Function({bool packageId})
    >;
typedef $MediaObjectsCreateCompanionBuilder = MediaObjectsCompanion Function({
  required String sha256,
  required int bytes,
  required String relativePath,
  Value<int> rowid,
});
typedef $MediaObjectsUpdateCompanionBuilder = MediaObjectsCompanion Function({
  Value<String> sha256,
  Value<int> bytes,
  Value<String> relativePath,
  Value<int> rowid,
});

class $MediaObjectsFilterComposer
    extends Composer<_$CatalogDatabase, MediaObjects> {
  $MediaObjectsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );
}

class $MediaObjectsOrderingComposer
    extends Composer<_$CatalogDatabase, MediaObjects> {
  $MediaObjectsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MediaObjectsAnnotationComposer
    extends Composer<_$CatalogDatabase, MediaObjects> {
  $MediaObjectsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );
}

class $MediaObjectsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          MediaObjects,
          MediaObject,
          $MediaObjectsFilterComposer,
          $MediaObjectsOrderingComposer,
          $MediaObjectsAnnotationComposer,
          $MediaObjectsCreateCompanionBuilder,
          $MediaObjectsUpdateCompanionBuilder,
          (
            MediaObject,
            BaseReferences<_$CatalogDatabase, MediaObjects, MediaObject>,
          ),
          MediaObject,
          PrefetchHooks Function()
        > {
  $MediaObjectsTableManager(_$CatalogDatabase db, MediaObjects table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MediaObjectsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MediaObjectsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MediaObjectsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sha256 = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaObjectsCompanion(
                sha256: sha256,
                bytes: bytes,
                relativePath: relativePath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sha256,
                required int bytes,
                required String relativePath,
                Value<int> rowid = const Value.absent(),
              }) => MediaObjectsCompanion.insert(
                sha256: sha256,
                bytes: bytes,
                relativePath: relativePath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MediaObjects, MediaObject>(table),
                  BaseReferences<_$CatalogDatabase, MediaObjects, MediaObject>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $MediaObjectsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      MediaObjects,
      MediaObject,
      $MediaObjectsFilterComposer,
      $MediaObjectsOrderingComposer,
      $MediaObjectsAnnotationComposer,
      $MediaObjectsCreateCompanionBuilder,
      $MediaObjectsUpdateCompanionBuilder,
      (
        MediaObject,
        BaseReferences<_$CatalogDatabase, MediaObjects, MediaObject>,
      ),
      MediaObject,
      PrefetchHooks Function()
    >;
typedef $ImageVariantsCreateCompanionBuilder = ImageVariantsCompanion Function({
  required String packageId,
  required String imageId,
  required String kind,
  required String uri,
  required String mime,
  required int width,
  required int height,
  required int bytes,
  required String sha256,
  required String changes,
  Value<int> rowid,
});
typedef $ImageVariantsUpdateCompanionBuilder = ImageVariantsCompanion Function({
  Value<String> packageId,
  Value<String> imageId,
  Value<String> kind,
  Value<String> uri,
  Value<String> mime,
  Value<int> width,
  Value<int> height,
  Value<int> bytes,
  Value<String> sha256,
  Value<String> changes,
  Value<int> rowid,
});

final class $ImageVariantsReferences
    extends BaseReferences<_$CatalogDatabase, ImageVariants, ImageVariant> {
  $ImageVariantsReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('image_variants__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ImageVariantsFilterComposer
    extends Composer<_$CatalogDatabase, ImageVariants> {
  $ImageVariantsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changes => $composableBuilder(
    column: $table.changes,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ImageVariantsOrderingComposer
    extends Composer<_$CatalogDatabase, ImageVariants> {
  $ImageVariantsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changes => $composableBuilder(
    column: $table.changes,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ImageVariantsAnnotationComposer
    extends Composer<_$CatalogDatabase, ImageVariants> {
  $ImageVariantsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get imageId =>
      $composableBuilder(column: $table.imageId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get uri =>
      $composableBuilder(column: $table.uri, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get changes =>
      $composableBuilder(column: $table.changes, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ImageVariantsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          ImageVariants,
          ImageVariant,
          $ImageVariantsFilterComposer,
          $ImageVariantsOrderingComposer,
          $ImageVariantsAnnotationComposer,
          $ImageVariantsCreateCompanionBuilder,
          $ImageVariantsUpdateCompanionBuilder,
          (ImageVariant, $ImageVariantsReferences),
          ImageVariant,
          PrefetchHooks Function({bool packageId})
        > {
  $ImageVariantsTableManager(_$CatalogDatabase db, ImageVariants table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ImageVariantsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ImageVariantsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ImageVariantsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> imageId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> uri = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> changes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImageVariantsCompanion(
                packageId: packageId,
                imageId: imageId,
                kind: kind,
                uri: uri,
                mime: mime,
                width: width,
                height: height,
                bytes: bytes,
                sha256: sha256,
                changes: changes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String imageId,
                required String kind,
                required String uri,
                required String mime,
                required int width,
                required int height,
                required int bytes,
                required String sha256,
                required String changes,
                Value<int> rowid = const Value.absent(),
              }) => ImageVariantsCompanion.insert(
                packageId: packageId,
                imageId: imageId,
                kind: kind,
                uri: uri,
                mime: mime,
                width: width,
                height: height,
                bytes: bytes,
                sha256: sha256,
                changes: changes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ImageVariants, ImageVariant>(table),
                  $ImageVariantsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $ImageVariantsReferences
                            ._packageIdTable(db),
                        referencedColumn: $ImageVariantsReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ImageVariantsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      ImageVariants,
      ImageVariant,
      $ImageVariantsFilterComposer,
      $ImageVariantsOrderingComposer,
      $ImageVariantsAnnotationComposer,
      $ImageVariantsCreateCompanionBuilder,
      $ImageVariantsUpdateCompanionBuilder,
      (ImageVariant, $ImageVariantsReferences),
      ImageVariant,
      PrefetchHooks Function({bool packageId})
    >;
typedef $PoiTranslationsCreateCompanionBuilder =
    PoiTranslationsCompanion Function({
      required String packageId,
      required String poiId,
      required String language,
      required String name,
      required String description,
      Value<String?> relevance,
      Value<String?> recommendations,
      Value<String?> visitInfo,
      Value<int> rowid,
    });
typedef $PoiTranslationsUpdateCompanionBuilder =
    PoiTranslationsCompanion Function({
      Value<String> packageId,
      Value<String> poiId,
      Value<String> language,
      Value<String> name,
      Value<String> description,
      Value<String?> relevance,
      Value<String?> recommendations,
      Value<String?> visitInfo,
      Value<int> rowid,
    });

class $PoiTranslationsFilterComposer
    extends Composer<_$CatalogDatabase, PoiTranslations> {
  $PoiTranslationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageId => $composableBuilder(
    column: $table.packageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relevance => $composableBuilder(
    column: $table.relevance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recommendations => $composableBuilder(
    column: $table.recommendations,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitInfo => $composableBuilder(
    column: $table.visitInfo,
    builder: (column) => ColumnFilters(column),
  );
}

class $PoiTranslationsOrderingComposer
    extends Composer<_$CatalogDatabase, PoiTranslations> {
  $PoiTranslationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageId => $composableBuilder(
    column: $table.packageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relevance => $composableBuilder(
    column: $table.relevance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recommendations => $composableBuilder(
    column: $table.recommendations,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitInfo => $composableBuilder(
    column: $table.visitInfo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PoiTranslationsAnnotationComposer
    extends Composer<_$CatalogDatabase, PoiTranslations> {
  $PoiTranslationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageId =>
      $composableBuilder(column: $table.packageId, builder: (column) => column);

  GeneratedColumn<String> get poiId =>
      $composableBuilder(column: $table.poiId, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relevance =>
      $composableBuilder(column: $table.relevance, builder: (column) => column);

  GeneratedColumn<String> get recommendations => $composableBuilder(
    column: $table.recommendations,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visitInfo =>
      $composableBuilder(column: $table.visitInfo, builder: (column) => column);
}

class $PoiTranslationsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          PoiTranslations,
          PoiTranslation,
          $PoiTranslationsFilterComposer,
          $PoiTranslationsOrderingComposer,
          $PoiTranslationsAnnotationComposer,
          $PoiTranslationsCreateCompanionBuilder,
          $PoiTranslationsUpdateCompanionBuilder,
          (
            PoiTranslation,
            BaseReferences<_$CatalogDatabase, PoiTranslations, PoiTranslation>,
          ),
          PoiTranslation,
          PrefetchHooks Function()
        > {
  $PoiTranslationsTableManager(_$CatalogDatabase db, PoiTranslations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PoiTranslationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PoiTranslationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PoiTranslationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> poiId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> relevance = const Value.absent(),
                Value<String?> recommendations = const Value.absent(),
                Value<String?> visitInfo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoiTranslationsCompanion(
                packageId: packageId,
                poiId: poiId,
                language: language,
                name: name,
                description: description,
                relevance: relevance,
                recommendations: recommendations,
                visitInfo: visitInfo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String poiId,
                required String language,
                required String name,
                required String description,
                Value<String?> relevance = const Value.absent(),
                Value<String?> recommendations = const Value.absent(),
                Value<String?> visitInfo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoiTranslationsCompanion.insert(
                packageId: packageId,
                poiId: poiId,
                language: language,
                name: name,
                description: description,
                relevance: relevance,
                recommendations: recommendations,
                visitInfo: visitInfo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PoiTranslations, PoiTranslation>(table),
                  BaseReferences<
                    _$CatalogDatabase,
                    PoiTranslations,
                    PoiTranslation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PoiTranslationsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      PoiTranslations,
      PoiTranslation,
      $PoiTranslationsFilterComposer,
      $PoiTranslationsOrderingComposer,
      $PoiTranslationsAnnotationComposer,
      $PoiTranslationsCreateCompanionBuilder,
      $PoiTranslationsUpdateCompanionBuilder,
      (
        PoiTranslation,
        BaseReferences<_$CatalogDatabase, PoiTranslations, PoiTranslation>,
      ),
      PoiTranslation,
      PrefetchHooks Function()
    >;
typedef $SystemsCreateCompanionBuilder = SystemsCompanion Function({
  required String packageId,
  required String id,
  required String slug,
  required String name,
  required int phase,
  required int active,
  Value<int> rowid,
});
typedef $SystemsUpdateCompanionBuilder = SystemsCompanion Function({
  Value<String> packageId,
  Value<String> id,
  Value<String> slug,
  Value<String> name,
  Value<int> phase,
  Value<int> active,
  Value<int> rowid,
});

final class $SystemsReferences
    extends BaseReferences<_$CatalogDatabase, Systems, System> {
  $SystemsReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('systems__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $SystemsFilterComposer extends Composer<_$CatalogDatabase, Systems> {
  $SystemsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SystemsOrderingComposer extends Composer<_$CatalogDatabase, Systems> {
  $SystemsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SystemsAnnotationComposer extends Composer<_$CatalogDatabase, Systems> {
  $SystemsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<int> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SystemsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Systems,
          System,
          $SystemsFilterComposer,
          $SystemsOrderingComposer,
          $SystemsAnnotationComposer,
          $SystemsCreateCompanionBuilder,
          $SystemsUpdateCompanionBuilder,
          (System, $SystemsReferences),
          System,
          PrefetchHooks Function({bool packageId})
        > {
  $SystemsTableManager(_$CatalogDatabase db, Systems table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SystemsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SystemsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SystemsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> phase = const Value.absent(),
                Value<int> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SystemsCompanion(
                packageId: packageId,
                id: id,
                slug: slug,
                name: name,
                phase: phase,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                required String slug,
                required String name,
                required int phase,
                required int active,
                Value<int> rowid = const Value.absent(),
              }) => SystemsCompanion.insert(
                packageId: packageId,
                id: id,
                slug: slug,
                name: name,
                phase: phase,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Systems, System>(table),
                  $SystemsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $SystemsReferences._packageIdTable(db),
                        referencedColumn: $SystemsReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $SystemsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Systems,
      System,
      $SystemsFilterComposer,
      $SystemsOrderingComposer,
      $SystemsAnnotationComposer,
      $SystemsCreateCompanionBuilder,
      $SystemsUpdateCompanionBuilder,
      (System, $SystemsReferences),
      System,
      PrefetchHooks Function({bool packageId})
    >;
typedef $SectionsCreateCompanionBuilder = SectionsCompanion Function({
  required String packageId,
  required String id,
  required String systemId,
  required String systemSlug,
  required String code,
  required String name,
  required String publication,
  required String operation,
  required String geometryJson,
  Value<int> rowid,
});
typedef $SectionsUpdateCompanionBuilder = SectionsCompanion Function({
  Value<String> packageId,
  Value<String> id,
  Value<String> systemId,
  Value<String> systemSlug,
  Value<String> code,
  Value<String> name,
  Value<String> publication,
  Value<String> operation,
  Value<String> geometryJson,
  Value<int> rowid,
});

final class $SectionsReferences
    extends BaseReferences<_$CatalogDatabase, Sections, Section> {
  $SectionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) => db
      .catalogPackages
      .createAlias('sections__package_id__catalog_packages__package_id');

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $SectionsFilterComposer extends Composer<_$CatalogDatabase, Sections> {
  $SectionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemSlug => $composableBuilder(
    column: $table.systemSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SectionsOrderingComposer extends Composer<_$CatalogDatabase, Sections> {
  $SectionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemId => $composableBuilder(
    column: $table.systemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemSlug => $composableBuilder(
    column: $table.systemSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SectionsAnnotationComposer
    extends Composer<_$CatalogDatabase, Sections> {
  $SectionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get systemId =>
      $composableBuilder(column: $table.systemId, builder: (column) => column);

  GeneratedColumn<String> get systemSlug => $composableBuilder(
    column: $table.systemSlug,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => column,
  );

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SectionsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Sections,
          Section,
          $SectionsFilterComposer,
          $SectionsOrderingComposer,
          $SectionsAnnotationComposer,
          $SectionsCreateCompanionBuilder,
          $SectionsUpdateCompanionBuilder,
          (Section, $SectionsReferences),
          Section,
          PrefetchHooks Function({bool packageId})
        > {
  $SectionsTableManager(_$CatalogDatabase db, Sections table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SectionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SectionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SectionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> systemId = const Value.absent(),
                Value<String> systemSlug = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> publication = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> geometryJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SectionsCompanion(
                packageId: packageId,
                id: id,
                systemId: systemId,
                systemSlug: systemSlug,
                code: code,
                name: name,
                publication: publication,
                operation: operation,
                geometryJson: geometryJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String id,
                required String systemId,
                required String systemSlug,
                required String code,
                required String name,
                required String publication,
                required String operation,
                required String geometryJson,
                Value<int> rowid = const Value.absent(),
              }) => SectionsCompanion.insert(
                packageId: packageId,
                id: id,
                systemId: systemId,
                systemSlug: systemSlug,
                code: code,
                name: name,
                publication: publication,
                operation: operation,
                geometryJson: geometryJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Sections, Section>(table),
                  $SectionsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $SectionsReferences._packageIdTable(
                          db,
                        ),
                        referencedColumn: $SectionsReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $SectionsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Sections,
      Section,
      $SectionsFilterComposer,
      $SectionsOrderingComposer,
      $SectionsAnnotationComposer,
      $SectionsCreateCompanionBuilder,
      $SectionsUpdateCompanionBuilder,
      (Section, $SectionsReferences),
      Section,
      PrefetchHooks Function({bool packageId})
    >;
typedef $SectionStationsCreateCompanionBuilder =
    SectionStationsCompanion Function({
      required String packageId,
      required String sectionId,
      required String stationId,
      required int editorialOrder,
      required String relation,
      required String verification,
      Value<int> rowid,
    });
typedef $SectionStationsUpdateCompanionBuilder =
    SectionStationsCompanion Function({
      Value<String> packageId,
      Value<String> sectionId,
      Value<String> stationId,
      Value<int> editorialOrder,
      Value<String> relation,
      Value<String> verification,
      Value<int> rowid,
    });

final class $SectionStationsReferences
    extends BaseReferences<_$CatalogDatabase, SectionStations, SectionStation> {
  $SectionStationsReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogPackages _packageIdTable(_$CatalogDatabase db) =>
      db.catalogPackages.createAlias(
        'section_stations__package_id__catalog_packages__package_id',
      );

  $CatalogPackagesProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $CatalogPackagesTableManager(
      $_db,
      $_db.catalogPackages,
    ).filter((f) => f.packageId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $SectionStationsFilterComposer
    extends Composer<_$CatalogDatabase, SectionStations> {
  $SectionStationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get editorialOrder => $composableBuilder(
    column: $table.editorialOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relation => $composableBuilder(
    column: $table.relation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogPackagesFilterComposer get packageId {
    final $CatalogPackagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesFilterComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SectionStationsOrderingComposer
    extends Composer<_$CatalogDatabase, SectionStations> {
  $SectionStationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sectionId => $composableBuilder(
    column: $table.sectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get editorialOrder => $composableBuilder(
    column: $table.editorialOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relation => $composableBuilder(
    column: $table.relation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogPackagesOrderingComposer get packageId {
    final $CatalogPackagesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesOrderingComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SectionStationsAnnotationComposer
    extends Composer<_$CatalogDatabase, SectionStations> {
  $SectionStationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sectionId =>
      $composableBuilder(column: $table.sectionId, builder: (column) => column);

  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<int> get editorialOrder => $composableBuilder(
    column: $table.editorialOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relation =>
      $composableBuilder(column: $table.relation, builder: (column) => column);

  GeneratedColumn<String> get verification => $composableBuilder(
    column: $table.verification,
    builder: (column) => column,
  );

  $CatalogPackagesAnnotationComposer get packageId {
    final $CatalogPackagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.catalogPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogPackagesAnnotationComposer(
            $db: $db,
            $table: $db.catalogPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SectionStationsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          SectionStations,
          SectionStation,
          $SectionStationsFilterComposer,
          $SectionStationsOrderingComposer,
          $SectionStationsAnnotationComposer,
          $SectionStationsCreateCompanionBuilder,
          $SectionStationsUpdateCompanionBuilder,
          (SectionStation, $SectionStationsReferences),
          SectionStation,
          PrefetchHooks Function({bool packageId})
        > {
  $SectionStationsTableManager(_$CatalogDatabase db, SectionStations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SectionStationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SectionStationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SectionStationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageId = const Value.absent(),
                Value<String> sectionId = const Value.absent(),
                Value<String> stationId = const Value.absent(),
                Value<int> editorialOrder = const Value.absent(),
                Value<String> relation = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SectionStationsCompanion(
                packageId: packageId,
                sectionId: sectionId,
                stationId: stationId,
                editorialOrder: editorialOrder,
                relation: relation,
                verification: verification,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageId,
                required String sectionId,
                required String stationId,
                required int editorialOrder,
                required String relation,
                required String verification,
                Value<int> rowid = const Value.absent(),
              }) => SectionStationsCompanion.insert(
                packageId: packageId,
                sectionId: sectionId,
                stationId: stationId,
                editorialOrder: editorialOrder,
                relation: relation,
                verification: verification,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SectionStations, SectionStation>(table),
                  $SectionStationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $SectionStationsReferences
                            ._packageIdTable(db),
                        referencedColumn: $SectionStationsReferences
                            ._packageIdTable(db)
                            .packageId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $SectionStationsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      SectionStations,
      SectionStation,
      $SectionStationsFilterComposer,
      $SectionStationsOrderingComposer,
      $SectionStationsAnnotationComposer,
      $SectionStationsCreateCompanionBuilder,
      $SectionStationsUpdateCompanionBuilder,
      (SectionStation, $SectionStationsReferences),
      SectionStation,
      PrefetchHooks Function({bool packageId})
    >;
typedef $CatalogHeadsCreateCompanionBuilder = CatalogHeadsCompanion Function({
  required String scopeKey,
  Value<String?> activePackageId,
  Value<String?> previousPackageId,
  Value<String?> highestActivatedVersion,
  Value<String?> highestActivatedPackageId,
  Value<String?> highestActivatedSha256,
  Value<String?> lastInventoryCheckAt,
  Value<String> inventoryState,
  Value<int> rowid,
});
typedef $CatalogHeadsUpdateCompanionBuilder = CatalogHeadsCompanion Function({
  Value<String> scopeKey,
  Value<String?> activePackageId,
  Value<String?> previousPackageId,
  Value<String?> highestActivatedVersion,
  Value<String?> highestActivatedPackageId,
  Value<String?> highestActivatedSha256,
  Value<String?> lastInventoryCheckAt,
  Value<String> inventoryState,
  Value<int> rowid,
});

final class $CatalogHeadsReferences
    extends BaseReferences<_$CatalogDatabase, CatalogHeads, CatalogHead> {
  $CatalogHeadsReferences(super.$_db, super.$_table, super.$_typedResult);

  static CatalogScopes _scopeKeyTable(_$CatalogDatabase db) => db.catalogScopes
      .createAlias('catalog_heads__scope_key__catalog_scopes__scope_key');

  $CatalogScopesProcessedTableManager get scopeKey {
    final $_column = $_itemColumn<String>('scope_key')!;

    final manager = $CatalogScopesTableManager(
      $_db,
      $_db.catalogScopes,
    ).filter((f) => f.scopeKey.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scopeKeyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CatalogHeadsFilterComposer
    extends Composer<_$CatalogDatabase, CatalogHeads> {
  $CatalogHeadsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get activePackageId => $composableBuilder(
    column: $table.activePackageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousPackageId => $composableBuilder(
    column: $table.previousPackageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get highestActivatedVersion => $composableBuilder(
    column: $table.highestActivatedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get highestActivatedPackageId => $composableBuilder(
    column: $table.highestActivatedPackageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get highestActivatedSha256 => $composableBuilder(
    column: $table.highestActivatedSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastInventoryCheckAt => $composableBuilder(
    column: $table.lastInventoryCheckAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inventoryState => $composableBuilder(
    column: $table.inventoryState,
    builder: (column) => ColumnFilters(column),
  );

  $CatalogScopesFilterComposer get scopeKey {
    final $CatalogScopesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogScopes,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogScopesFilterComposer(
            $db: $db,
            $table: $db.catalogScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CatalogHeadsOrderingComposer
    extends Composer<_$CatalogDatabase, CatalogHeads> {
  $CatalogHeadsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get activePackageId => $composableBuilder(
    column: $table.activePackageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousPackageId => $composableBuilder(
    column: $table.previousPackageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get highestActivatedVersion => $composableBuilder(
    column: $table.highestActivatedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get highestActivatedPackageId => $composableBuilder(
    column: $table.highestActivatedPackageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get highestActivatedSha256 => $composableBuilder(
    column: $table.highestActivatedSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastInventoryCheckAt => $composableBuilder(
    column: $table.lastInventoryCheckAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inventoryState => $composableBuilder(
    column: $table.inventoryState,
    builder: (column) => ColumnOrderings(column),
  );

  $CatalogScopesOrderingComposer get scopeKey {
    final $CatalogScopesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogScopes,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogScopesOrderingComposer(
            $db: $db,
            $table: $db.catalogScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CatalogHeadsAnnotationComposer
    extends Composer<_$CatalogDatabase, CatalogHeads> {
  $CatalogHeadsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get activePackageId => $composableBuilder(
    column: $table.activePackageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousPackageId => $composableBuilder(
    column: $table.previousPackageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get highestActivatedVersion => $composableBuilder(
    column: $table.highestActivatedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get highestActivatedPackageId => $composableBuilder(
    column: $table.highestActivatedPackageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get highestActivatedSha256 => $composableBuilder(
    column: $table.highestActivatedSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastInventoryCheckAt => $composableBuilder(
    column: $table.lastInventoryCheckAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inventoryState => $composableBuilder(
    column: $table.inventoryState,
    builder: (column) => column,
  );

  $CatalogScopesAnnotationComposer get scopeKey {
    final $CatalogScopesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scopeKey,
      referencedTable: $db.catalogScopes,
      getReferencedColumn: (t) => t.scopeKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CatalogScopesAnnotationComposer(
            $db: $db,
            $table: $db.catalogScopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CatalogHeadsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          CatalogHeads,
          CatalogHead,
          $CatalogHeadsFilterComposer,
          $CatalogHeadsOrderingComposer,
          $CatalogHeadsAnnotationComposer,
          $CatalogHeadsCreateCompanionBuilder,
          $CatalogHeadsUpdateCompanionBuilder,
          (CatalogHead, $CatalogHeadsReferences),
          CatalogHead,
          PrefetchHooks Function({bool scopeKey})
        > {
  $CatalogHeadsTableManager(_$CatalogDatabase db, CatalogHeads table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CatalogHeadsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CatalogHeadsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CatalogHeadsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scopeKey = const Value.absent(),
                Value<String?> activePackageId = const Value.absent(),
                Value<String?> previousPackageId = const Value.absent(),
                Value<String?> highestActivatedVersion = const Value.absent(),
                Value<String?> highestActivatedPackageId = const Value.absent(),
                Value<String?> highestActivatedSha256 = const Value.absent(),
                Value<String?> lastInventoryCheckAt = const Value.absent(),
                Value<String> inventoryState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogHeadsCompanion(
                scopeKey: scopeKey,
                activePackageId: activePackageId,
                previousPackageId: previousPackageId,
                highestActivatedVersion: highestActivatedVersion,
                highestActivatedPackageId: highestActivatedPackageId,
                highestActivatedSha256: highestActivatedSha256,
                lastInventoryCheckAt: lastInventoryCheckAt,
                inventoryState: inventoryState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scopeKey,
                Value<String?> activePackageId = const Value.absent(),
                Value<String?> previousPackageId = const Value.absent(),
                Value<String?> highestActivatedVersion = const Value.absent(),
                Value<String?> highestActivatedPackageId = const Value.absent(),
                Value<String?> highestActivatedSha256 = const Value.absent(),
                Value<String?> lastInventoryCheckAt = const Value.absent(),
                Value<String> inventoryState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogHeadsCompanion.insert(
                scopeKey: scopeKey,
                activePackageId: activePackageId,
                previousPackageId: previousPackageId,
                highestActivatedVersion: highestActivatedVersion,
                highestActivatedPackageId: highestActivatedPackageId,
                highestActivatedSha256: highestActivatedSha256,
                lastInventoryCheckAt: lastInventoryCheckAt,
                inventoryState: inventoryState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CatalogHeads, CatalogHead>(table),
                  $CatalogHeadsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scopeKey = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (scopeKey) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.scopeKey,
                        referencedTable: $CatalogHeadsReferences._scopeKeyTable(
                          db,
                        ),
                        referencedColumn: $CatalogHeadsReferences
                            ._scopeKeyTable(db)
                            .scopeKey,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $CatalogHeadsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      CatalogHeads,
      CatalogHead,
      $CatalogHeadsFilterComposer,
      $CatalogHeadsOrderingComposer,
      $CatalogHeadsAnnotationComposer,
      $CatalogHeadsCreateCompanionBuilder,
      $CatalogHeadsUpdateCompanionBuilder,
      (CatalogHead, $CatalogHeadsReferences),
      CatalogHead,
      PrefetchHooks Function({bool scopeKey})
    >;

class $CatalogDatabaseManager {
  final _$CatalogDatabase _db;
  $CatalogDatabaseManager(this._db);
  $CatalogScopesTableManager get catalogScopes =>
      $CatalogScopesTableManager(_db, _db.catalogScopes);
  $CatalogPackagesTableManager get catalogPackages =>
      $CatalogPackagesTableManager(_db, _db.catalogPackages);
  $CategoriesTableManager get categories =>
      $CategoriesTableManager(_db, _db.categories);
  $StatesTableManager get states => $StatesTableManager(_db, _db.states);
  $MunicipalitiesTableManager get municipalities =>
      $MunicipalitiesTableManager(_db, _db.municipalities);
  $PoisTableManager get pois => $PoisTableManager(_db, _db.pois);
  $StationsTableManager get stations =>
      $StationsTableManager(_db, _db.stations);
  $PoiStationDistancesTableManager get poiStationDistances =>
      $PoiStationDistancesTableManager(_db, _db.poiStationDistances);
  $PoiSourcesTableManager get poiSources =>
      $PoiSourcesTableManager(_db, _db.poiSources);
  $PoiImagesTableManager get poiImages =>
      $PoiImagesTableManager(_db, _db.poiImages);
  $MediaObjectsTableManager get mediaObjects =>
      $MediaObjectsTableManager(_db, _db.mediaObjects);
  $ImageVariantsTableManager get imageVariants =>
      $ImageVariantsTableManager(_db, _db.imageVariants);
  $PoiTranslationsTableManager get poiTranslations =>
      $PoiTranslationsTableManager(_db, _db.poiTranslations);
  $SystemsTableManager get systems => $SystemsTableManager(_db, _db.systems);
  $SectionsTableManager get sections =>
      $SectionsTableManager(_db, _db.sections);
  $SectionStationsTableManager get sectionStations =>
      $SectionStationsTableManager(_db, _db.sectionStations);
  $CatalogHeadsTableManager get catalogHeads =>
      $CatalogHeadsTableManager(_db, _db.catalogHeads);
}
