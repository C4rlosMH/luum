import 'package:drift/drift.dart';

part 'private_account_database.g.dart';

/// Independent schema; not part of the public catalog's v2 migrations.
@DriftDatabase(include: {'private_account.drift'})
class PrivateAccountDatabase extends _$PrivateAccountDatabase {
  PrivateAccountDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from >= 1 && from <= 3 && to == 4) {
        await transaction(() async {
          if (from == 1) {
            await m.createTable(pendingFavoriteOperations);
          }
          if (from <= 2) {
            await m.createTable(itineraryListSnapshot);
          }
          await m.createTable(itineraryDrafts);
        });
        return;
      }
      throw StateError('Migración privada no soportada: $from -> $to');
    },
  );
}
