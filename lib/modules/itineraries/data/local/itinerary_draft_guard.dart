import 'package:drift/drift.dart' show Variable;

import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../domain/entities/itinerary_create_operation.dart';

/// Check the editable draft in the same account transaction as staging.
Future<void> checkStoredItineraryDraft(
  PrivateAccountDatabase db,
  ItinerarySubmission operation,
) async {
  final row = await db
      .customSelect(
        'SELECT name, start_date, end_date FROM itinerary_drafts WHERE id = ?',
        variables: [Variable<String>(operation.draftId)],
      )
      .getSingleOrNull();
  if (row == null ||
      row.read<String>('name') != operation.name ||
      row.readNullable<String>('start_date') != operation.startDate ||
      row.readNullable<String>('end_date') != operation.endDate) {
    throw StateError('El borrador cambió o no existe.');
  }
  final stops = await db
      .customSelect(
        'SELECT position, poi_id FROM itinerary_draft_stops WHERE draft_id = ? ORDER BY position LIMIT 101',
        variables: [Variable<String>(operation.draftId)],
      )
      .get();
  if (stops.length != operation.stops.length) {
    throw StateError('Las paradas del borrador cambiaron.');
  }
  for (var i = 0; i < stops.length; i++) {
    if (stops[i].read<int>('position') != i ||
        stops[i].read<String>('poi_id') != operation.stops[i].poiId) {
      throw StateError('Las paradas del borrador cambiaron.');
    }
  }
}
