import 'dart:io';

import '../../identity/record_identity.dart';
import '../connection/sqlite_connection.dart';
import 'private_account_database.dart' show PrivateAccountDatabase;

/// Share one instance per trusted app-private root across private repositories.
/// Non-reentrant; the caller must wait for in-flight work before deleting root.
final class PrivateAccountStore {
  PrivateAccountStore(this._root);
  final Directory _root;
  bool _busy = false;

  Future<T> use<T>(
    String accountId,
    Future<T> Function(PrivateAccountDatabase) action,
  ) async {
    if (!RecordIdentity.validId(accountId)) {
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
              .customSelect(
                'SELECT (SELECT count(*) FROM favorite_records) + (SELECT count(*) FROM pending_favorite_operations) + (SELECT count(*) FROM itinerary_list_snapshot) + (SELECT count(*) FROM itinerary_drafts) + (SELECT count(*) FROM itinerary_draft_stops) + (SELECT count(*) FROM pending_itinerary_creates) + (SELECT count(*) FROM confirmed_itinerary_creates) + (SELECT count(*) FROM pending_itinerary_replaces) + (SELECT count(*) FROM confirmed_itinerary_replaces) + (SELECT count(*) FROM recovered_itinerary_references) AS n',
              )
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
}
