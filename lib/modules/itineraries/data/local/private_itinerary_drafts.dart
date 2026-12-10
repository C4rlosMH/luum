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

  Future<List<ItineraryDraft>> _list(PrivateAccountDatabase db) async {
    final rows = await db
        .customSelect(
          'SELECT id, name, start_date, end_date FROM itinerary_drafts ORDER BY id LIMIT 51',
        )
        .get();
    if (rows.length > maxDrafts) {
      throw StateError('Demasiados borradores locales.');
    }
    return List.unmodifiable(
      rows.map(
        (row) => ItineraryDraft(
          id: row.read<String>('id'),
          name: row.read<String>('name'),
          startDate: row.readNullable<String>('start_date'),
          endDate: row.readNullable<String>('end_date'),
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
  }) => _accounts.use(accountId, (db) async {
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
    return _list(db);
  });
}
