import 'package:drift/drift.dart';

part 'private_account_database.g.dart';

/// Independent schema; not part of the public catalog's v2 migrations.
@DriftDatabase(
  include: {
    'private_account.drift',
    'itinerary_draft_stops.drift',
    'pending_itinerary_creates.drift',
    'itinerary_replaces.drift',
    'itinerary_recovery.drift',
  },
)
class PrivateAccountDatabase extends _$PrivateAccountDatabase {
  PrivateAccountDatabase(super.executor);

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from >= 1 && from <= 9 && to == 10) {
        await transaction(() async {
          if (from == 1) {
            await m.createTable(pendingFavoriteOperations);
          }
          if (from <= 2) {
            await m.createTable(itineraryListSnapshot);
          }
          if (from <= 3) {
            await m.createTable(itineraryDrafts);
          }
          if (from <= 4) {
            await m.createTable(itineraryDraftStops);
          }
          if (from <= 5) {
            await m.createTable(pendingItineraryCreates);
          }
          if (from <= 6) {
            await m.createTable(confirmedItineraryCreates);
          }
          if (from <= 7) {
            await m.createTable(pendingItineraryReplaces);
            await m.createTable(confirmedItineraryReplaces);
          }
          if (from <= 8) {
            await m.createTable(recoveredItineraryReferences);
          }
          if (from >= 8) {
            // Both tables existed in v8/v9, with an FK to confirmed creates.
            // No other table references them. Keep every column verbatim.
            for (final table in [
              'pending_itinerary_replaces',
              'confirmed_itinerary_replaces',
            ]) {
              final invalid = await customSelect(
                'SELECT r.draft_id FROM $table r LEFT JOIN confirmed_itinerary_creates c ON c.draft_id = r.draft_id WHERE c.draft_id IS NULL LIMIT 1',
              ).getSingleOrNull();
              if (invalid != null) {
                throw StateError(
                  'Actualización histórica sin creación confirmada.',
                );
              }
            }
            await customStatement(
              'ALTER TABLE pending_itinerary_replaces RENAME TO pending_itinerary_replaces_v9',
            );
            await customStatement(
              'ALTER TABLE confirmed_itinerary_replaces RENAME TO confirmed_itinerary_replaces_v9',
            );
            await m.createTable(pendingItineraryReplaces);
            await m.createTable(confirmedItineraryReplaces);
            await customStatement(
              'INSERT INTO pending_itinerary_replaces (operation_id, draft_id, payload) SELECT operation_id, draft_id, payload FROM pending_itinerary_replaces_v9',
            );
            await customStatement(
              'INSERT INTO confirmed_itinerary_replaces (operation_id, draft_id, replayed, version, payload) SELECT operation_id, draft_id, replayed, version, payload FROM confirmed_itinerary_replaces_v9',
            );
            await customStatement('DROP TABLE pending_itinerary_replaces_v9');
            await customStatement('DROP TABLE confirmed_itinerary_replaces_v9');
          }
          if ((await customSelect(
            'PRAGMA foreign_key_check',
          ).get()).isNotEmpty) {
            throw StateError('Integridad referencial privada no válida.');
          }
        });
        return;
      }
      throw StateError('Migración privada no soportada: $from -> $to');
    },
  );
}
