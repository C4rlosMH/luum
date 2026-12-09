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
    $customConstraints: 'NOT NULL CHECK (schema_version = 1)',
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

abstract class _$CatalogDatabase extends GeneratedDatabase {
  _$CatalogDatabase(QueryExecutor e) : super(e);
  $CatalogDatabaseManager get managers => $CatalogDatabaseManager(this);
  late final CatalogScopes catalogScopes = CatalogScopes(this);
  late final CatalogPackages catalogPackages = CatalogPackages(this);
  late final States states = States(this);
  late final Municipalities municipalities = Municipalities(this);
  late final Index municipalitiesByState = Index(
    'municipalities_by_state',
    'CREATE INDEX municipalities_by_state ON municipalities (package_id, state_id)',
  );
  late final Index catalogScopesSystemUnique = Index(
    'catalog_scopes_system_unique',
    'CREATE UNIQUE INDEX catalog_scopes_system_unique ON catalog_scopes (system_id) WHERE section_id IS NULL',
  );
  late final CatalogHeads catalogHeads = CatalogHeads(this);
  late final MediaObjects mediaObjects = MediaObjects(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    catalogScopes,
    catalogPackages,
    states,
    municipalities,
    municipalitiesByState,
    catalogScopesSystemUnique,
    catalogHeads,
    mediaObjects,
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
            bool statesRefs,
            bool municipalitiesRefs,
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
                statesRefs = false,
                municipalitiesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (statesRefs) db.states,
                    if (municipalitiesRefs) db.municipalities,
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
        bool statesRefs,
        bool municipalitiesRefs,
      })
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

class $CatalogDatabaseManager {
  final _$CatalogDatabase _db;
  $CatalogDatabaseManager(this._db);
  $CatalogScopesTableManager get catalogScopes =>
      $CatalogScopesTableManager(_db, _db.catalogScopes);
  $CatalogPackagesTableManager get catalogPackages =>
      $CatalogPackagesTableManager(_db, _db.catalogPackages);
  $StatesTableManager get states => $StatesTableManager(_db, _db.states);
  $MunicipalitiesTableManager get municipalities =>
      $MunicipalitiesTableManager(_db, _db.municipalities);
  $CatalogHeadsTableManager get catalogHeads =>
      $CatalogHeadsTableManager(_db, _db.catalogHeads);
  $MediaObjectsTableManager get mediaObjects =>
      $MediaObjectsTableManager(_db, _db.mediaObjects);
}
