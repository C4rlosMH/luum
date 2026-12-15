import 'dart:convert';

import 'package:drift/drift.dart' show Variable;

import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../../../core/persistence/private_account/private_account_store.dart';
import '../../domain/entities/itinerary_create_operation.dart';
import '../../domain/entities/itinerary_draft.dart';
import '../../domain/repositories/itinerary_create_queue.dart';

/// Uses the same transactional, account-bound store as local drafts.
final class PrivateItineraryCreateQueue implements ItineraryCreateQueue {
  PrivateItineraryCreateQueue(this._accounts);
  final PrivateAccountStore _accounts;

  static const _select =
      'SELECT operation_id, draft_id, payload FROM pending_itinerary_creates';

  static Never _invalid() => throw const FormatException(
    'Operación de itinerario guardada no válida.',
  );

  static String? _optionalString(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    return _invalid();
  }

  // Rebuild the domain object and require an exact canonical payload. The
  // labels are not part of the wire contract; POI IDs serve only as internal
  // nonempty labels while rebuilding and are never presented to the user.
  static ItineraryCreateOperation _decode(
    String operationId,
    String draftId,
    String payload,
  ) {
    final value = jsonDecode(payload);
    if (value is! Map<String, Object?>) {
      _invalid();
    }
    final trip = value['payload'];
    if (trip is! Map<String, Object?>) {
      _invalid();
    }
    final name = trip['name'];
    final start = _optionalString(trip['startDate']);
    final end = _optionalString(trip['endDate']);
    final stops = trip['stops'];
    if (name is! String || stops is! List<Object?> || stops.length > 100) {
      _invalid();
    }
    final selections = <ItineraryStopSelection>[];
    final places = <DraftPlace>[];
    for (final stop in stops) {
      if (stop is! Map<String, Object?>) {
        _invalid();
      }
      final poi = stop['poiId'];
      final station = stop['stationId'];
      final id = stop['id'];
      if (poi is! String || station is! String || id is! String) {
        _invalid();
      }
      selections.add(
        ItineraryStopSelection(poiId: poi, stationId: station, stopId: id),
      );
      places.add(DraftPlace(id: poi, name: poi));
    }
    final operation = ItineraryCreateOperation(
      operationId: operationId,
      draft: ItineraryDraft(
        id: draftId,
        name: name,
        startDate: start,
        endDate: end,
        stops: places,
      ),
      selections: selections,
    );
    if (jsonEncode(operation.toJson()) != payload) {
      _invalid();
    }
    return operation;
  }

  static Future<void> _checkDraft(
    PrivateAccountDatabase db,
    ItineraryCreateOperation operation,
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

  @override
  Future<ItineraryCreateOperation> stage(
    String accountId,
    ItineraryCreateOperation operation,
  ) => _accounts.use(accountId, (db) async {
    final confirmed = await db
        .customSelect(
          'SELECT operation_id FROM confirmed_itinerary_creates WHERE draft_id = ? OR operation_id = ?',
          variables: [
            Variable<String>(operation.draftId),
            Variable<String>(operation.operationId),
          ],
        )
        .get();
    if (confirmed.isNotEmpty) {
      throw StateError('El itinerario ya tiene una creación confirmada.');
    }
    final payload = jsonEncode(operation.toJson());
    final existing = await db
        .customSelect(
          '$_select WHERE draft_id = ? OR operation_id = ?',
          variables: [
            Variable<String>(operation.draftId),
            Variable<String>(operation.operationId),
          ],
        )
        .get();
    if (existing.isNotEmpty) {
      if (existing.length != 1) {
        throw StateError('Operación ya registrada.');
      }
      final row = existing.single;
      if (row.read<String>('draft_id') != operation.draftId ||
          row.read<String>('operation_id') != operation.operationId ||
          row.read<String>('payload') != payload) {
        throw StateError(
          'Operación ya registrada con otra identidad o contenido.',
        );
      }
      return _decode(operation.operationId, operation.draftId, payload);
    }
    await _checkDraft(db, operation);
    await db.customStatement(
      'INSERT INTO pending_itinerary_creates (operation_id, draft_id, payload) VALUES (?, ?, ?)',
      [operation.operationId, operation.draftId, payload],
    );
    return operation;
  });

  @override
  Future<List<ItineraryCreateOperation>> list(String accountId) =>
      _accounts.use(accountId, (db) async {
        final rows = await db
            .customSelect('$_select ORDER BY operation_id LIMIT 51')
            .get();
        if (rows.length > 50) {
          throw StateError('Demasiadas operaciones pendientes.');
        }
        return List<ItineraryCreateOperation>.unmodifiable(
          rows.map(
            (row) => _decode(
              row.read<String>('operation_id'),
              row.read<String>('draft_id'),
              row.read<String>('payload'),
            ),
          ),
        );
      });
}
