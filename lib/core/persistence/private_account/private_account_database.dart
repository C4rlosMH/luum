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
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from >= 1 && from <= 8 && to == 9) {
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
          await m.createTable(recoveredItineraryReferences);
        });
        return;
      }
      throw StateError('Migración privada no soportada: $from -> $to');
    },
  );
}
