import 'package:drift/drift.dart' show Variable;

import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../../../core/persistence/private_account/private_account_store.dart';
import '../../domain/entities/itinerary_draft.dart';
import '../../domain/repositories/itinerary_draft_store.dart';

final class PrivateItineraryDrafts implements ItineraryDraftStore {
  PrivateItineraryDrafts(this._accounts);
  final PrivateAccountStore _accounts;
  static const maxDrafts = 50;

  static Future<List<ItineraryDraft>> _list(PrivateAccountDatabase db) async {
    final rows = await db
        .customSelect(
          'SELECT id, name, start_date, end_date FROM itinerary_drafts ORDER BY id LIMIT 51',
        )
        .get();
    if (rows.length > maxDrafts) {
      throw StateError('Demasiados borradores locales.');
    }
    final stopRows = await db
        .customSelect(
          'SELECT draft_id, position, poi_id, name FROM itinerary_draft_stops ORDER BY draft_id, position LIMIT 5001',
        )
        .get();
    if (stopRows.length > maxDrafts * 100) {
      throw StateError('Demasiadas paradas locales.');
    }
    final stops = <String, List<DraftPlace>>{};
    final ids = rows.map((row) => row.read<String>('id')).toSet();
    for (final row in stopRows) {
      final id = row.read<String>('draft_id');
      final list = stops.putIfAbsent(id, () => []);
      if (!ids.contains(id) || row.read<int>('position') != list.length) {
        throw StateError('Orden de paradas local no válido.');
      }
      list.add(
        DraftPlace(
          id: row.read<String>('poi_id'),
          name: row.read<String>('name'),
        ),
      );
    }
    return List.unmodifiable(
      rows.map(
        (row) => ItineraryDraft(
          id: row.read<String>('id'),
          name: row.read<String>('name'),
          startDate: row.readNullable<String>('start_date'),
          endDate: row.readNullable<String>('end_date'),
          stops: stops[row.read<String>('id')] ?? const [],
        ),
      ),
    );
  }

  @override
  Future<List<ItineraryDraft>> list(String accountId) =>
      _accounts.use(accountId, _list);

  @override
  Future<List<ItineraryDraft>> save(
    String accountId,
    ItineraryDraft draft, {
    required bool create,
  }) => _accounts.use(
    accountId,
    (db) => saveInTransaction(db, draft, create: create),
  );

  /// Reuse the same validation and writes inside an existing account transaction.
  static Future<List<ItineraryDraft>> saveInTransaction(
    PrivateAccountDatabase db,
    ItineraryDraft draft, {
    required bool create,
  }) async {
    if (create) {
      final rows = await _list(db);
      if (rows.length >= maxDrafts) {
        throw StateError('Límite de borradores locales.');
      }
      await db.customStatement(
        'INSERT INTO itinerary_drafts (id, name, start_date, end_date) VALUES (?, ?, ?, ?)',
        [draft.id, draft.name, draft.startDate, draft.endDate],
      );
    } else {
      final exists = await db
          .customSelect(
            'SELECT id FROM itinerary_drafts WHERE id = ?',
            variables: [Variable<String>(draft.id)],
          )
          .getSingleOrNull();
      if (exists == null) {
        throw StateError('Borrador local no encontrado.');
      }
      await db.customStatement(
        'UPDATE itinerary_drafts SET name = ?, start_date = ?, end_date = ? WHERE id = ?',
        [draft.name, draft.startDate, draft.endDate, draft.id],
      );
    }
    await db.customStatement(
      'DELETE FROM itinerary_draft_stops WHERE draft_id = ?',
      [draft.id],
    );
    for (var i = 0; i < draft.stops.length; i++) {
      final place = draft.stops[i];
      await db.customStatement(
        'INSERT INTO itinerary_draft_stops (draft_id, position, poi_id, name) VALUES (?, ?, ?, ?)',
        [draft.id, i, place.id, place.name],
      );
    }
    return _list(db);
  }
}
