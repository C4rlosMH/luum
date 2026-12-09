// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sqlite_connection_test.dart';

// ignore_for_file: type=lint
class $ProbeParentsTable extends ProbeParents
    with TableInfo<$ProbeParentsTable, ProbeParent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProbeParentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'probe_parents';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProbeParent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProbeParent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProbeParent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
    );
  }

  @override
  $ProbeParentsTable createAlias(String alias) {
    return $ProbeParentsTable(attachedDatabase, alias);
  }
}

class ProbeParent extends DataClass implements Insertable<ProbeParent> {
  final int id;
  const ProbeParent({required this.id});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    return map;
  }

  ProbeParentsCompanion toCompanion(bool nullToAbsent) {
    return ProbeParentsCompanion(id: Value(id));
  }

  factory ProbeParent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProbeParent(id: serializer.fromJson<int>(json['id']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<int>(id)};
  }

  ProbeParent copyWith({int? id}) => ProbeParent(id: id ?? this.id);
  ProbeParent copyWithCompanion(ProbeParentsCompanion data) {
    return ProbeParent(id: data.id.present ? data.id.value : this.id);
  }

  @override
  String toString() {
    return (StringBuffer('ProbeParent(')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => id.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ProbeParent && other.id == this.id);
}

class ProbeParentsCompanion extends UpdateCompanion<ProbeParent> {
  final Value<int> id;
  const ProbeParentsCompanion({this.id = const Value.absent()});
  ProbeParentsCompanion.insert({this.id = const Value.absent()});
  static Insertable<ProbeParent> custom({Expression<int>? id}) {
    return RawValuesInsertable({if (id != null) 'id': id});
  }

  ProbeParentsCompanion copyWith({Value<int>? id}) {
    return ProbeParentsCompanion(id: id ?? this.id);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProbeParentsCompanion(')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }
}

class $ProbeChildrenTable extends ProbeChildren
    with TableInfo<$ProbeChildrenTable, ProbeChildrenData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProbeChildrenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES probe_parents (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, parentId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'probe_children';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProbeChildrenData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_parentIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProbeChildrenData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProbeChildrenData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      )!,
    );
  }

  @override
  $ProbeChildrenTable createAlias(String alias) {
    return $ProbeChildrenTable(attachedDatabase, alias);
  }
}

class ProbeChildrenData extends DataClass
    implements Insertable<ProbeChildrenData> {
  final int id;
  final int parentId;
  const ProbeChildrenData({required this.id, required this.parentId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['parent_id'] = Variable<int>(parentId);
    return map;
  }

  ProbeChildrenCompanion toCompanion(bool nullToAbsent) {
    return ProbeChildrenCompanion(id: Value(id), parentId: Value(parentId));
  }

  factory ProbeChildrenData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProbeChildrenData(
      id: serializer.fromJson<int>(json['id']),
      parentId: serializer.fromJson<int>(json['parentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'parentId': serializer.toJson<int>(parentId),
    };
  }

  ProbeChildrenData copyWith({int? id, int? parentId}) =>
      ProbeChildrenData(id: id ?? this.id, parentId: parentId ?? this.parentId);
  ProbeChildrenData copyWithCompanion(ProbeChildrenCompanion data) {
    return ProbeChildrenData(
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProbeChildrenData(')
          ..write('id: $id, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, parentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProbeChildrenData &&
          other.id == this.id &&
          other.parentId == this.parentId);
}

class ProbeChildrenCompanion extends UpdateCompanion<ProbeChildrenData> {
  final Value<int> id;
  final Value<int> parentId;
  const ProbeChildrenCompanion({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
  });
  ProbeChildrenCompanion.insert({
    this.id = const Value.absent(),
    required int parentId,
  }) : parentId = Value(parentId);
  static Insertable<ProbeChildrenData> custom({
    Expression<int>? id,
    Expression<int>? parentId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
    });
  }

  ProbeChildrenCompanion copyWith({Value<int>? id, Value<int>? parentId}) {
    return ProbeChildrenCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProbeChildrenCompanion(')
          ..write('id: $id, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }
}

abstract class _$ProbeDatabase extends GeneratedDatabase {
  _$ProbeDatabase(QueryExecutor e) : super(e);
  $ProbeDatabaseManager get managers => $ProbeDatabaseManager(this);
  late final $ProbeParentsTable probeParents = $ProbeParentsTable(this);
  late final $ProbeChildrenTable probeChildren = $ProbeChildrenTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    probeParents,
    probeChildren,
  ];
}

typedef $$ProbeParentsTableCreateCompanionBuilder =
    ProbeParentsCompanion Function({Value<int> id});
typedef $$ProbeParentsTableUpdateCompanionBuilder =
    ProbeParentsCompanion Function({Value<int> id});

final class $$ProbeParentsTableReferences
    extends BaseReferences<_$ProbeDatabase, $ProbeParentsTable, ProbeParent> {
  $$ProbeParentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProbeChildrenTable, List<ProbeChildrenData>>
  _probeChildrenRefsTable(_$ProbeDatabase db) => MultiTypedResultKey.fromTable(
    db.probeChildren,
    aliasName: 'probe_parents__id__probe_children__parent_id',
  );

  $$ProbeChildrenTableProcessedTableManager get probeChildrenRefs {
    final manager = $$ProbeChildrenTableTableManager(
      $_db,
      $_db.probeChildren,
    ).filter((f) => f.parentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_probeChildrenRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProbeParentsTableFilterComposer
    extends Composer<_$ProbeDatabase, $ProbeParentsTable> {
  $$ProbeParentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> probeChildrenRefs(
    Expression<bool> Function($$ProbeChildrenTableFilterComposer f) f,
  ) {
    final $$ProbeChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.probeChildren,
      getReferencedColumn: (t) => t.parentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProbeChildrenTableFilterComposer(
            $db: $db,
            $table: $db.probeChildren,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProbeParentsTableOrderingComposer
    extends Composer<_$ProbeDatabase, $ProbeParentsTable> {
  $$ProbeParentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProbeParentsTableAnnotationComposer
    extends Composer<_$ProbeDatabase, $ProbeParentsTable> {
  $$ProbeParentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  Expression<T> probeChildrenRefs<T extends Object>(
    Expression<T> Function($$ProbeChildrenTableAnnotationComposer a) f,
  ) {
    final $$ProbeChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.probeChildren,
      getReferencedColumn: (t) => t.parentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProbeChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.probeChildren,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProbeParentsTableTableManager
    extends
        RootTableManager<
          _$ProbeDatabase,
          $ProbeParentsTable,
          ProbeParent,
          $$ProbeParentsTableFilterComposer,
          $$ProbeParentsTableOrderingComposer,
          $$ProbeParentsTableAnnotationComposer,
          $$ProbeParentsTableCreateCompanionBuilder,
          $$ProbeParentsTableUpdateCompanionBuilder,
          (ProbeParent, $$ProbeParentsTableReferences),
          ProbeParent,
          PrefetchHooks Function({bool probeChildrenRefs})
        > {
  $$ProbeParentsTableTableManager(_$ProbeDatabase db, $ProbeParentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProbeParentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProbeParentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProbeParentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({Value<int> id = const Value.absent()}) =>
              ProbeParentsCompanion(id: id),
          createCompanionCallback: ({Value<int> id = const Value.absent()}) =>
              ProbeParentsCompanion.insert(id: id),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProbeParentsTable, ProbeParent>(table),
                  $$ProbeParentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({probeChildrenRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (probeChildrenRefs) db.probeChildren,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (probeChildrenRefs)
                    await $_getPrefetchedDataByColumns<
                      ProbeParent,
                      $ProbeParentsTable,
                      ProbeChildrenData,
                      $ProbeChildrenTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProbeParentsTableReferences
                          ._probeChildrenRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProbeParentsTableReferences(
                            db,
                            table,
                            p0,
                          ).probeChildrenRefs,
                      currentColumn: 'id',
                      referencedColumn: 'parent_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProbeParentsTableProcessedTableManager =
    ProcessedTableManager<
      _$ProbeDatabase,
      $ProbeParentsTable,
      ProbeParent,
      $$ProbeParentsTableFilterComposer,
      $$ProbeParentsTableOrderingComposer,
      $$ProbeParentsTableAnnotationComposer,
      $$ProbeParentsTableCreateCompanionBuilder,
      $$ProbeParentsTableUpdateCompanionBuilder,
      (ProbeParent, $$ProbeParentsTableReferences),
      ProbeParent,
      PrefetchHooks Function({bool probeChildrenRefs})
    >;
typedef $$ProbeChildrenTableCreateCompanionBuilder =
    ProbeChildrenCompanion Function({Value<int> id, required int parentId});
typedef $$ProbeChildrenTableUpdateCompanionBuilder =
    ProbeChildrenCompanion Function({Value<int> id, Value<int> parentId});

final class $$ProbeChildrenTableReferences
    extends
        BaseReferences<
          _$ProbeDatabase,
          $ProbeChildrenTable,
          ProbeChildrenData
        > {
  $$ProbeChildrenTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProbeParentsTable _parentIdTable(_$ProbeDatabase db) => db
      .probeParents
      .createAlias('probe_children__parent_id__probe_parents__id');

  $$ProbeParentsTableProcessedTableManager get parentId {
    final $_column = $_itemColumn<int>('parent_id')!;

    final manager = $$ProbeParentsTableTableManager(
      $_db,
      $_db.probeParents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProbeChildrenTableFilterComposer
    extends Composer<_$ProbeDatabase, $ProbeChildrenTable> {
  $$ProbeChildrenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  $$ProbeParentsTableFilterComposer get parentId {
    final $$ProbeParentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.probeParents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProbeParentsTableFilterComposer(
            $db: $db,
            $table: $db.probeParents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProbeChildrenTableOrderingComposer
    extends Composer<_$ProbeDatabase, $ProbeChildrenTable> {
  $$ProbeChildrenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProbeParentsTableOrderingComposer get parentId {
    final $$ProbeParentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.probeParents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProbeParentsTableOrderingComposer(
            $db: $db,
            $table: $db.probeParents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProbeChildrenTableAnnotationComposer
    extends Composer<_$ProbeDatabase, $ProbeChildrenTable> {
  $$ProbeChildrenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  $$ProbeParentsTableAnnotationComposer get parentId {
    final $$ProbeParentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.probeParents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProbeParentsTableAnnotationComposer(
            $db: $db,
            $table: $db.probeParents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProbeChildrenTableTableManager
    extends
        RootTableManager<
          _$ProbeDatabase,
          $ProbeChildrenTable,
          ProbeChildrenData,
          $$ProbeChildrenTableFilterComposer,
          $$ProbeChildrenTableOrderingComposer,
          $$ProbeChildrenTableAnnotationComposer,
          $$ProbeChildrenTableCreateCompanionBuilder,
          $$ProbeChildrenTableUpdateCompanionBuilder,
          (ProbeChildrenData, $$ProbeChildrenTableReferences),
          ProbeChildrenData,
          PrefetchHooks Function({bool parentId})
        > {
  $$ProbeChildrenTableTableManager(
    _$ProbeDatabase db,
    $ProbeChildrenTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProbeChildrenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProbeChildrenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProbeChildrenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> parentId = const Value.absent(),
          }) => ProbeChildrenCompanion(id: id, parentId: parentId),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int parentId,
          }) => ProbeChildrenCompanion.insert(id: id, parentId: parentId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProbeChildrenTable, ProbeChildrenData>(table),
                  $$ProbeChildrenTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({parentId = false}) {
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
                    if (parentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.parentId,
                        referencedTable: $$ProbeChildrenTableReferences
                            ._parentIdTable(db),
                        referencedColumn: $$ProbeChildrenTableReferences
                            ._parentIdTable(db)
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

typedef $$ProbeChildrenTableProcessedTableManager =
    ProcessedTableManager<
      _$ProbeDatabase,
      $ProbeChildrenTable,
      ProbeChildrenData,
      $$ProbeChildrenTableFilterComposer,
      $$ProbeChildrenTableOrderingComposer,
      $$ProbeChildrenTableAnnotationComposer,
      $$ProbeChildrenTableCreateCompanionBuilder,
      $$ProbeChildrenTableUpdateCompanionBuilder,
      (ProbeChildrenData, $$ProbeChildrenTableReferences),
      ProbeChildrenData,
      PrefetchHooks Function({bool parentId})
    >;

class $ProbeDatabaseManager {
  final _$ProbeDatabase _db;
  $ProbeDatabaseManager(this._db);
  $$ProbeParentsTableTableManager get probeParents =>
      $$ProbeParentsTableTableManager(_db, _db.probeParents);
  $$ProbeChildrenTableTableManager get probeChildren =>
      $$ProbeChildrenTableTableManager(_db, _db.probeChildren);
}
