import 'package:drift/drift.dart';

part 'private_account_database.g.dart';

/// Independent schema; not part of the public catalog's v2 migrations.
@DriftDatabase(include: {'private_account.drift', 'itinerary_draft_stops.drift'})
class PrivateAccountDatabase extends _$PrivateAccountDatabase {
  PrivateAccountDatabase(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from >= 1 && from <= 4 && to == 5) {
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
          await m.createTable(itineraryDraftStops);
        });
        return;
      }
      throw StateError('Migración privada no soportada: $from -> $to');
    },
  );
}
