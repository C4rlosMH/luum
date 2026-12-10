import 'dart:io';

import '../../../../core/persistence/connection/sqlite_connection.dart';
import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../domain/entities/favorite_record.dart';
import '../../domain/repositories/favorites_cache.dart';

/// Caller supplies an exclusive, trusted app-private directory. No encryption
/// or backup policy is provided here. Never pass a public/external directory.
final class PrivateFavoritesStore implements FavoritesCache {
  PrivateFavoritesStore(this._root);
  final Directory _root;
  bool _busy = false;

  Future<T> _use<T>(
    String accountId,
    Future<T> Function(PrivateAccountDatabase) action,
  ) async {
    if (!FavoriteRecord.validId(accountId)) {
      throw ArgumentError('Identidad de cuenta no válida.');
    }
    if (_busy) {
      throw StateError('Almacén privado ocupado.');
    }
    _busy = true;
    PrivateAccountDatabase? db;
    try {
      if (await FileSystemEntity.type(_root.path, followLinks: false) !=
          FileSystemEntityType.directory) {
        throw StateError('Directorio privado no válido.');
      }
      final file = File.fromUri(
        _root.absolute.uri.resolve('account-$accountId.sqlite'),
      );
      final type = await FileSystemEntity.type(file.path, followLinks: false);
      if (type != FileSystemEntityType.notFound &&
          type != FileSystemEntityType.file) {
        throw StateError('Archivo privado no válido.');
      }
      final database = PrivateAccountDatabase(SqliteConnection.openFile(file));
      db = database;
      return await database.transaction(() async {
        final owner = await database
            .customSelect('SELECT account_id FROM private_owner WHERE slot = 1')
            .getSingleOrNull();
        if (owner == null) {
          final rows = await database
              .customSelect('SELECT count(*) AS n FROM favorite_records')
              .getSingle();
          if (rows.read<int>('n') != 0) {
            throw StateError('Almacén privado sin propietario.');
          }
          await database.customStatement(
            'INSERT INTO private_owner (slot, account_id) VALUES (1, ?)',
            [accountId],
          );
        } else if (owner.read<String>('account_id') != accountId) {
          throw StateError('El archivo pertenece a otra cuenta.');
        }
        return action(database);
      });
    } finally {
      try {
        await db?.close();
      } finally {
        _busy = false;
      }
    }
  }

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
  /// or discard a pending queue (there is no queue in this increment).
  @override
  Future<void> replace(String accountId, List<FavoriteRecord> records) {
    final checked = FavoriteRecord.validatedList(records);
    return _use(accountId, (db) async {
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
    });
  }
}
