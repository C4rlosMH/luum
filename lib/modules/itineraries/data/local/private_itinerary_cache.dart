import 'dart:convert';

import '../../../../core/persistence/private_account/private_account_store.dart';
import '../../domain/entities/itinerary_summary.dart';
import '../../domain/repositories/itinerary_repository.dart';
import '../models/itinerary_list_codec.dart';

final class PrivateItineraryCache implements ItineraryCache {
  PrivateItineraryCache(this._accounts);
  final PrivateAccountStore _accounts;

  @override
  Future<List<ItinerarySummary>?> read(String accountId) => _accounts.use(
    accountId,
    (db) async {
      final row = await db
          .customSelect(
            'SELECT payload FROM itinerary_list_snapshot WHERE slot = 1',
          )
          .getSingleOrNull();
      return row == null
          ? null
          : ItineraryListCodec.decode(jsonDecode(row.read<String>('payload')));
    },
  );

  @override
  Future<void> replace(String accountId, List<ItinerarySummary> rows) {
    final payload = ItineraryListCodec.encode(rows);
    return _accounts.use(accountId, (db) async {
      await db.customStatement(
        'INSERT INTO itinerary_list_snapshot (slot, payload) VALUES (1, ?) ON CONFLICT(slot) DO UPDATE SET payload = excluded.payload',
        [payload],
      );
    });
  }
}
