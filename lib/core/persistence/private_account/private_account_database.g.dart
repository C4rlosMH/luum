// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'private_account_database.dart';

// ignore_for_file: type=lint
class ItineraryDrafts extends Table
    with TableInfo<ItineraryDrafts, ItineraryDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ItineraryDrafts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 160)',
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (start_date IS NULL OR length(start_date) = 10)',
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (end_date IS NULL OR length(end_date) = 10)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, startDate, endDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItineraryDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItineraryDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItineraryDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
    );
  }

  @override
  ItineraryDrafts createAlias(String alias) {
    return ItineraryDrafts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(start_date IS NULL OR end_date IS NULL OR start_date <= end_date)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ItineraryDraft extends DataClass implements Insertable<ItineraryDraft> {
  final String id;
  final String name;
  final String? startDate;
  final String? endDate;
  const ItineraryDraft({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    return map;
  }

  ItineraryDraftsCompanion toCompanion(bool nullToAbsent) {
    return ItineraryDraftsCompanion(
      id: Value(id),
      name: Value(name),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
    );
  }

  factory ItineraryDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItineraryDraft(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startDate: serializer.fromJson<String?>(json['start_date']),
      endDate: serializer.fromJson<String?>(json['end_date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'start_date': serializer.toJson<String?>(startDate),
      'end_date': serializer.toJson<String?>(endDate),
    };
  }

  ItineraryDraft copyWith({
    String? id,
    String? name,
    Value<String?> startDate = const Value.absent(),
    Value<String?> endDate = const Value.absent(),
  }) => ItineraryDraft(
    id: id ?? this.id,
    name: name ?? this.name,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
  );
  ItineraryDraft copyWithCompanion(ItineraryDraftsCompanion data) {
    return ItineraryDraft(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryDraft(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, startDate, endDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItineraryDraft &&
          other.id == this.id &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class ItineraryDraftsCompanion extends UpdateCompanion<ItineraryDraft> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> startDate;
  final Value<String?> endDate;
  final Value<int> rowid;
  const ItineraryDraftsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItineraryDraftsCompanion.insert({
    required String id,
    required String name,
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<ItineraryDraft> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItineraryDraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? startDate,
    Value<String?>? endDate,
    Value<int>? rowid,
  }) {
    return ItineraryDraftsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryDraftsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class RecoveredItineraryReferences extends Table
    with TableInfo<RecoveredItineraryReferences, RecoveredItineraryReference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  RecoveredItineraryReferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES itinerary_drafts(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE CHECK (length(remote_id) = 36)',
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
    $customConstraints: 'NOT NULL CHECK (length(version) BETWEEN 1 AND 19 AND version NOT GLOB \'*[^0-9]*\' AND substr(version, 1, 1) <> \'0\' AND(length(version) < 19 OR version < \'9223372036854775807\'))',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 262144)',
  );
  @override
  List<GeneratedColumn> get $columns => [draftId, remoteId, version, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recovered_itinerary_references';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecoveredItineraryReference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {draftId};
  @override
  RecoveredItineraryReference map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecoveredItineraryReference(
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  RecoveredItineraryReferences createAlias(String alias) {
    return RecoveredItineraryReferences(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['CHECK(draft_id <> remote_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class RecoveredItineraryReference extends DataClass
    implements Insertable<RecoveredItineraryReference> {
  final String draftId;
  final String remoteId;
  final String version;
  final String payload;
  const RecoveredItineraryReference({
    required this.draftId,
    required this.remoteId,
    required this.version,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['draft_id'] = Variable<String>(draftId);
    map['remote_id'] = Variable<String>(remoteId);
    map['version'] = Variable<String>(version);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  RecoveredItineraryReferencesCompanion toCompanion(bool nullToAbsent) {
    return RecoveredItineraryReferencesCompanion(
      draftId: Value(draftId),
      remoteId: Value(remoteId),
      version: Value(version),
      payload: Value(payload),
    );
  }

  factory RecoveredItineraryReference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecoveredItineraryReference(
      draftId: serializer.fromJson<String>(json['draft_id']),
      remoteId: serializer.fromJson<String>(json['remote_id']),
      version: serializer.fromJson<String>(json['version']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'draft_id': serializer.toJson<String>(draftId),
      'remote_id': serializer.toJson<String>(remoteId),
      'version': serializer.toJson<String>(version),
      'payload': serializer.toJson<String>(payload),
    };
  }

  RecoveredItineraryReference copyWith({
    String? draftId,
    String? remoteId,
    String? version,
    String? payload,
  }) => RecoveredItineraryReference(
    draftId: draftId ?? this.draftId,
    remoteId: remoteId ?? this.remoteId,
    version: version ?? this.version,
    payload: payload ?? this.payload,
  );
  RecoveredItineraryReference copyWithCompanion(
    RecoveredItineraryReferencesCompanion data,
  ) {
    return RecoveredItineraryReference(
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      version: data.version.present ? data.version.value : this.version,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecoveredItineraryReference(')
          ..write('draftId: $draftId, ')
          ..write('remoteId: $remoteId, ')
          ..write('version: $version, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(draftId, remoteId, version, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecoveredItineraryReference &&
          other.draftId == this.draftId &&
          other.remoteId == this.remoteId &&
          other.version == this.version &&
          other.payload == this.payload);
}

class RecoveredItineraryReferencesCompanion
    extends UpdateCompanion<RecoveredItineraryReference> {
  final Value<String> draftId;
  final Value<String> remoteId;
  final Value<String> version;
  final Value<String> payload;
  final Value<int> rowid;
  const RecoveredItineraryReferencesCompanion({
    this.draftId = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.version = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecoveredItineraryReferencesCompanion.insert({
    required String draftId,
    required String remoteId,
    required String version,
    required String payload,
    this.rowid = const Value.absent(),
  }) : draftId = Value(draftId),
       remoteId = Value(remoteId),
       version = Value(version),
       payload = Value(payload);
  static Insertable<RecoveredItineraryReference> custom({
    Expression<String>? draftId,
    Expression<String>? remoteId,
    Expression<String>? version,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (draftId != null) 'draft_id': draftId,
      if (remoteId != null) 'remote_id': remoteId,
      if (version != null) 'version': version,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecoveredItineraryReferencesCompanion copyWith({
    Value<String>? draftId,
    Value<String>? remoteId,
    Value<String>? version,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return RecoveredItineraryReferencesCompanion(
      draftId: draftId ?? this.draftId,
      remoteId: remoteId ?? this.remoteId,
      version: version ?? this.version,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecoveredItineraryReferencesCompanion(')
          ..write('draftId: $draftId, ')
          ..write('remoteId: $remoteId, ')
          ..write('version: $version, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PendingItineraryReplaces extends Table
    with TableInfo<PendingItineraryReplaces, PendingItineraryReplace> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PendingItineraryReplaces(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY CHECK (length(operation_id) = 36)',
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL UNIQUE REFERENCES itinerary_drafts(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 65536)',
  );
  @override
  List<GeneratedColumn> get $columns => [operationId, draftId, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_itinerary_replaces';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingItineraryReplace> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  PendingItineraryReplace map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingItineraryReplace(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  PendingItineraryReplaces createAlias(String alias) {
    return PendingItineraryReplaces(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(operation_id <> draft_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PendingItineraryReplace extends DataClass
    implements Insertable<PendingItineraryReplace> {
  final String operationId;
  final String draftId;
  final String payload;
  const PendingItineraryReplace({
    required this.operationId,
    required this.draftId,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['draft_id'] = Variable<String>(draftId);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  PendingItineraryReplacesCompanion toCompanion(bool nullToAbsent) {
    return PendingItineraryReplacesCompanion(
      operationId: Value(operationId),
      draftId: Value(draftId),
      payload: Value(payload),
    );
  }

  factory PendingItineraryReplace.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingItineraryReplace(
      operationId: serializer.fromJson<String>(json['operation_id']),
      draftId: serializer.fromJson<String>(json['draft_id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operation_id': serializer.toJson<String>(operationId),
      'draft_id': serializer.toJson<String>(draftId),
      'payload': serializer.toJson<String>(payload),
    };
  }

  PendingItineraryReplace copyWith({
    String? operationId,
    String? draftId,
    String? payload,
  }) => PendingItineraryReplace(
    operationId: operationId ?? this.operationId,
    draftId: draftId ?? this.draftId,
    payload: payload ?? this.payload,
  );
  PendingItineraryReplace copyWithCompanion(
    PendingItineraryReplacesCompanion data,
  ) {
    return PendingItineraryReplace(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingItineraryReplace(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(operationId, draftId, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingItineraryReplace &&
          other.operationId == this.operationId &&
          other.draftId == this.draftId &&
          other.payload == this.payload);
}

class PendingItineraryReplacesCompanion
    extends UpdateCompanion<PendingItineraryReplace> {
  final Value<String> operationId;
  final Value<String> draftId;
  final Value<String> payload;
  final Value<int> rowid;
  const PendingItineraryReplacesCompanion({
    this.operationId = const Value.absent(),
    this.draftId = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingItineraryReplacesCompanion.insert({
    required String operationId,
    required String draftId,
    required String payload,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       draftId = Value(draftId),
       payload = Value(payload);
  static Insertable<PendingItineraryReplace> custom({
    Expression<String>? operationId,
    Expression<String>? draftId,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (draftId != null) 'draft_id': draftId,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingItineraryReplacesCompanion copyWith({
    Value<String>? operationId,
    Value<String>? draftId,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return PendingItineraryReplacesCompanion(
      operationId: operationId ?? this.operationId,
      draftId: draftId ?? this.draftId,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingItineraryReplacesCompanion(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ConfirmedItineraryReplaces extends Table
    with TableInfo<ConfirmedItineraryReplaces, ConfirmedItineraryReplace> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ConfirmedItineraryReplaces(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY CHECK (length(operation_id) = 36)',
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL UNIQUE REFERENCES itinerary_drafts(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _replayedMeta = const VerificationMeta(
    'replayed',
  );
  late final GeneratedColumn<int> replayed = GeneratedColumn<int>(
    'replayed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (replayed IN (0, 1))',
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
    $customConstraints: 'NOT NULL CHECK (length(version) BETWEEN 1 AND 19 AND version NOT GLOB \'*[^0-9]*\' AND substr(version, 1, 1) <> \'0\' AND version <> \'1\' AND(length(version) < 19 OR version <= \'9223372036854775807\'))',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 65536)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    operationId,
    draftId,
    replayed,
    version,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'confirmed_itinerary_replaces';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfirmedItineraryReplace> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('replayed')) {
      context.handle(
        _replayedMeta,
        replayed.isAcceptableOrUnknown(data['replayed']!, _replayedMeta),
      );
    } else if (isInserting) {
      context.missing(_replayedMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  ConfirmedItineraryReplace map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfirmedItineraryReplace(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      replayed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}replayed'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  ConfirmedItineraryReplaces createAlias(String alias) {
    return ConfirmedItineraryReplaces(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(operation_id <> draft_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ConfirmedItineraryReplace extends DataClass
    implements Insertable<ConfirmedItineraryReplace> {
  final String operationId;
  final String draftId;
  final int replayed;
  final String version;
  final String payload;
  const ConfirmedItineraryReplace({
    required this.operationId,
    required this.draftId,
    required this.replayed,
    required this.version,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['draft_id'] = Variable<String>(draftId);
    map['replayed'] = Variable<int>(replayed);
    map['version'] = Variable<String>(version);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ConfirmedItineraryReplacesCompanion toCompanion(bool nullToAbsent) {
    return ConfirmedItineraryReplacesCompanion(
      operationId: Value(operationId),
      draftId: Value(draftId),
      replayed: Value(replayed),
      version: Value(version),
      payload: Value(payload),
    );
  }

  factory ConfirmedItineraryReplace.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfirmedItineraryReplace(
      operationId: serializer.fromJson<String>(json['operation_id']),
      draftId: serializer.fromJson<String>(json['draft_id']),
      replayed: serializer.fromJson<int>(json['replayed']),
      version: serializer.fromJson<String>(json['version']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operation_id': serializer.toJson<String>(operationId),
      'draft_id': serializer.toJson<String>(draftId),
      'replayed': serializer.toJson<int>(replayed),
      'version': serializer.toJson<String>(version),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ConfirmedItineraryReplace copyWith({
    String? operationId,
    String? draftId,
    int? replayed,
    String? version,
    String? payload,
  }) => ConfirmedItineraryReplace(
    operationId: operationId ?? this.operationId,
    draftId: draftId ?? this.draftId,
    replayed: replayed ?? this.replayed,
    version: version ?? this.version,
    payload: payload ?? this.payload,
  );
  ConfirmedItineraryReplace copyWithCompanion(
    ConfirmedItineraryReplacesCompanion data,
  ) {
    return ConfirmedItineraryReplace(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      replayed: data.replayed.present ? data.replayed.value : this.replayed,
      version: data.version.present ? data.version.value : this.version,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfirmedItineraryReplace(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('replayed: $replayed, ')
          ..write('version: $version, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(operationId, draftId, replayed, version, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfirmedItineraryReplace &&
          other.operationId == this.operationId &&
          other.draftId == this.draftId &&
          other.replayed == this.replayed &&
          other.version == this.version &&
          other.payload == this.payload);
}

class ConfirmedItineraryReplacesCompanion
    extends UpdateCompanion<ConfirmedItineraryReplace> {
  final Value<String> operationId;
  final Value<String> draftId;
  final Value<int> replayed;
  final Value<String> version;
  final Value<String> payload;
  final Value<int> rowid;
  const ConfirmedItineraryReplacesCompanion({
    this.operationId = const Value.absent(),
    this.draftId = const Value.absent(),
    this.replayed = const Value.absent(),
    this.version = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConfirmedItineraryReplacesCompanion.insert({
    required String operationId,
    required String draftId,
    required int replayed,
    required String version,
    required String payload,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       draftId = Value(draftId),
       replayed = Value(replayed),
       version = Value(version),
       payload = Value(payload);
  static Insertable<ConfirmedItineraryReplace> custom({
    Expression<String>? operationId,
    Expression<String>? draftId,
    Expression<int>? replayed,
    Expression<String>? version,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (draftId != null) 'draft_id': draftId,
      if (replayed != null) 'replayed': replayed,
      if (version != null) 'version': version,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConfirmedItineraryReplacesCompanion copyWith({
    Value<String>? operationId,
    Value<String>? draftId,
    Value<int>? replayed,
    Value<String>? version,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ConfirmedItineraryReplacesCompanion(
      operationId: operationId ?? this.operationId,
      draftId: draftId ?? this.draftId,
      replayed: replayed ?? this.replayed,
      version: version ?? this.version,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (replayed.present) {
      map['replayed'] = Variable<int>(replayed.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfirmedItineraryReplacesCompanion(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('replayed: $replayed, ')
          ..write('version: $version, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PendingItineraryCreates extends Table
    with TableInfo<PendingItineraryCreates, PendingItineraryCreate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PendingItineraryCreates(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY CHECK (length(operation_id) = 36)',
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL UNIQUE REFERENCES itinerary_drafts(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 65536)',
  );
  @override
  List<GeneratedColumn> get $columns => [operationId, draftId, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_itinerary_creates';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingItineraryCreate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  PendingItineraryCreate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingItineraryCreate(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  PendingItineraryCreates createAlias(String alias) {
    return PendingItineraryCreates(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(operation_id <> draft_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PendingItineraryCreate extends DataClass
    implements Insertable<PendingItineraryCreate> {
  final String operationId;
  final String draftId;
  final String payload;
  const PendingItineraryCreate({
    required this.operationId,
    required this.draftId,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['draft_id'] = Variable<String>(draftId);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  PendingItineraryCreatesCompanion toCompanion(bool nullToAbsent) {
    return PendingItineraryCreatesCompanion(
      operationId: Value(operationId),
      draftId: Value(draftId),
      payload: Value(payload),
    );
  }

  factory PendingItineraryCreate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingItineraryCreate(
      operationId: serializer.fromJson<String>(json['operation_id']),
      draftId: serializer.fromJson<String>(json['draft_id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operation_id': serializer.toJson<String>(operationId),
      'draft_id': serializer.toJson<String>(draftId),
      'payload': serializer.toJson<String>(payload),
    };
  }

  PendingItineraryCreate copyWith({
    String? operationId,
    String? draftId,
    String? payload,
  }) => PendingItineraryCreate(
    operationId: operationId ?? this.operationId,
    draftId: draftId ?? this.draftId,
    payload: payload ?? this.payload,
  );
  PendingItineraryCreate copyWithCompanion(
    PendingItineraryCreatesCompanion data,
  ) {
    return PendingItineraryCreate(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingItineraryCreate(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(operationId, draftId, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingItineraryCreate &&
          other.operationId == this.operationId &&
          other.draftId == this.draftId &&
          other.payload == this.payload);
}

class PendingItineraryCreatesCompanion
    extends UpdateCompanion<PendingItineraryCreate> {
  final Value<String> operationId;
  final Value<String> draftId;
  final Value<String> payload;
  final Value<int> rowid;
  const PendingItineraryCreatesCompanion({
    this.operationId = const Value.absent(),
    this.draftId = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingItineraryCreatesCompanion.insert({
    required String operationId,
    required String draftId,
    required String payload,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       draftId = Value(draftId),
       payload = Value(payload);
  static Insertable<PendingItineraryCreate> custom({
    Expression<String>? operationId,
    Expression<String>? draftId,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (draftId != null) 'draft_id': draftId,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingItineraryCreatesCompanion copyWith({
    Value<String>? operationId,
    Value<String>? draftId,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return PendingItineraryCreatesCompanion(
      operationId: operationId ?? this.operationId,
      draftId: draftId ?? this.draftId,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingItineraryCreatesCompanion(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ConfirmedItineraryCreates extends Table
    with TableInfo<ConfirmedItineraryCreates, ConfirmedItineraryCreate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ConfirmedItineraryCreates(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY CHECK (length(operation_id) = 36)',
  );
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL UNIQUE REFERENCES itinerary_drafts(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE CHECK (length(remote_id) = 36)',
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
    $customConstraints: 'NOT NULL CHECK (version = \'1\')',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 65536)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    operationId,
    draftId,
    remoteId,
    version,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'confirmed_itinerary_creates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfirmedItineraryCreate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  ConfirmedItineraryCreate map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfirmedItineraryCreate(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  ConfirmedItineraryCreates createAlias(String alias) {
    return ConfirmedItineraryCreates(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(operation_id <> draft_id AND remote_id <> draft_id AND remote_id <> operation_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ConfirmedItineraryCreate extends DataClass
    implements Insertable<ConfirmedItineraryCreate> {
  final String operationId;
  final String draftId;
  final String remoteId;
  final String version;
  final String payload;
  const ConfirmedItineraryCreate({
    required this.operationId,
    required this.draftId,
    required this.remoteId,
    required this.version,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['draft_id'] = Variable<String>(draftId);
    map['remote_id'] = Variable<String>(remoteId);
    map['version'] = Variable<String>(version);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ConfirmedItineraryCreatesCompanion toCompanion(bool nullToAbsent) {
    return ConfirmedItineraryCreatesCompanion(
      operationId: Value(operationId),
      draftId: Value(draftId),
      remoteId: Value(remoteId),
      version: Value(version),
      payload: Value(payload),
    );
  }

  factory ConfirmedItineraryCreate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfirmedItineraryCreate(
      operationId: serializer.fromJson<String>(json['operation_id']),
      draftId: serializer.fromJson<String>(json['draft_id']),
      remoteId: serializer.fromJson<String>(json['remote_id']),
      version: serializer.fromJson<String>(json['version']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operation_id': serializer.toJson<String>(operationId),
      'draft_id': serializer.toJson<String>(draftId),
      'remote_id': serializer.toJson<String>(remoteId),
      'version': serializer.toJson<String>(version),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ConfirmedItineraryCreate copyWith({
    String? operationId,
    String? draftId,
    String? remoteId,
    String? version,
    String? payload,
  }) => ConfirmedItineraryCreate(
    operationId: operationId ?? this.operationId,
    draftId: draftId ?? this.draftId,
    remoteId: remoteId ?? this.remoteId,
    version: version ?? this.version,
    payload: payload ?? this.payload,
  );
  ConfirmedItineraryCreate copyWithCompanion(
    ConfirmedItineraryCreatesCompanion data,
  ) {
    return ConfirmedItineraryCreate(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      version: data.version.present ? data.version.value : this.version,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfirmedItineraryCreate(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('remoteId: $remoteId, ')
          ..write('version: $version, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(operationId, draftId, remoteId, version, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfirmedItineraryCreate &&
          other.operationId == this.operationId &&
          other.draftId == this.draftId &&
          other.remoteId == this.remoteId &&
          other.version == this.version &&
          other.payload == this.payload);
}

class ConfirmedItineraryCreatesCompanion
    extends UpdateCompanion<ConfirmedItineraryCreate> {
  final Value<String> operationId;
  final Value<String> draftId;
  final Value<String> remoteId;
  final Value<String> version;
  final Value<String> payload;
  final Value<int> rowid;
  const ConfirmedItineraryCreatesCompanion({
    this.operationId = const Value.absent(),
    this.draftId = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.version = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConfirmedItineraryCreatesCompanion.insert({
    required String operationId,
    required String draftId,
    required String remoteId,
    required String version,
    required String payload,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       draftId = Value(draftId),
       remoteId = Value(remoteId),
       version = Value(version),
       payload = Value(payload);
  static Insertable<ConfirmedItineraryCreate> custom({
    Expression<String>? operationId,
    Expression<String>? draftId,
    Expression<String>? remoteId,
    Expression<String>? version,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (draftId != null) 'draft_id': draftId,
      if (remoteId != null) 'remote_id': remoteId,
      if (version != null) 'version': version,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConfirmedItineraryCreatesCompanion copyWith({
    Value<String>? operationId,
    Value<String>? draftId,
    Value<String>? remoteId,
    Value<String>? version,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ConfirmedItineraryCreatesCompanion(
      operationId: operationId ?? this.operationId,
      draftId: draftId ?? this.draftId,
      remoteId: remoteId ?? this.remoteId,
      version: version ?? this.version,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfirmedItineraryCreatesCompanion(')
          ..write('operationId: $operationId, ')
          ..write('draftId: $draftId, ')
          ..write('remoteId: $remoteId, ')
          ..write('version: $version, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ItineraryDraftStops extends Table
    with TableInfo<ItineraryDraftStops, ItineraryDraftStop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ItineraryDraftStops(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES itinerary_drafts(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (position BETWEEN 0 AND 99)',
  );
  static const VerificationMeta _poiIdMeta = const VerificationMeta('poiId');
  late final GeneratedColumn<String> poiId = GeneratedColumn<String>(
    'poi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(poi_id) = 36)',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 300)',
  );
  @override
  List<GeneratedColumn> get $columns => [draftId, position, poiId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_draft_stops';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItineraryDraftStop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('poi_id')) {
      context.handle(
        _poiIdMeta,
        poiId.isAcceptableOrUnknown(data['poi_id']!, _poiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_poiIdMeta);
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
  Set<GeneratedColumn> get $primaryKey => {draftId, position};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {draftId, poiId},
  ];
  @override
  ItineraryDraftStop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItineraryDraftStop(
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      poiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poi_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  ItineraryDraftStops createAlias(String alias) {
    return ItineraryDraftStops(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(draft_id, position)',
    'UNIQUE(draft_id, poi_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ItineraryDraftStop extends DataClass
    implements Insertable<ItineraryDraftStop> {
  final String draftId;
  final int position;
  final String poiId;
  final String name;
  const ItineraryDraftStop({
    required this.draftId,
    required this.position,
    required this.poiId,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['draft_id'] = Variable<String>(draftId);
    map['position'] = Variable<int>(position);
    map['poi_id'] = Variable<String>(poiId);
    map['name'] = Variable<String>(name);
    return map;
  }

  ItineraryDraftStopsCompanion toCompanion(bool nullToAbsent) {
    return ItineraryDraftStopsCompanion(
      draftId: Value(draftId),
      position: Value(position),
      poiId: Value(poiId),
      name: Value(name),
    );
  }

  factory ItineraryDraftStop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItineraryDraftStop(
      draftId: serializer.fromJson<String>(json['draft_id']),
      position: serializer.fromJson<int>(json['position']),
      poiId: serializer.fromJson<String>(json['poi_id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'draft_id': serializer.toJson<String>(draftId),
      'position': serializer.toJson<int>(position),
      'poi_id': serializer.toJson<String>(poiId),
      'name': serializer.toJson<String>(name),
    };
  }

  ItineraryDraftStop copyWith({
    String? draftId,
    int? position,
    String? poiId,
    String? name,
  }) => ItineraryDraftStop(
    draftId: draftId ?? this.draftId,
    position: position ?? this.position,
    poiId: poiId ?? this.poiId,
    name: name ?? this.name,
  );
  ItineraryDraftStop copyWithCompanion(ItineraryDraftStopsCompanion data) {
    return ItineraryDraftStop(
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      position: data.position.present ? data.position.value : this.position,
      poiId: data.poiId.present ? data.poiId.value : this.poiId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryDraftStop(')
          ..write('draftId: $draftId, ')
          ..write('position: $position, ')
          ..write('poiId: $poiId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(draftId, position, poiId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItineraryDraftStop &&
          other.draftId == this.draftId &&
          other.position == this.position &&
          other.poiId == this.poiId &&
          other.name == this.name);
}

class ItineraryDraftStopsCompanion extends UpdateCompanion<ItineraryDraftStop> {
  final Value<String> draftId;
  final Value<int> position;
  final Value<String> poiId;
  final Value<String> name;
  final Value<int> rowid;
  const ItineraryDraftStopsCompanion({
    this.draftId = const Value.absent(),
    this.position = const Value.absent(),
    this.poiId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItineraryDraftStopsCompanion.insert({
    required String draftId,
    required int position,
    required String poiId,
    required String name,
    this.rowid = const Value.absent(),
  }) : draftId = Value(draftId),
       position = Value(position),
       poiId = Value(poiId),
       name = Value(name);
  static Insertable<ItineraryDraftStop> custom({
    Expression<String>? draftId,
    Expression<int>? position,
    Expression<String>? poiId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (draftId != null) 'draft_id': draftId,
      if (position != null) 'position': position,
      if (poiId != null) 'poi_id': poiId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItineraryDraftStopsCompanion copyWith({
    Value<String>? draftId,
    Value<int>? position,
    Value<String>? poiId,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return ItineraryDraftStopsCompanion(
      draftId: draftId ?? this.draftId,
      position: position ?? this.position,
      poiId: poiId ?? this.poiId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (poiId.present) {
      map['poi_id'] = Variable<String>(poiId.value);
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
    return (StringBuffer('ItineraryDraftStopsCompanion(')
          ..write('draftId: $draftId, ')
          ..write('position: $position, ')
          ..write('poiId: $poiId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PrivateOwner extends Table
    with TableInfo<PrivateOwner, PrivateOwnerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PrivateOwner(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (slot = 1)',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _hasSnapshotMeta = const VerificationMeta(
    'hasSnapshot',
  );
  late final GeneratedColumn<int> hasSnapshot = GeneratedColumn<int>(
    'has_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (has_snapshot IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [slot, accountId, hasSnapshot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'private_owner';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrivateOwnerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('has_snapshot')) {
      context.handle(
        _hasSnapshotMeta,
        hasSnapshot.isAcceptableOrUnknown(
          data['has_snapshot']!,
          _hasSnapshotMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  PrivateOwnerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrivateOwnerData(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      hasSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}has_snapshot'],
      )!,
    );
  }

  @override
  PrivateOwner createAlias(String alias) {
    return PrivateOwner(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PrivateOwnerData extends DataClass
    implements Insertable<PrivateOwnerData> {
  final int slot;
  final String accountId;
  final int hasSnapshot;
  const PrivateOwnerData({
    required this.slot,
    required this.accountId,
    required this.hasSnapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['account_id'] = Variable<String>(accountId);
    map['has_snapshot'] = Variable<int>(hasSnapshot);
    return map;
  }

  PrivateOwnerCompanion toCompanion(bool nullToAbsent) {
    return PrivateOwnerCompanion(
      slot: Value(slot),
      accountId: Value(accountId),
      hasSnapshot: Value(hasSnapshot),
    );
  }

  factory PrivateOwnerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrivateOwnerData(
      slot: serializer.fromJson<int>(json['slot']),
      accountId: serializer.fromJson<String>(json['account_id']),
      hasSnapshot: serializer.fromJson<int>(json['has_snapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'account_id': serializer.toJson<String>(accountId),
      'has_snapshot': serializer.toJson<int>(hasSnapshot),
    };
  }

  PrivateOwnerData copyWith({int? slot, String? accountId, int? hasSnapshot}) =>
      PrivateOwnerData(
        slot: slot ?? this.slot,
        accountId: accountId ?? this.accountId,
        hasSnapshot: hasSnapshot ?? this.hasSnapshot,
      );
  PrivateOwnerData copyWithCompanion(PrivateOwnerCompanion data) {
    return PrivateOwnerData(
      slot: data.slot.present ? data.slot.value : this.slot,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      hasSnapshot: data.hasSnapshot.present
          ? data.hasSnapshot.value
          : this.hasSnapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrivateOwnerData(')
          ..write('slot: $slot, ')
          ..write('accountId: $accountId, ')
          ..write('hasSnapshot: $hasSnapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slot, accountId, hasSnapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrivateOwnerData &&
          other.slot == this.slot &&
          other.accountId == this.accountId &&
          other.hasSnapshot == this.hasSnapshot);
}

class PrivateOwnerCompanion extends UpdateCompanion<PrivateOwnerData> {
  final Value<int> slot;
  final Value<String> accountId;
  final Value<int> hasSnapshot;
  const PrivateOwnerCompanion({
    this.slot = const Value.absent(),
    this.accountId = const Value.absent(),
    this.hasSnapshot = const Value.absent(),
  });
  PrivateOwnerCompanion.insert({
    this.slot = const Value.absent(),
    required String accountId,
    this.hasSnapshot = const Value.absent(),
  }) : accountId = Value(accountId);
  static Insertable<PrivateOwnerData> custom({
    Expression<int>? slot,
    Expression<String>? accountId,
    Expression<int>? hasSnapshot,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (accountId != null) 'account_id': accountId,
      if (hasSnapshot != null) 'has_snapshot': hasSnapshot,
    });
  }

  PrivateOwnerCompanion copyWith({
    Value<int>? slot,
    Value<String>? accountId,
    Value<int>? hasSnapshot,
  }) {
    return PrivateOwnerCompanion(
      slot: slot ?? this.slot,
      accountId: accountId ?? this.accountId,
      hasSnapshot: hasSnapshot ?? this.hasSnapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (hasSnapshot.present) {
      map['has_snapshot'] = Variable<int>(hasSnapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrivateOwnerCompanion(')
          ..write('slot: $slot, ')
          ..write('accountId: $accountId, ')
          ..write('hasSnapshot: $hasSnapshot')
          ..write(')'))
        .toString();
  }
}

class FavoriteRecords extends Table
    with TableInfo<FavoriteRecords, FavoriteRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FavoriteRecords(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _poiIdMeta = const VerificationMeta('poiId');
  late final GeneratedColumn<String> poiId = GeneratedColumn<String>(
    'poi_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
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
    $customConstraints: 'NOT NULL CHECK (length(version) BETWEEN 1 AND 19)',
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  late final GeneratedColumn<int> deleted = GeneratedColumn<int>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (deleted IN (0, 1))',
  );
  @override
  List<GeneratedColumn> get $columns => [id, poiId, eventId, version, deleted];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FavoriteRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      poiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poi_id'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  FavoriteRecords createAlias(String alias) {
    return FavoriteRecords(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((poi_id IS NOT NULL AND event_id IS NULL)OR(poi_id IS NULL AND event_id IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class FavoriteRecord extends DataClass implements Insertable<FavoriteRecord> {
  final String id;
  final String? poiId;
  final String? eventId;
  final String version;
  final int deleted;
  const FavoriteRecord({
    required this.id,
    this.poiId,
    this.eventId,
    required this.version,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || poiId != null) {
      map['poi_id'] = Variable<String>(poiId);
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    map['version'] = Variable<String>(version);
    map['deleted'] = Variable<int>(deleted);
    return map;
  }

  FavoriteRecordsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteRecordsCompanion(
      id: Value(id),
      poiId: poiId == null && nullToAbsent
          ? const Value.absent()
          : Value(poiId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      version: Value(version),
      deleted: Value(deleted),
    );
  }

  factory FavoriteRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRecord(
      id: serializer.fromJson<String>(json['id']),
      poiId: serializer.fromJson<String?>(json['poi_id']),
      eventId: serializer.fromJson<String?>(json['event_id']),
      version: serializer.fromJson<String>(json['version']),
      deleted: serializer.fromJson<int>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'poi_id': serializer.toJson<String?>(poiId),
      'event_id': serializer.toJson<String?>(eventId),
      'version': serializer.toJson<String>(version),
      'deleted': serializer.toJson<int>(deleted),
    };
  }

  FavoriteRecord copyWith({
    String? id,
    Value<String?> poiId = const Value.absent(),
    Value<String?> eventId = const Value.absent(),
    String? version,
    int? deleted,
  }) => FavoriteRecord(
    id: id ?? this.id,
    poiId: poiId.present ? poiId.value : this.poiId,
    eventId: eventId.present ? eventId.value : this.eventId,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
  );
  FavoriteRecord copyWithCompanion(FavoriteRecordsCompanion data) {
    return FavoriteRecord(
      id: data.id.present ? data.id.value : this.id,
      poiId: data.poiId.present ? data.poiId.value : this.poiId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRecord(')
          ..write('id: $id, ')
          ..write('poiId: $poiId, ')
          ..write('eventId: $eventId, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, poiId, eventId, version, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRecord &&
          other.id == this.id &&
          other.poiId == this.poiId &&
          other.eventId == this.eventId &&
          other.version == this.version &&
          other.deleted == this.deleted);
}

class FavoriteRecordsCompanion extends UpdateCompanion<FavoriteRecord> {
  final Value<String> id;
  final Value<String?> poiId;
  final Value<String?> eventId;
  final Value<String> version;
  final Value<int> deleted;
  final Value<int> rowid;
  const FavoriteRecordsCompanion({
    this.id = const Value.absent(),
    this.poiId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoriteRecordsCompanion.insert({
    required String id,
    this.poiId = const Value.absent(),
    this.eventId = const Value.absent(),
    required String version,
    required int deleted,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       version = Value(version),
       deleted = Value(deleted);
  static Insertable<FavoriteRecord> custom({
    Expression<String>? id,
    Expression<String>? poiId,
    Expression<String>? eventId,
    Expression<String>? version,
    Expression<int>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (poiId != null) 'poi_id': poiId,
      if (eventId != null) 'event_id': eventId,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoriteRecordsCompanion copyWith({
    Value<String>? id,
    Value<String?>? poiId,
    Value<String?>? eventId,
    Value<String>? version,
    Value<int>? deleted,
    Value<int>? rowid,
  }) {
    return FavoriteRecordsCompanion(
      id: id ?? this.id,
      poiId: poiId ?? this.poiId,
      eventId: eventId ?? this.eventId,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (poiId.present) {
      map['poi_id'] = Variable<String>(poiId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<int>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRecordsCompanion(')
          ..write('id: $id, ')
          ..write('poiId: $poiId, ')
          ..write('eventId: $eventId, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PendingFavoriteOperations extends Table
    with TableInfo<PendingFavoriteOperations, PendingFavoriteOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PendingFavoriteOperations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  late final GeneratedColumn<String> baseVersion = GeneratedColumn<String>(
    'base_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(base_version) BETWEEN 1 AND 19)',
  );
  static const VerificationMeta _saveMeta = const VerificationMeta('save');
  late final GeneratedColumn<int> save = GeneratedColumn<int>(
    'save',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (save IN (0, 1))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    operationId,
    targetId,
    baseVersion,
    save,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_favorite_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingFavoriteOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseVersionMeta);
    }
    if (data.containsKey('save')) {
      context.handle(
        _saveMeta,
        save.isAcceptableOrUnknown(data['save']!, _saveMeta),
      );
    } else if (isInserting) {
      context.missing(_saveMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  PendingFavoriteOperation map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingFavoriteOperation(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_version'],
      )!,
      save: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}save'],
      )!,
    );
  }

  @override
  PendingFavoriteOperations createAlias(String alias) {
    return PendingFavoriteOperations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(save = 1 OR base_version <> \'0\')',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PendingFavoriteOperation extends DataClass
    implements Insertable<PendingFavoriteOperation> {
  final String operationId;
  final String targetId;
  final String baseVersion;
  final int save;
  const PendingFavoriteOperation({
    required this.operationId,
    required this.targetId,
    required this.baseVersion,
    required this.save,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['target_id'] = Variable<String>(targetId);
    map['base_version'] = Variable<String>(baseVersion);
    map['save'] = Variable<int>(save);
    return map;
  }

  PendingFavoriteOperationsCompanion toCompanion(bool nullToAbsent) {
    return PendingFavoriteOperationsCompanion(
      operationId: Value(operationId),
      targetId: Value(targetId),
      baseVersion: Value(baseVersion),
      save: Value(save),
    );
  }

  factory PendingFavoriteOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingFavoriteOperation(
      operationId: serializer.fromJson<String>(json['operation_id']),
      targetId: serializer.fromJson<String>(json['target_id']),
      baseVersion: serializer.fromJson<String>(json['base_version']),
      save: serializer.fromJson<int>(json['save']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operation_id': serializer.toJson<String>(operationId),
      'target_id': serializer.toJson<String>(targetId),
      'base_version': serializer.toJson<String>(baseVersion),
      'save': serializer.toJson<int>(save),
    };
  }

  PendingFavoriteOperation copyWith({
    String? operationId,
    String? targetId,
    String? baseVersion,
    int? save,
  }) => PendingFavoriteOperation(
    operationId: operationId ?? this.operationId,
    targetId: targetId ?? this.targetId,
    baseVersion: baseVersion ?? this.baseVersion,
    save: save ?? this.save,
  );
  PendingFavoriteOperation copyWithCompanion(
    PendingFavoriteOperationsCompanion data,
  ) {
    return PendingFavoriteOperation(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      save: data.save.present ? data.save.value : this.save,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingFavoriteOperation(')
          ..write('operationId: $operationId, ')
          ..write('targetId: $targetId, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('save: $save')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(operationId, targetId, baseVersion, save);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingFavoriteOperation &&
          other.operationId == this.operationId &&
          other.targetId == this.targetId &&
          other.baseVersion == this.baseVersion &&
          other.save == this.save);
}

class PendingFavoriteOperationsCompanion
    extends UpdateCompanion<PendingFavoriteOperation> {
  final Value<String> operationId;
  final Value<String> targetId;
  final Value<String> baseVersion;
  final Value<int> save;
  final Value<int> rowid;
  const PendingFavoriteOperationsCompanion({
    this.operationId = const Value.absent(),
    this.targetId = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.save = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingFavoriteOperationsCompanion.insert({
    required String operationId,
    required String targetId,
    required String baseVersion,
    required int save,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       targetId = Value(targetId),
       baseVersion = Value(baseVersion),
       save = Value(save);
  static Insertable<PendingFavoriteOperation> custom({
    Expression<String>? operationId,
    Expression<String>? targetId,
    Expression<String>? baseVersion,
    Expression<int>? save,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (targetId != null) 'target_id': targetId,
      if (baseVersion != null) 'base_version': baseVersion,
      if (save != null) 'save': save,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingFavoriteOperationsCompanion copyWith({
    Value<String>? operationId,
    Value<String>? targetId,
    Value<String>? baseVersion,
    Value<int>? save,
    Value<int>? rowid,
  }) {
    return PendingFavoriteOperationsCompanion(
      operationId: operationId ?? this.operationId,
      targetId: targetId ?? this.targetId,
      baseVersion: baseVersion ?? this.baseVersion,
      save: save ?? this.save,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<String>(baseVersion.value);
    }
    if (save.present) {
      map['save'] = Variable<int>(save.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingFavoriteOperationsCompanion(')
          ..write('operationId: $operationId, ')
          ..write('targetId: $targetId, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('save: $save, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ItineraryListSnapshot extends Table
    with TableInfo<ItineraryListSnapshot, ItineraryListSnapshotData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ItineraryListSnapshot(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (slot = 1)',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(CAST(payload AS BLOB)) BETWEEN 2 AND 16384)',
  );
  @override
  List<GeneratedColumn> get $columns => [slot, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_list_snapshot';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItineraryListSnapshotData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  ItineraryListSnapshotData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItineraryListSnapshotData(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  ItineraryListSnapshot createAlias(String alias) {
    return ItineraryListSnapshot(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ItineraryListSnapshotData extends DataClass
    implements Insertable<ItineraryListSnapshotData> {
  final int slot;
  final String payload;
  const ItineraryListSnapshotData({required this.slot, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ItineraryListSnapshotCompanion toCompanion(bool nullToAbsent) {
    return ItineraryListSnapshotCompanion(
      slot: Value(slot),
      payload: Value(payload),
    );
  }

  factory ItineraryListSnapshotData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItineraryListSnapshotData(
      slot: serializer.fromJson<int>(json['slot']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ItineraryListSnapshotData copyWith({int? slot, String? payload}) =>
      ItineraryListSnapshotData(
        slot: slot ?? this.slot,
        payload: payload ?? this.payload,
      );
  ItineraryListSnapshotData copyWithCompanion(
    ItineraryListSnapshotCompanion data,
  ) {
    return ItineraryListSnapshotData(
      slot: data.slot.present ? data.slot.value : this.slot,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryListSnapshotData(')
          ..write('slot: $slot, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slot, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItineraryListSnapshotData &&
          other.slot == this.slot &&
          other.payload == this.payload);
}

class ItineraryListSnapshotCompanion
    extends UpdateCompanion<ItineraryListSnapshotData> {
  final Value<int> slot;
  final Value<String> payload;
  const ItineraryListSnapshotCompanion({
    this.slot = const Value.absent(),
    this.payload = const Value.absent(),
  });
  ItineraryListSnapshotCompanion.insert({
    this.slot = const Value.absent(),
    required String payload,
  }) : payload = Value(payload);
  static Insertable<ItineraryListSnapshotData> custom({
    Expression<int>? slot,
    Expression<String>? payload,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (payload != null) 'payload': payload,
    });
  }

  ItineraryListSnapshotCompanion copyWith({
    Value<int>? slot,
    Value<String>? payload,
  }) {
    return ItineraryListSnapshotCompanion(
      slot: slot ?? this.slot,
      payload: payload ?? this.payload,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryListSnapshotCompanion(')
          ..write('slot: $slot, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }
}

abstract class _$PrivateAccountDatabase extends GeneratedDatabase {
  _$PrivateAccountDatabase(QueryExecutor e) : super(e);
  $PrivateAccountDatabaseManager get managers =>
      $PrivateAccountDatabaseManager(this);
  late final ItineraryDrafts itineraryDrafts = ItineraryDrafts(this);
  late final RecoveredItineraryReferences recoveredItineraryReferences =
      RecoveredItineraryReferences(this);
  late final PendingItineraryReplaces pendingItineraryReplaces =
      PendingItineraryReplaces(this);
  late final ConfirmedItineraryReplaces confirmedItineraryReplaces =
      ConfirmedItineraryReplaces(this);
  late final PendingItineraryCreates pendingItineraryCreates =
      PendingItineraryCreates(this);
  late final ConfirmedItineraryCreates confirmedItineraryCreates =
      ConfirmedItineraryCreates(this);
  late final ItineraryDraftStops itineraryDraftStops = ItineraryDraftStops(
    this,
  );
  late final PrivateOwner privateOwner = PrivateOwner(this);
  late final FavoriteRecords favoriteRecords = FavoriteRecords(this);
  late final PendingFavoriteOperations pendingFavoriteOperations =
      PendingFavoriteOperations(this);
  late final ItineraryListSnapshot itineraryListSnapshot =
      ItineraryListSnapshot(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    itineraryDrafts,
    recoveredItineraryReferences,
    pendingItineraryReplaces,
    confirmedItineraryReplaces,
    pendingItineraryCreates,
    confirmedItineraryCreates,
    itineraryDraftStops,
    privateOwner,
    favoriteRecords,
    pendingFavoriteOperations,
    itineraryListSnapshot,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_drafts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itinerary_draft_stops', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $ItineraryDraftsCreateCompanionBuilder =
    ItineraryDraftsCompanion Function({
      required String id,
      required String name,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<int> rowid,
    });
typedef $ItineraryDraftsUpdateCompanionBuilder =
    ItineraryDraftsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<int> rowid,
    });

final class $ItineraryDraftsReferences
    extends
        BaseReferences<
          _$PrivateAccountDatabase,
          ItineraryDrafts,
          ItineraryDraft
        > {
  $ItineraryDraftsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    RecoveredItineraryReferences,
    List<RecoveredItineraryReference>
  >
  _recoveredItineraryReferencesRefsTable(_$PrivateAccountDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recoveredItineraryReferences,
        aliasName:
            'itinerary_drafts__id__recovered_itinerary_references__draft_id',
      );

  $RecoveredItineraryReferencesProcessedTableManager
  get recoveredItineraryReferencesRefs {
    final manager = $RecoveredItineraryReferencesTableManager(
      $_db,
      $_db.recoveredItineraryReferences,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recoveredItineraryReferencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    PendingItineraryReplaces,
    List<PendingItineraryReplace>
  >
  _pendingItineraryReplacesRefsTable(_$PrivateAccountDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pendingItineraryReplaces,
        aliasName: 'itinerary_drafts__id__pending_itinerary_replaces__draft_id',
      );

  $PendingItineraryReplacesProcessedTableManager
  get pendingItineraryReplacesRefs {
    final manager = $PendingItineraryReplacesTableManager(
      $_db,
      $_db.pendingItineraryReplaces,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pendingItineraryReplacesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    ConfirmedItineraryReplaces,
    List<ConfirmedItineraryReplace>
  >
  _confirmedItineraryReplacesRefsTable(_$PrivateAccountDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.confirmedItineraryReplaces,
        aliasName:
            'itinerary_drafts__id__confirmed_itinerary_replaces__draft_id',
      );

  $ConfirmedItineraryReplacesProcessedTableManager
  get confirmedItineraryReplacesRefs {
    final manager = $ConfirmedItineraryReplacesTableManager(
      $_db,
      $_db.confirmedItineraryReplaces,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _confirmedItineraryReplacesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    PendingItineraryCreates,
    List<PendingItineraryCreate>
  >
  _pendingItineraryCreatesRefsTable(_$PrivateAccountDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pendingItineraryCreates,
        aliasName: 'itinerary_drafts__id__pending_itinerary_creates__draft_id',
      );

  $PendingItineraryCreatesProcessedTableManager
  get pendingItineraryCreatesRefs {
    final manager = $PendingItineraryCreatesTableManager(
      $_db,
      $_db.pendingItineraryCreates,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pendingItineraryCreatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    ConfirmedItineraryCreates,
    List<ConfirmedItineraryCreate>
  >
  _confirmedItineraryCreatesRefsTable(_$PrivateAccountDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.confirmedItineraryCreates,
        aliasName:
            'itinerary_drafts__id__confirmed_itinerary_creates__draft_id',
      );

  $ConfirmedItineraryCreatesProcessedTableManager
  get confirmedItineraryCreatesRefs {
    final manager = $ConfirmedItineraryCreatesTableManager(
      $_db,
      $_db.confirmedItineraryCreates,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _confirmedItineraryCreatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<ItineraryDraftStops, List<ItineraryDraftStop>>
  _itineraryDraftStopsRefsTable(_$PrivateAccountDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.itineraryDraftStops,
        aliasName: 'itinerary_drafts__id__itinerary_draft_stops__draft_id',
      );

  $ItineraryDraftStopsProcessedTableManager get itineraryDraftStopsRefs {
    final manager = $ItineraryDraftStopsTableManager(
      $_db,
      $_db.itineraryDraftStops,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _itineraryDraftStopsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ItineraryDraftsFilterComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryDrafts> {
  $ItineraryDraftsFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recoveredItineraryReferencesRefs(
    Expression<bool> Function($RecoveredItineraryReferencesFilterComposer f) f,
  ) {
    final $RecoveredItineraryReferencesFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recoveredItineraryReferences,
          getReferencedColumn: (t) => t.draftId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $RecoveredItineraryReferencesFilterComposer(
                $db: $db,
                $table: $db.recoveredItineraryReferences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> pendingItineraryReplacesRefs(
    Expression<bool> Function($PendingItineraryReplacesFilterComposer f) f,
  ) {
    final $PendingItineraryReplacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingItineraryReplaces,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PendingItineraryReplacesFilterComposer(
            $db: $db,
            $table: $db.pendingItineraryReplaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> confirmedItineraryReplacesRefs(
    Expression<bool> Function($ConfirmedItineraryReplacesFilterComposer f) f,
  ) {
    final $ConfirmedItineraryReplacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.confirmedItineraryReplaces,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConfirmedItineraryReplacesFilterComposer(
            $db: $db,
            $table: $db.confirmedItineraryReplaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pendingItineraryCreatesRefs(
    Expression<bool> Function($PendingItineraryCreatesFilterComposer f) f,
  ) {
    final $PendingItineraryCreatesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingItineraryCreates,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PendingItineraryCreatesFilterComposer(
            $db: $db,
            $table: $db.pendingItineraryCreates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> confirmedItineraryCreatesRefs(
    Expression<bool> Function($ConfirmedItineraryCreatesFilterComposer f) f,
  ) {
    final $ConfirmedItineraryCreatesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.confirmedItineraryCreates,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConfirmedItineraryCreatesFilterComposer(
            $db: $db,
            $table: $db.confirmedItineraryCreates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itineraryDraftStopsRefs(
    Expression<bool> Function($ItineraryDraftStopsFilterComposer f) f,
  ) {
    final $ItineraryDraftStopsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraryDraftStops,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftStopsFilterComposer(
            $db: $db,
            $table: $db.itineraryDraftStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ItineraryDraftsOrderingComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryDrafts> {
  $ItineraryDraftsOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ItineraryDraftsAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryDrafts> {
  $ItineraryDraftsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  Expression<T> recoveredItineraryReferencesRefs<T extends Object>(
    Expression<T> Function($RecoveredItineraryReferencesAnnotationComposer a) f,
  ) {
    final $RecoveredItineraryReferencesAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recoveredItineraryReferences,
          getReferencedColumn: (t) => t.draftId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $RecoveredItineraryReferencesAnnotationComposer(
                $db: $db,
                $table: $db.recoveredItineraryReferences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pendingItineraryReplacesRefs<T extends Object>(
    Expression<T> Function($PendingItineraryReplacesAnnotationComposer a) f,
  ) {
    final $PendingItineraryReplacesAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pendingItineraryReplaces,
          getReferencedColumn: (t) => t.draftId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $PendingItineraryReplacesAnnotationComposer(
                $db: $db,
                $table: $db.pendingItineraryReplaces,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> confirmedItineraryReplacesRefs<T extends Object>(
    Expression<T> Function($ConfirmedItineraryReplacesAnnotationComposer a) f,
  ) {
    final $ConfirmedItineraryReplacesAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.confirmedItineraryReplaces,
          getReferencedColumn: (t) => t.draftId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $ConfirmedItineraryReplacesAnnotationComposer(
                $db: $db,
                $table: $db.confirmedItineraryReplaces,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pendingItineraryCreatesRefs<T extends Object>(
    Expression<T> Function($PendingItineraryCreatesAnnotationComposer a) f,
  ) {
    final $PendingItineraryCreatesAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pendingItineraryCreates,
          getReferencedColumn: (t) => t.draftId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $PendingItineraryCreatesAnnotationComposer(
                $db: $db,
                $table: $db.pendingItineraryCreates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> confirmedItineraryCreatesRefs<T extends Object>(
    Expression<T> Function($ConfirmedItineraryCreatesAnnotationComposer a) f,
  ) {
    final $ConfirmedItineraryCreatesAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.confirmedItineraryCreates,
          getReferencedColumn: (t) => t.draftId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $ConfirmedItineraryCreatesAnnotationComposer(
                $db: $db,
                $table: $db.confirmedItineraryCreates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> itineraryDraftStopsRefs<T extends Object>(
    Expression<T> Function($ItineraryDraftStopsAnnotationComposer a) f,
  ) {
    final $ItineraryDraftStopsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itineraryDraftStops,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftStopsAnnotationComposer(
            $db: $db,
            $table: $db.itineraryDraftStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ItineraryDraftsTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          ItineraryDrafts,
          ItineraryDraft,
          $ItineraryDraftsFilterComposer,
          $ItineraryDraftsOrderingComposer,
          $ItineraryDraftsAnnotationComposer,
          $ItineraryDraftsCreateCompanionBuilder,
          $ItineraryDraftsUpdateCompanionBuilder,
          (ItineraryDraft, $ItineraryDraftsReferences),
          ItineraryDraft,
          PrefetchHooks Function({
            bool recoveredItineraryReferencesRefs,
            bool pendingItineraryReplacesRefs,
            bool confirmedItineraryReplacesRefs,
            bool pendingItineraryCreatesRefs,
            bool confirmedItineraryCreatesRefs,
            bool itineraryDraftStopsRefs,
          })
        > {
  $ItineraryDraftsTableManager(
    _$PrivateAccountDatabase db,
    ItineraryDrafts table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ItineraryDraftsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ItineraryDraftsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ItineraryDraftsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItineraryDraftsCompanion(
                id: id,
                name: name,
                startDate: startDate,
                endDate: endDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItineraryDraftsCompanion.insert(
                id: id,
                name: name,
                startDate: startDate,
                endDate: endDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ItineraryDrafts, ItineraryDraft>(table),
                  $ItineraryDraftsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recoveredItineraryReferencesRefs = false,
                pendingItineraryReplacesRefs = false,
                confirmedItineraryReplacesRefs = false,
                pendingItineraryCreatesRefs = false,
                confirmedItineraryCreatesRefs = false,
                itineraryDraftStopsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recoveredItineraryReferencesRefs)
                      db.recoveredItineraryReferences,
                    if (pendingItineraryReplacesRefs)
                      db.pendingItineraryReplaces,
                    if (confirmedItineraryReplacesRefs)
                      db.confirmedItineraryReplaces,
                    if (pendingItineraryCreatesRefs) db.pendingItineraryCreates,
                    if (confirmedItineraryCreatesRefs)
                      db.confirmedItineraryCreates,
                    if (itineraryDraftStopsRefs) db.itineraryDraftStops,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recoveredItineraryReferencesRefs)
                        await $_getPrefetchedDataByColumns<
                          ItineraryDraft,
                          ItineraryDrafts,
                          RecoveredItineraryReference,
                          RecoveredItineraryReferences
                        >(
                          currentTable: table,
                          referencedTable: $ItineraryDraftsReferences
                              ._recoveredItineraryReferencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ItineraryDraftsReferences(
                                db,
                                table,
                                p0,
                              ).recoveredItineraryReferencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'draft_id',
                          typedResults: items,
                        ),
                      if (pendingItineraryReplacesRefs)
                        await $_getPrefetchedDataByColumns<
                          ItineraryDraft,
                          ItineraryDrafts,
                          PendingItineraryReplace,
                          PendingItineraryReplaces
                        >(
                          currentTable: table,
                          referencedTable: $ItineraryDraftsReferences
                              ._pendingItineraryReplacesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ItineraryDraftsReferences(
                                db,
                                table,
                                p0,
                              ).pendingItineraryReplacesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'draft_id',
                          typedResults: items,
                        ),
                      if (confirmedItineraryReplacesRefs)
                        await $_getPrefetchedDataByColumns<
                          ItineraryDraft,
                          ItineraryDrafts,
                          ConfirmedItineraryReplace,
                          ConfirmedItineraryReplaces
                        >(
                          currentTable: table,
                          referencedTable: $ItineraryDraftsReferences
                              ._confirmedItineraryReplacesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ItineraryDraftsReferences(
                                db,
                                table,
                                p0,
                              ).confirmedItineraryReplacesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'draft_id',
                          typedResults: items,
                        ),
                      if (pendingItineraryCreatesRefs)
                        await $_getPrefetchedDataByColumns<
                          ItineraryDraft,
                          ItineraryDrafts,
                          PendingItineraryCreate,
                          PendingItineraryCreates
                        >(
                          currentTable: table,
                          referencedTable: $ItineraryDraftsReferences
                              ._pendingItineraryCreatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ItineraryDraftsReferences(
                                db,
                                table,
                                p0,
                              ).pendingItineraryCreatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'draft_id',
                          typedResults: items,
                        ),
                      if (confirmedItineraryCreatesRefs)
                        await $_getPrefetchedDataByColumns<
                          ItineraryDraft,
                          ItineraryDrafts,
                          ConfirmedItineraryCreate,
                          ConfirmedItineraryCreates
                        >(
                          currentTable: table,
                          referencedTable: $ItineraryDraftsReferences
                              ._confirmedItineraryCreatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ItineraryDraftsReferences(
                                db,
                                table,
                                p0,
                              ).confirmedItineraryCreatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'draft_id',
                          typedResults: items,
                        ),
                      if (itineraryDraftStopsRefs)
                        await $_getPrefetchedDataByColumns<
                          ItineraryDraft,
                          ItineraryDrafts,
                          ItineraryDraftStop,
                          ItineraryDraftStops
                        >(
                          currentTable: table,
                          referencedTable: $ItineraryDraftsReferences
                              ._itineraryDraftStopsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ItineraryDraftsReferences(
                                db,
                                table,
                                p0,
                              ).itineraryDraftStopsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'draft_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $ItineraryDraftsProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      ItineraryDrafts,
      ItineraryDraft,
      $ItineraryDraftsFilterComposer,
      $ItineraryDraftsOrderingComposer,
      $ItineraryDraftsAnnotationComposer,
      $ItineraryDraftsCreateCompanionBuilder,
      $ItineraryDraftsUpdateCompanionBuilder,
      (ItineraryDraft, $ItineraryDraftsReferences),
      ItineraryDraft,
      PrefetchHooks Function({
        bool recoveredItineraryReferencesRefs,
        bool pendingItineraryReplacesRefs,
        bool confirmedItineraryReplacesRefs,
        bool pendingItineraryCreatesRefs,
        bool confirmedItineraryCreatesRefs,
        bool itineraryDraftStopsRefs,
      })
    >;
typedef $RecoveredItineraryReferencesCreateCompanionBuilder =
    RecoveredItineraryReferencesCompanion Function({
      required String draftId,
      required String remoteId,
      required String version,
      required String payload,
      Value<int> rowid,
    });
typedef $RecoveredItineraryReferencesUpdateCompanionBuilder =
    RecoveredItineraryReferencesCompanion Function({
      Value<String> draftId,
      Value<String> remoteId,
      Value<String> version,
      Value<String> payload,
      Value<int> rowid,
    });

final class $RecoveredItineraryReferencesReferences
    extends
        BaseReferences<
          _$PrivateAccountDatabase,
          RecoveredItineraryReferences,
          RecoveredItineraryReference
        > {
  $RecoveredItineraryReferencesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static ItineraryDrafts _draftIdTable(_$PrivateAccountDatabase db) =>
      db.itineraryDrafts.createAlias(
        'recovered_itinerary_references__draft_id__itinerary_drafts__id',
      );

  $ItineraryDraftsProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $ItineraryDraftsTableManager(
      $_db,
      $_db.itineraryDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $RecoveredItineraryReferencesFilterComposer
    extends Composer<_$PrivateAccountDatabase, RecoveredItineraryReferences> {
  $RecoveredItineraryReferencesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $ItineraryDraftsFilterComposer get draftId {
    final $ItineraryDraftsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsFilterComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RecoveredItineraryReferencesOrderingComposer
    extends Composer<_$PrivateAccountDatabase, RecoveredItineraryReferences> {
  $RecoveredItineraryReferencesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $ItineraryDraftsOrderingComposer get draftId {
    final $ItineraryDraftsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsOrderingComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RecoveredItineraryReferencesAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, RecoveredItineraryReferences> {
  $RecoveredItineraryReferencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $ItineraryDraftsAnnotationComposer get draftId {
    final $ItineraryDraftsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsAnnotationComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RecoveredItineraryReferencesTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          RecoveredItineraryReferences,
          RecoveredItineraryReference,
          $RecoveredItineraryReferencesFilterComposer,
          $RecoveredItineraryReferencesOrderingComposer,
          $RecoveredItineraryReferencesAnnotationComposer,
          $RecoveredItineraryReferencesCreateCompanionBuilder,
          $RecoveredItineraryReferencesUpdateCompanionBuilder,
          (
            RecoveredItineraryReference,
            $RecoveredItineraryReferencesReferences,
          ),
          RecoveredItineraryReference,
          PrefetchHooks Function({bool draftId})
        > {
  $RecoveredItineraryReferencesTableManager(
    _$PrivateAccountDatabase db,
    RecoveredItineraryReferences table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RecoveredItineraryReferencesFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $RecoveredItineraryReferencesOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $RecoveredItineraryReferencesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> draftId = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecoveredItineraryReferencesCompanion(
                draftId: draftId,
                remoteId: remoteId,
                version: version,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String draftId,
                required String remoteId,
                required String version,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => RecoveredItineraryReferencesCompanion.insert(
                draftId: draftId,
                remoteId: remoteId,
                version: version,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    RecoveredItineraryReferences,
                    RecoveredItineraryReference
                  >(table),
                  $RecoveredItineraryReferencesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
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
                    if (draftId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.draftId,
                        referencedTable: $RecoveredItineraryReferencesReferences
                            ._draftIdTable(db),
                        referencedColumn:
                            $RecoveredItineraryReferencesReferences
                                ._draftIdTable(db)
                                .id,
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

typedef $RecoveredItineraryReferencesProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      RecoveredItineraryReferences,
      RecoveredItineraryReference,
      $RecoveredItineraryReferencesFilterComposer,
      $RecoveredItineraryReferencesOrderingComposer,
      $RecoveredItineraryReferencesAnnotationComposer,
      $RecoveredItineraryReferencesCreateCompanionBuilder,
      $RecoveredItineraryReferencesUpdateCompanionBuilder,
      (RecoveredItineraryReference, $RecoveredItineraryReferencesReferences),
      RecoveredItineraryReference,
      PrefetchHooks Function({bool draftId})
    >;
typedef $PendingItineraryReplacesCreateCompanionBuilder =
    PendingItineraryReplacesCompanion Function({
      required String operationId,
      required String draftId,
      required String payload,
      Value<int> rowid,
    });
typedef $PendingItineraryReplacesUpdateCompanionBuilder =
    PendingItineraryReplacesCompanion Function({
      Value<String> operationId,
      Value<String> draftId,
      Value<String> payload,
      Value<int> rowid,
    });

final class $PendingItineraryReplacesReferences
    extends
        BaseReferences<
          _$PrivateAccountDatabase,
          PendingItineraryReplaces,
          PendingItineraryReplace
        > {
  $PendingItineraryReplacesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static ItineraryDrafts _draftIdTable(_$PrivateAccountDatabase db) =>
      db.itineraryDrafts.createAlias(
        'pending_itinerary_replaces__draft_id__itinerary_drafts__id',
      );

  $ItineraryDraftsProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $ItineraryDraftsTableManager(
      $_db,
      $_db.itineraryDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PendingItineraryReplacesFilterComposer
    extends Composer<_$PrivateAccountDatabase, PendingItineraryReplaces> {
  $PendingItineraryReplacesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $ItineraryDraftsFilterComposer get draftId {
    final $ItineraryDraftsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsFilterComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingItineraryReplacesOrderingComposer
    extends Composer<_$PrivateAccountDatabase, PendingItineraryReplaces> {
  $PendingItineraryReplacesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $ItineraryDraftsOrderingComposer get draftId {
    final $ItineraryDraftsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsOrderingComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingItineraryReplacesAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, PendingItineraryReplaces> {
  $PendingItineraryReplacesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $ItineraryDraftsAnnotationComposer get draftId {
    final $ItineraryDraftsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsAnnotationComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingItineraryReplacesTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          PendingItineraryReplaces,
          PendingItineraryReplace,
          $PendingItineraryReplacesFilterComposer,
          $PendingItineraryReplacesOrderingComposer,
          $PendingItineraryReplacesAnnotationComposer,
          $PendingItineraryReplacesCreateCompanionBuilder,
          $PendingItineraryReplacesUpdateCompanionBuilder,
          (PendingItineraryReplace, $PendingItineraryReplacesReferences),
          PendingItineraryReplace,
          PrefetchHooks Function({bool draftId})
        > {
  $PendingItineraryReplacesTableManager(
    _$PrivateAccountDatabase db,
    PendingItineraryReplaces table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PendingItineraryReplacesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PendingItineraryReplacesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PendingItineraryReplacesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> draftId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingItineraryReplacesCompanion(
                operationId: operationId,
                draftId: draftId,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String draftId,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => PendingItineraryReplacesCompanion.insert(
                operationId: operationId,
                draftId: draftId,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    PendingItineraryReplaces,
                    PendingItineraryReplace
                  >(table),
                  $PendingItineraryReplacesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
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
                    if (draftId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.draftId,
                        referencedTable: $PendingItineraryReplacesReferences
                            ._draftIdTable(db),
                        referencedColumn: $PendingItineraryReplacesReferences
                            ._draftIdTable(db)
                            .id,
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

typedef $PendingItineraryReplacesProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      PendingItineraryReplaces,
      PendingItineraryReplace,
      $PendingItineraryReplacesFilterComposer,
      $PendingItineraryReplacesOrderingComposer,
      $PendingItineraryReplacesAnnotationComposer,
      $PendingItineraryReplacesCreateCompanionBuilder,
      $PendingItineraryReplacesUpdateCompanionBuilder,
      (PendingItineraryReplace, $PendingItineraryReplacesReferences),
      PendingItineraryReplace,
      PrefetchHooks Function({bool draftId})
    >;
typedef $ConfirmedItineraryReplacesCreateCompanionBuilder =
    ConfirmedItineraryReplacesCompanion Function({
      required String operationId,
      required String draftId,
      required int replayed,
      required String version,
      required String payload,
      Value<int> rowid,
    });
typedef $ConfirmedItineraryReplacesUpdateCompanionBuilder =
    ConfirmedItineraryReplacesCompanion Function({
      Value<String> operationId,
      Value<String> draftId,
      Value<int> replayed,
      Value<String> version,
      Value<String> payload,
      Value<int> rowid,
    });

final class $ConfirmedItineraryReplacesReferences
    extends
        BaseReferences<
          _$PrivateAccountDatabase,
          ConfirmedItineraryReplaces,
          ConfirmedItineraryReplace
        > {
  $ConfirmedItineraryReplacesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static ItineraryDrafts _draftIdTable(_$PrivateAccountDatabase db) =>
      db.itineraryDrafts.createAlias(
        'confirmed_itinerary_replaces__draft_id__itinerary_drafts__id',
      );

  $ItineraryDraftsProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $ItineraryDraftsTableManager(
      $_db,
      $_db.itineraryDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ConfirmedItineraryReplacesFilterComposer
    extends Composer<_$PrivateAccountDatabase, ConfirmedItineraryReplaces> {
  $ConfirmedItineraryReplacesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get replayed => $composableBuilder(
    column: $table.replayed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $ItineraryDraftsFilterComposer get draftId {
    final $ItineraryDraftsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsFilterComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConfirmedItineraryReplacesOrderingComposer
    extends Composer<_$PrivateAccountDatabase, ConfirmedItineraryReplaces> {
  $ConfirmedItineraryReplacesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get replayed => $composableBuilder(
    column: $table.replayed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $ItineraryDraftsOrderingComposer get draftId {
    final $ItineraryDraftsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsOrderingComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConfirmedItineraryReplacesAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, ConfirmedItineraryReplaces> {
  $ConfirmedItineraryReplacesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get replayed =>
      $composableBuilder(column: $table.replayed, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $ItineraryDraftsAnnotationComposer get draftId {
    final $ItineraryDraftsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsAnnotationComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConfirmedItineraryReplacesTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          ConfirmedItineraryReplaces,
          ConfirmedItineraryReplace,
          $ConfirmedItineraryReplacesFilterComposer,
          $ConfirmedItineraryReplacesOrderingComposer,
          $ConfirmedItineraryReplacesAnnotationComposer,
          $ConfirmedItineraryReplacesCreateCompanionBuilder,
          $ConfirmedItineraryReplacesUpdateCompanionBuilder,
          (ConfirmedItineraryReplace, $ConfirmedItineraryReplacesReferences),
          ConfirmedItineraryReplace,
          PrefetchHooks Function({bool draftId})
        > {
  $ConfirmedItineraryReplacesTableManager(
    _$PrivateAccountDatabase db,
    ConfirmedItineraryReplaces table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ConfirmedItineraryReplacesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ConfirmedItineraryReplacesOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $ConfirmedItineraryReplacesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> draftId = const Value.absent(),
                Value<int> replayed = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConfirmedItineraryReplacesCompanion(
                operationId: operationId,
                draftId: draftId,
                replayed: replayed,
                version: version,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String draftId,
                required int replayed,
                required String version,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => ConfirmedItineraryReplacesCompanion.insert(
                operationId: operationId,
                draftId: draftId,
                replayed: replayed,
                version: version,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    ConfirmedItineraryReplaces,
                    ConfirmedItineraryReplace
                  >(table),
                  $ConfirmedItineraryReplacesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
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
                    if (draftId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.draftId,
                        referencedTable: $ConfirmedItineraryReplacesReferences
                            ._draftIdTable(db),
                        referencedColumn: $ConfirmedItineraryReplacesReferences
                            ._draftIdTable(db)
                            .id,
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

typedef $ConfirmedItineraryReplacesProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      ConfirmedItineraryReplaces,
      ConfirmedItineraryReplace,
      $ConfirmedItineraryReplacesFilterComposer,
      $ConfirmedItineraryReplacesOrderingComposer,
      $ConfirmedItineraryReplacesAnnotationComposer,
      $ConfirmedItineraryReplacesCreateCompanionBuilder,
      $ConfirmedItineraryReplacesUpdateCompanionBuilder,
      (ConfirmedItineraryReplace, $ConfirmedItineraryReplacesReferences),
      ConfirmedItineraryReplace,
      PrefetchHooks Function({bool draftId})
    >;
typedef $PendingItineraryCreatesCreateCompanionBuilder =
    PendingItineraryCreatesCompanion Function({
      required String operationId,
      required String draftId,
      required String payload,
      Value<int> rowid,
    });
typedef $PendingItineraryCreatesUpdateCompanionBuilder =
    PendingItineraryCreatesCompanion Function({
      Value<String> operationId,
      Value<String> draftId,
      Value<String> payload,
      Value<int> rowid,
    });

final class $PendingItineraryCreatesReferences
    extends
        BaseReferences<
          _$PrivateAccountDatabase,
          PendingItineraryCreates,
          PendingItineraryCreate
        > {
  $PendingItineraryCreatesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static ItineraryDrafts _draftIdTable(_$PrivateAccountDatabase db) => db
      .itineraryDrafts
      .createAlias('pending_itinerary_creates__draft_id__itinerary_drafts__id');

  $ItineraryDraftsProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $ItineraryDraftsTableManager(
      $_db,
      $_db.itineraryDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PendingItineraryCreatesFilterComposer
    extends Composer<_$PrivateAccountDatabase, PendingItineraryCreates> {
  $PendingItineraryCreatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $ItineraryDraftsFilterComposer get draftId {
    final $ItineraryDraftsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsFilterComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingItineraryCreatesOrderingComposer
    extends Composer<_$PrivateAccountDatabase, PendingItineraryCreates> {
  $PendingItineraryCreatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $ItineraryDraftsOrderingComposer get draftId {
    final $ItineraryDraftsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsOrderingComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingItineraryCreatesAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, PendingItineraryCreates> {
  $PendingItineraryCreatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $ItineraryDraftsAnnotationComposer get draftId {
    final $ItineraryDraftsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsAnnotationComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingItineraryCreatesTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          PendingItineraryCreates,
          PendingItineraryCreate,
          $PendingItineraryCreatesFilterComposer,
          $PendingItineraryCreatesOrderingComposer,
          $PendingItineraryCreatesAnnotationComposer,
          $PendingItineraryCreatesCreateCompanionBuilder,
          $PendingItineraryCreatesUpdateCompanionBuilder,
          (PendingItineraryCreate, $PendingItineraryCreatesReferences),
          PendingItineraryCreate,
          PrefetchHooks Function({bool draftId})
        > {
  $PendingItineraryCreatesTableManager(
    _$PrivateAccountDatabase db,
    PendingItineraryCreates table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PendingItineraryCreatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PendingItineraryCreatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PendingItineraryCreatesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> draftId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingItineraryCreatesCompanion(
                operationId: operationId,
                draftId: draftId,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String draftId,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => PendingItineraryCreatesCompanion.insert(
                operationId: operationId,
                draftId: draftId,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PendingItineraryCreates, PendingItineraryCreate>(
                    table,
                  ),
                  $PendingItineraryCreatesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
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
                    if (draftId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.draftId,
                        referencedTable: $PendingItineraryCreatesReferences
                            ._draftIdTable(db),
                        referencedColumn: $PendingItineraryCreatesReferences
                            ._draftIdTable(db)
                            .id,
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

typedef $PendingItineraryCreatesProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      PendingItineraryCreates,
      PendingItineraryCreate,
      $PendingItineraryCreatesFilterComposer,
      $PendingItineraryCreatesOrderingComposer,
      $PendingItineraryCreatesAnnotationComposer,
      $PendingItineraryCreatesCreateCompanionBuilder,
      $PendingItineraryCreatesUpdateCompanionBuilder,
      (PendingItineraryCreate, $PendingItineraryCreatesReferences),
      PendingItineraryCreate,
      PrefetchHooks Function({bool draftId})
    >;
typedef $ConfirmedItineraryCreatesCreateCompanionBuilder =
    ConfirmedItineraryCreatesCompanion Function({
      required String operationId,
      required String draftId,
      required String remoteId,
      required String version,
      required String payload,
      Value<int> rowid,
    });
typedef $ConfirmedItineraryCreatesUpdateCompanionBuilder =
    ConfirmedItineraryCreatesCompanion Function({
      Value<String> operationId,
      Value<String> draftId,
      Value<String> remoteId,
      Value<String> version,
      Value<String> payload,
      Value<int> rowid,
    });

final class $ConfirmedItineraryCreatesReferences
    extends
        BaseReferences<
          _$PrivateAccountDatabase,
          ConfirmedItineraryCreates,
          ConfirmedItineraryCreate
        > {
  $ConfirmedItineraryCreatesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static ItineraryDrafts _draftIdTable(_$PrivateAccountDatabase db) =>
      db.itineraryDrafts.createAlias(
        'confirmed_itinerary_creates__draft_id__itinerary_drafts__id',
      );

  $ItineraryDraftsProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $ItineraryDraftsTableManager(
      $_db,
      $_db.itineraryDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ConfirmedItineraryCreatesFilterComposer
    extends Composer<_$PrivateAccountDatabase, ConfirmedItineraryCreates> {
  $ConfirmedItineraryCreatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $ItineraryDraftsFilterComposer get draftId {
    final $ItineraryDraftsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsFilterComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConfirmedItineraryCreatesOrderingComposer
    extends Composer<_$PrivateAccountDatabase, ConfirmedItineraryCreates> {
  $ConfirmedItineraryCreatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $ItineraryDraftsOrderingComposer get draftId {
    final $ItineraryDraftsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsOrderingComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConfirmedItineraryCreatesAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, ConfirmedItineraryCreates> {
  $ConfirmedItineraryCreatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $ItineraryDraftsAnnotationComposer get draftId {
    final $ItineraryDraftsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsAnnotationComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConfirmedItineraryCreatesTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          ConfirmedItineraryCreates,
          ConfirmedItineraryCreate,
          $ConfirmedItineraryCreatesFilterComposer,
          $ConfirmedItineraryCreatesOrderingComposer,
          $ConfirmedItineraryCreatesAnnotationComposer,
          $ConfirmedItineraryCreatesCreateCompanionBuilder,
          $ConfirmedItineraryCreatesUpdateCompanionBuilder,
          (ConfirmedItineraryCreate, $ConfirmedItineraryCreatesReferences),
          ConfirmedItineraryCreate,
          PrefetchHooks Function({bool draftId})
        > {
  $ConfirmedItineraryCreatesTableManager(
    _$PrivateAccountDatabase db,
    ConfirmedItineraryCreates table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ConfirmedItineraryCreatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ConfirmedItineraryCreatesOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $ConfirmedItineraryCreatesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> draftId = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConfirmedItineraryCreatesCompanion(
                operationId: operationId,
                draftId: draftId,
                remoteId: remoteId,
                version: version,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String draftId,
                required String remoteId,
                required String version,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => ConfirmedItineraryCreatesCompanion.insert(
                operationId: operationId,
                draftId: draftId,
                remoteId: remoteId,
                version: version,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    ConfirmedItineraryCreates,
                    ConfirmedItineraryCreate
                  >(table),
                  $ConfirmedItineraryCreatesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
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
                    if (draftId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.draftId,
                        referencedTable: $ConfirmedItineraryCreatesReferences
                            ._draftIdTable(db),
                        referencedColumn: $ConfirmedItineraryCreatesReferences
                            ._draftIdTable(db)
                            .id,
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

typedef $ConfirmedItineraryCreatesProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      ConfirmedItineraryCreates,
      ConfirmedItineraryCreate,
      $ConfirmedItineraryCreatesFilterComposer,
      $ConfirmedItineraryCreatesOrderingComposer,
      $ConfirmedItineraryCreatesAnnotationComposer,
      $ConfirmedItineraryCreatesCreateCompanionBuilder,
      $ConfirmedItineraryCreatesUpdateCompanionBuilder,
      (ConfirmedItineraryCreate, $ConfirmedItineraryCreatesReferences),
      ConfirmedItineraryCreate,
      PrefetchHooks Function({bool draftId})
    >;
typedef $ItineraryDraftStopsCreateCompanionBuilder =
    ItineraryDraftStopsCompanion Function({
      required String draftId,
      required int position,
      required String poiId,
      required String name,
      Value<int> rowid,
    });
typedef $ItineraryDraftStopsUpdateCompanionBuilder =
    ItineraryDraftStopsCompanion Function({
      Value<String> draftId,
      Value<int> position,
      Value<String> poiId,
      Value<String> name,
      Value<int> rowid,
    });

final class $ItineraryDraftStopsReferences
    extends
        BaseReferences<
          _$PrivateAccountDatabase,
          ItineraryDraftStops,
          ItineraryDraftStop
        > {
  $ItineraryDraftStopsReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static ItineraryDrafts _draftIdTable(_$PrivateAccountDatabase db) => db
      .itineraryDrafts
      .createAlias('itinerary_draft_stops__draft_id__itinerary_drafts__id');

  $ItineraryDraftsProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $ItineraryDraftsTableManager(
      $_db,
      $_db.itineraryDrafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ItineraryDraftStopsFilterComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryDraftStops> {
  $ItineraryDraftStopsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $ItineraryDraftsFilterComposer get draftId {
    final $ItineraryDraftsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsFilterComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ItineraryDraftStopsOrderingComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryDraftStops> {
  $ItineraryDraftStopsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poiId => $composableBuilder(
    column: $table.poiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $ItineraryDraftsOrderingComposer get draftId {
    final $ItineraryDraftsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsOrderingComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ItineraryDraftStopsAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryDraftStops> {
  $ItineraryDraftStopsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get poiId =>
      $composableBuilder(column: $table.poiId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $ItineraryDraftsAnnotationComposer get draftId {
    final $ItineraryDraftsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.itineraryDrafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ItineraryDraftsAnnotationComposer(
            $db: $db,
            $table: $db.itineraryDrafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ItineraryDraftStopsTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          ItineraryDraftStops,
          ItineraryDraftStop,
          $ItineraryDraftStopsFilterComposer,
          $ItineraryDraftStopsOrderingComposer,
          $ItineraryDraftStopsAnnotationComposer,
          $ItineraryDraftStopsCreateCompanionBuilder,
          $ItineraryDraftStopsUpdateCompanionBuilder,
          (ItineraryDraftStop, $ItineraryDraftStopsReferences),
          ItineraryDraftStop,
          PrefetchHooks Function({bool draftId})
        > {
  $ItineraryDraftStopsTableManager(
    _$PrivateAccountDatabase db,
    ItineraryDraftStops table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ItineraryDraftStopsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ItineraryDraftStopsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ItineraryDraftStopsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> draftId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> poiId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItineraryDraftStopsCompanion(
                draftId: draftId,
                position: position,
                poiId: poiId,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String draftId,
                required int position,
                required String poiId,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => ItineraryDraftStopsCompanion.insert(
                draftId: draftId,
                position: position,
                poiId: poiId,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ItineraryDraftStops, ItineraryDraftStop>(table),
                  $ItineraryDraftStopsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false}) {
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
                    if (draftId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.draftId,
                        referencedTable: $ItineraryDraftStopsReferences
                            ._draftIdTable(db),
                        referencedColumn: $ItineraryDraftStopsReferences
                            ._draftIdTable(db)
                            .id,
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

typedef $ItineraryDraftStopsProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      ItineraryDraftStops,
      ItineraryDraftStop,
      $ItineraryDraftStopsFilterComposer,
      $ItineraryDraftStopsOrderingComposer,
      $ItineraryDraftStopsAnnotationComposer,
      $ItineraryDraftStopsCreateCompanionBuilder,
      $ItineraryDraftStopsUpdateCompanionBuilder,
      (ItineraryDraftStop, $ItineraryDraftStopsReferences),
      ItineraryDraftStop,
      PrefetchHooks Function({bool draftId})
    >;
typedef $PrivateOwnerCreateCompanionBuilder = PrivateOwnerCompanion Function({
  Value<int> slot,
  required String accountId,
  Value<int> hasSnapshot,
});
typedef $PrivateOwnerUpdateCompanionBuilder = PrivateOwnerCompanion Function({
  Value<int> slot,
  Value<String> accountId,
  Value<int> hasSnapshot,
});

class $PrivateOwnerFilterComposer
    extends Composer<_$PrivateAccountDatabase, PrivateOwner> {
  $PrivateOwnerFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hasSnapshot => $composableBuilder(
    column: $table.hasSnapshot,
    builder: (column) => ColumnFilters(column),
  );
}

class $PrivateOwnerOrderingComposer
    extends Composer<_$PrivateAccountDatabase, PrivateOwner> {
  $PrivateOwnerOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hasSnapshot => $composableBuilder(
    column: $table.hasSnapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PrivateOwnerAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, PrivateOwner> {
  $PrivateOwnerAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get hasSnapshot => $composableBuilder(
    column: $table.hasSnapshot,
    builder: (column) => column,
  );
}

class $PrivateOwnerTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          PrivateOwner,
          PrivateOwnerData,
          $PrivateOwnerFilterComposer,
          $PrivateOwnerOrderingComposer,
          $PrivateOwnerAnnotationComposer,
          $PrivateOwnerCreateCompanionBuilder,
          $PrivateOwnerUpdateCompanionBuilder,
          (
            PrivateOwnerData,
            BaseReferences<
              _$PrivateAccountDatabase,
              PrivateOwner,
              PrivateOwnerData
            >,
          ),
          PrivateOwnerData,
          PrefetchHooks Function()
        > {
  $PrivateOwnerTableManager(_$PrivateAccountDatabase db, PrivateOwner table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PrivateOwnerFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PrivateOwnerOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PrivateOwnerAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> hasSnapshot = const Value.absent(),
              }) => PrivateOwnerCompanion(
                slot: slot,
                accountId: accountId,
                hasSnapshot: hasSnapshot,
              ),
          createCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                required String accountId,
                Value<int> hasSnapshot = const Value.absent(),
              }) => PrivateOwnerCompanion.insert(
                slot: slot,
                accountId: accountId,
                hasSnapshot: hasSnapshot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PrivateOwner, PrivateOwnerData>(table),
                  BaseReferences<
                    _$PrivateAccountDatabase,
                    PrivateOwner,
                    PrivateOwnerData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PrivateOwnerProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      PrivateOwner,
      PrivateOwnerData,
      $PrivateOwnerFilterComposer,
      $PrivateOwnerOrderingComposer,
      $PrivateOwnerAnnotationComposer,
      $PrivateOwnerCreateCompanionBuilder,
      $PrivateOwnerUpdateCompanionBuilder,
      (
        PrivateOwnerData,
        BaseReferences<
          _$PrivateAccountDatabase,
          PrivateOwner,
          PrivateOwnerData
        >,
      ),
      PrivateOwnerData,
      PrefetchHooks Function()
    >;
typedef $FavoriteRecordsCreateCompanionBuilder =
    FavoriteRecordsCompanion Function({
      required String id,
      Value<String?> poiId,
      Value<String?> eventId,
      required String version,
      required int deleted,
      Value<int> rowid,
    });
typedef $FavoriteRecordsUpdateCompanionBuilder =
    FavoriteRecordsCompanion Function({
      Value<String> id,
      Value<String?> poiId,
      Value<String?> eventId,
      Value<String> version,
      Value<int> deleted,
      Value<int> rowid,
    });

class $FavoriteRecordsFilterComposer
    extends Composer<_$PrivateAccountDatabase, FavoriteRecords> {
  $FavoriteRecordsFilterComposer({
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

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $FavoriteRecordsOrderingComposer
    extends Composer<_$PrivateAccountDatabase, FavoriteRecords> {
  $FavoriteRecordsOrderingComposer({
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

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $FavoriteRecordsAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, FavoriteRecords> {
  $FavoriteRecordsAnnotationComposer({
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

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);
}

class $FavoriteRecordsTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          FavoriteRecords,
          FavoriteRecord,
          $FavoriteRecordsFilterComposer,
          $FavoriteRecordsOrderingComposer,
          $FavoriteRecordsAnnotationComposer,
          $FavoriteRecordsCreateCompanionBuilder,
          $FavoriteRecordsUpdateCompanionBuilder,
          (
            FavoriteRecord,
            BaseReferences<
              _$PrivateAccountDatabase,
              FavoriteRecords,
              FavoriteRecord
            >,
          ),
          FavoriteRecord,
          PrefetchHooks Function()
        > {
  $FavoriteRecordsTableManager(
    _$PrivateAccountDatabase db,
    FavoriteRecords table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FavoriteRecordsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FavoriteRecordsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FavoriteRecordsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> poiId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<int> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteRecordsCompanion(
                id: id,
                poiId: poiId,
                eventId: eventId,
                version: version,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> poiId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                required String version,
                required int deleted,
                Value<int> rowid = const Value.absent(),
              }) => FavoriteRecordsCompanion.insert(
                id: id,
                poiId: poiId,
                eventId: eventId,
                version: version,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<FavoriteRecords, FavoriteRecord>(table),
                  BaseReferences<
                    _$PrivateAccountDatabase,
                    FavoriteRecords,
                    FavoriteRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $FavoriteRecordsProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      FavoriteRecords,
      FavoriteRecord,
      $FavoriteRecordsFilterComposer,
      $FavoriteRecordsOrderingComposer,
      $FavoriteRecordsAnnotationComposer,
      $FavoriteRecordsCreateCompanionBuilder,
      $FavoriteRecordsUpdateCompanionBuilder,
      (
        FavoriteRecord,
        BaseReferences<
          _$PrivateAccountDatabase,
          FavoriteRecords,
          FavoriteRecord
        >,
      ),
      FavoriteRecord,
      PrefetchHooks Function()
    >;
typedef $PendingFavoriteOperationsCreateCompanionBuilder =
    PendingFavoriteOperationsCompanion Function({
      required String operationId,
      required String targetId,
      required String baseVersion,
      required int save,
      Value<int> rowid,
    });
typedef $PendingFavoriteOperationsUpdateCompanionBuilder =
    PendingFavoriteOperationsCompanion Function({
      Value<String> operationId,
      Value<String> targetId,
      Value<String> baseVersion,
      Value<int> save,
      Value<int> rowid,
    });

class $PendingFavoriteOperationsFilterComposer
    extends Composer<_$PrivateAccountDatabase, PendingFavoriteOperations> {
  $PendingFavoriteOperationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get save => $composableBuilder(
    column: $table.save,
    builder: (column) => ColumnFilters(column),
  );
}

class $PendingFavoriteOperationsOrderingComposer
    extends Composer<_$PrivateAccountDatabase, PendingFavoriteOperations> {
  $PendingFavoriteOperationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get save => $composableBuilder(
    column: $table.save,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PendingFavoriteOperationsAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, PendingFavoriteOperations> {
  $PendingFavoriteOperationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get save =>
      $composableBuilder(column: $table.save, builder: (column) => column);
}

class $PendingFavoriteOperationsTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          PendingFavoriteOperations,
          PendingFavoriteOperation,
          $PendingFavoriteOperationsFilterComposer,
          $PendingFavoriteOperationsOrderingComposer,
          $PendingFavoriteOperationsAnnotationComposer,
          $PendingFavoriteOperationsCreateCompanionBuilder,
          $PendingFavoriteOperationsUpdateCompanionBuilder,
          (
            PendingFavoriteOperation,
            BaseReferences<
              _$PrivateAccountDatabase,
              PendingFavoriteOperations,
              PendingFavoriteOperation
            >,
          ),
          PendingFavoriteOperation,
          PrefetchHooks Function()
        > {
  $PendingFavoriteOperationsTableManager(
    _$PrivateAccountDatabase db,
    PendingFavoriteOperations table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PendingFavoriteOperationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PendingFavoriteOperationsOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $PendingFavoriteOperationsAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String> baseVersion = const Value.absent(),
                Value<int> save = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingFavoriteOperationsCompanion(
                operationId: operationId,
                targetId: targetId,
                baseVersion: baseVersion,
                save: save,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String targetId,
                required String baseVersion,
                required int save,
                Value<int> rowid = const Value.absent(),
              }) => PendingFavoriteOperationsCompanion.insert(
                operationId: operationId,
                targetId: targetId,
                baseVersion: baseVersion,
                save: save,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    PendingFavoriteOperations,
                    PendingFavoriteOperation
                  >(table),
                  BaseReferences<
                    _$PrivateAccountDatabase,
                    PendingFavoriteOperations,
                    PendingFavoriteOperation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PendingFavoriteOperationsProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      PendingFavoriteOperations,
      PendingFavoriteOperation,
      $PendingFavoriteOperationsFilterComposer,
      $PendingFavoriteOperationsOrderingComposer,
      $PendingFavoriteOperationsAnnotationComposer,
      $PendingFavoriteOperationsCreateCompanionBuilder,
      $PendingFavoriteOperationsUpdateCompanionBuilder,
      (
        PendingFavoriteOperation,
        BaseReferences<
          _$PrivateAccountDatabase,
          PendingFavoriteOperations,
          PendingFavoriteOperation
        >,
      ),
      PendingFavoriteOperation,
      PrefetchHooks Function()
    >;
typedef $ItineraryListSnapshotCreateCompanionBuilder =
    ItineraryListSnapshotCompanion Function({
      Value<int> slot,
      required String payload,
    });
typedef $ItineraryListSnapshotUpdateCompanionBuilder =
    ItineraryListSnapshotCompanion Function({
      Value<int> slot,
      Value<String> payload,
    });

class $ItineraryListSnapshotFilterComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryListSnapshot> {
  $ItineraryListSnapshotFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $ItineraryListSnapshotOrderingComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryListSnapshot> {
  $ItineraryListSnapshotOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ItineraryListSnapshotAnnotationComposer
    extends Composer<_$PrivateAccountDatabase, ItineraryListSnapshot> {
  $ItineraryListSnapshotAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $ItineraryListSnapshotTableManager
    extends
        RootTableManager<
          _$PrivateAccountDatabase,
          ItineraryListSnapshot,
          ItineraryListSnapshotData,
          $ItineraryListSnapshotFilterComposer,
          $ItineraryListSnapshotOrderingComposer,
          $ItineraryListSnapshotAnnotationComposer,
          $ItineraryListSnapshotCreateCompanionBuilder,
          $ItineraryListSnapshotUpdateCompanionBuilder,
          (
            ItineraryListSnapshotData,
            BaseReferences<
              _$PrivateAccountDatabase,
              ItineraryListSnapshot,
              ItineraryListSnapshotData
            >,
          ),
          ItineraryListSnapshotData,
          PrefetchHooks Function()
        > {
  $ItineraryListSnapshotTableManager(
    _$PrivateAccountDatabase db,
    ItineraryListSnapshot table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ItineraryListSnapshotFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ItineraryListSnapshotOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ItineraryListSnapshotAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> slot = const Value.absent(),
            Value<String> payload = const Value.absent(),
          }) => ItineraryListSnapshotCompanion(slot: slot, payload: payload),
          createCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                required String payload,
              }) => ItineraryListSnapshotCompanion.insert(
                slot: slot,
                payload: payload,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ItineraryListSnapshot, ItineraryListSnapshotData>(
                    table,
                  ),
                  BaseReferences<
                    _$PrivateAccountDatabase,
                    ItineraryListSnapshot,
                    ItineraryListSnapshotData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ItineraryListSnapshotProcessedTableManager =
    ProcessedTableManager<
      _$PrivateAccountDatabase,
      ItineraryListSnapshot,
      ItineraryListSnapshotData,
      $ItineraryListSnapshotFilterComposer,
      $ItineraryListSnapshotOrderingComposer,
      $ItineraryListSnapshotAnnotationComposer,
      $ItineraryListSnapshotCreateCompanionBuilder,
      $ItineraryListSnapshotUpdateCompanionBuilder,
      (
        ItineraryListSnapshotData,
        BaseReferences<
          _$PrivateAccountDatabase,
          ItineraryListSnapshot,
          ItineraryListSnapshotData
        >,
      ),
      ItineraryListSnapshotData,
      PrefetchHooks Function()
    >;

class $PrivateAccountDatabaseManager {
  final _$PrivateAccountDatabase _db;
  $PrivateAccountDatabaseManager(this._db);
  $ItineraryDraftsTableManager get itineraryDrafts =>
      $ItineraryDraftsTableManager(_db, _db.itineraryDrafts);
  $RecoveredItineraryReferencesTableManager get recoveredItineraryReferences =>
      $RecoveredItineraryReferencesTableManager(
        _db,
        _db.recoveredItineraryReferences,
      );
  $PendingItineraryReplacesTableManager get pendingItineraryReplaces =>
      $PendingItineraryReplacesTableManager(_db, _db.pendingItineraryReplaces);
  $ConfirmedItineraryReplacesTableManager get confirmedItineraryReplaces =>
      $ConfirmedItineraryReplacesTableManager(
        _db,
        _db.confirmedItineraryReplaces,
      );
  $PendingItineraryCreatesTableManager get pendingItineraryCreates =>
      $PendingItineraryCreatesTableManager(_db, _db.pendingItineraryCreates);
  $ConfirmedItineraryCreatesTableManager get confirmedItineraryCreates =>
      $ConfirmedItineraryCreatesTableManager(
        _db,
        _db.confirmedItineraryCreates,
      );
  $ItineraryDraftStopsTableManager get itineraryDraftStops =>
      $ItineraryDraftStopsTableManager(_db, _db.itineraryDraftStops);
  $PrivateOwnerTableManager get privateOwner =>
      $PrivateOwnerTableManager(_db, _db.privateOwner);
  $FavoriteRecordsTableManager get favoriteRecords =>
      $FavoriteRecordsTableManager(_db, _db.favoriteRecords);
  $PendingFavoriteOperationsTableManager get pendingFavoriteOperations =>
      $PendingFavoriteOperationsTableManager(
        _db,
        _db.pendingFavoriteOperations,
      );
  $ItineraryListSnapshotTableManager get itineraryListSnapshot =>
      $ItineraryListSnapshotTableManager(_db, _db.itineraryListSnapshot);
}
