import 'dart:io';

import 'package:drift/drift.dart' show Variable;

import '../../../../core/persistence/private_account/private_account_store.dart';
import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../domain/entities/favorite_record.dart';
import '../../domain/entities/favorite_edit_state.dart';
import '../../domain/repositories/favorite_edits_store.dart';
import '../../../sync/domain/entities/pending_favorite_operation.dart';
import '../../../sync/domain/entities/favorite_sync_receipt.dart';
import '../../domain/repositories/favorites_cache.dart';

/// Caller supplies an exclusive, trusted app-private directory. No encryption
/// or backup policy is provided here. Never pass a public/external directory.
final class PrivateFavoritesStore
    implements FavoritesCache, FavoriteEditsStore {
  PrivateFavoritesStore(Directory root) : _accounts = PrivateAccountStore(root);
  PrivateFavoritesStore.withAccounts(this._accounts);
  final PrivateAccountStore _accounts;

  Future<T> _use<T>(
    String accountId,
    Future<T> Function(PrivateAccountDatabase) action,
  ) => _accounts.use(accountId, action);

  /// Null means never downloaded; an empty list is a confirmed empty snapshot.
  @override
  Future<List<FavoriteRecord>?> read(String accountId) => _use(accountId, (
    db,
  ) async {
    final owner = await db
        .customSelect('SELECT has_snapshot FROM private_owner WHERE slot = 1')
        .getSingle();
    if (owner.read<int>('has_snapshot') == 0) {
      return null;
    }
    final rows = await db
        .customSelect(
          'SELECT id, poi_id, event_id, version, deleted FROM favorite_records ORDER BY id LIMIT 1001',
        )
        .get();
    return FavoriteRecord.validatedList(
      rows.map(
        (row) => FavoriteRecord(
          id: row.read<String>('id'),
          poiId: row.readNullable<String>('poi_id'),
          eventId: row.readNullable<String>('event_id'),
          version: row.read<String>('version'),
          deleted: row.read<int>('deleted') == 1,
        ),
      ),
    );
  });

  /// Atomic replacement of server snapshot only; does not edit local favorites
  /// or discard pending operations; their base versions are immutable.
  @override
  Future<void> replace(String accountId, List<FavoriteRecord> records) {
    final checked = FavoriteRecord.validatedList(records);
    return _use(accountId, (db) => _replace(db, checked));
  }

  Future<void> _replace(
    PrivateAccountDatabase db,
    List<FavoriteRecord> checked,
  ) async {
    await db.customStatement('DELETE FROM favorite_records');
    for (final row in checked) {
      await db.customStatement(
        'INSERT INTO favorite_records (id, poi_id, event_id, version, deleted) VALUES (?, ?, ?, ?, ?)',
        [row.id, row.poiId, row.eventId, row.version, row.deleted ? 1 : 0],
      );
    }
    await db.customStatement(
      'UPDATE private_owner SET has_snapshot = 1 WHERE slot = 1',
    );
  }

  @override
  Future<FavoriteEditState> complete(
    String accountId,
    PendingFavoriteOperation operation,
    FavoriteSyncReceipt receipt,
    List<FavoriteRecord> snapshot,
  ) {
    final checked = FavoriteRecord.validatedList(snapshot);
    receipt.verifySnapshot(operation, checked);
    return _use(accountId, (db) async {
      final before = await _inspect(db, operation.targetId);
      final current = before.pending;
      if (!before.hasSnapshot ||
          current == null ||
          current.operationId != operation.operationId ||
          current.baseVersion != operation.baseVersion ||
          current.save != operation.save) {
        throw StateError('La operación pendiente cambió.');
      }
      await _replace(db, checked);
      await db.customStatement(
        'DELETE FROM pending_favorite_operations WHERE operation_id = ?',
        [operation.operationId],
      );
      return _inspect(db, operation.targetId);
    });
  }

  Future<FavoriteEditState> _inspect(
    PrivateAccountDatabase db,
    String poiId,
  ) async {
    if (!FavoriteRecord.validId(poiId)) {
      throw ArgumentError('Lugar no válido.');
    }
    final owner = await db
        .customSelect('SELECT has_snapshot FROM private_owner WHERE slot = 1')
        .getSingle();
    final confirmed = await db
        .customSelect(
          'SELECT deleted FROM favorite_records WHERE poi_id = ?',
          variables: [Variable<String>(poiId)],
        )
        .getSingleOrNull();
    final row = await db
        .customSelect(
          'SELECT operation_id, target_id, base_version, save FROM pending_favorite_operations WHERE target_id = ?',
          variables: [Variable<String>(poiId)],
        )
        .getSingleOrNull();
    return FavoriteEditState(
      hasSnapshot: owner.read<int>('has_snapshot') == 1,
      confirmedSaved: confirmed != null && confirmed.read<int>('deleted') == 0,
      pending: row == null
          ? null
          : PendingFavoriteOperation(
              operationId: row.read<String>('operation_id'),
              targetId: row.read<String>('target_id'),
              baseVersion: row.read<String>('base_version'),
              save: row.read<int>('save') == 1,
            ),
    );
  }

  /// Stable bounded enumeration, independent of the server snapshot.
  @override
  Future<List<PendingFavoriteOperation>> pending(String accountId) =>
      _use(accountId, (db) async {
        final rows = await db
            .customSelect(
              'SELECT operation_id, target_id, base_version, save FROM pending_favorite_operations ORDER BY operation_id LIMIT 1001',
            )
            .get();
        if (rows.length > 1000) {
          throw StateError('Cola privada fuera del límite.');
        }
        return List.unmodifiable(
          rows.map(
            (row) => PendingFavoriteOperation(
              operationId: row.read<String>('operation_id'),
              targetId: row.read<String>('target_id'),
              baseVersion: row.read<String>('base_version'),
              save: row.read<int>('save') == 1,
            ),
          ),
        );
      });

  @override
  Future<FavoriteEditState> inspect(String accountId, String poiId) =>
      _use(accountId, (db) => _inspect(db, poiId));

  @override
  Future<FavoriteEditState> stage(
    String accountId,
    String poiId, {
    required bool save,
  }) => _use(accountId, (db) async {
    final state = await _inspect(db, poiId);
    if (!state.hasSnapshot) {
      throw StateError('Primero consulta el inventario remoto de favoritos.');
    }
    final previous = state.pending;
    if (previous != null) {
      if (previous.save != save) {
        throw StateError('Ya existe una operación pendiente para el lugar.');
      }
      return state;
    }
    if (state.confirmedSaved == save) {
      return state;
    }
    final count = await db
        .customSelect('SELECT count(*) AS n FROM pending_favorite_operations')
        .getSingle();
    if (count.read<int>('n') >= 1000) {
      throw StateError('Cola privada llena.');
    }
    final confirmed = await db
        .customSelect(
          'SELECT version FROM favorite_records WHERE poi_id = ?',
          variables: [Variable<String>(poiId)],
        )
        .getSingleOrNull();
    final operation = PendingFavoriteOperation(
      operationId: PendingFavoriteOperation.newId(),
      targetId: poiId,
      baseVersion: confirmed?.read<String>('version') ?? '0',
      save: save,
    );
    await db.customStatement(
      'INSERT INTO pending_favorite_operations (operation_id, target_id, base_version, save) VALUES (?, ?, ?, ?)',
      [
        operation.operationId,
        operation.targetId,
        operation.baseVersion,
        operation.save ? 1 : 0,
      ],
    );
    return FavoriteEditState(
      hasSnapshot: true,
      confirmedSaved: state.confirmedSaved,
      pending: operation,
    );
  });
}
