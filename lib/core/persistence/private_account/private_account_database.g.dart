// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'private_account_database.dart';

// ignore_for_file: type=lint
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

abstract class _$PrivateAccountDatabase extends GeneratedDatabase {
  _$PrivateAccountDatabase(QueryExecutor e) : super(e);
  $PrivateAccountDatabaseManager get managers =>
      $PrivateAccountDatabaseManager(this);
  late final PrivateOwner privateOwner = PrivateOwner(this);
  late final FavoriteRecords favoriteRecords = FavoriteRecords(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    privateOwner,
    favoriteRecords,
  ];
}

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

class $PrivateAccountDatabaseManager {
  final _$PrivateAccountDatabase _db;
  $PrivateAccountDatabaseManager(this._db);
  $PrivateOwnerTableManager get privateOwner =>
      $PrivateOwnerTableManager(_db, _db.privateOwner);
  $FavoriteRecordsTableManager get favoriteRecords =>
      $FavoriteRecordsTableManager(_db, _db.favoriteRecords);
}
