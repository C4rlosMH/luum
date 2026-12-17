import 'dart:convert';

import 'package:drift/drift.dart' show QueryRow, Variable;

import '../../../../core/identity/record_identity.dart';
import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../../../core/persistence/private_account/private_account_store.dart';
import '../../domain/entities/itinerary_create_link.dart';
import '../../domain/entities/itinerary_recovery_reference.dart';
import '../../domain/entities/itinerary_draft.dart';
import '../../domain/entities/itinerary_replace_operation.dart';
import '../../domain/repositories/itinerary_replace_store.dart';
import 'itinerary_draft_guard.dart';
import 'itinerary_replace_payload_codec.dart';
import 'private_itinerary_create_confirmation.dart';
import 'private_itinerary_recovery.dart';

typedef _Origin = ({
  ItineraryCreateLink? creation,
  ItineraryRecoveryReference? recovery,
});

/// All reads and writes run in the existing private account transaction.
final class PrivateItineraryReplaces implements ItineraryReplaceStore {
  PrivateItineraryReplaces(this._accounts);
  final PrivateAccountStore _accounts;

  static const _pending =
      'SELECT operation_id, draft_id, payload FROM pending_itinerary_replaces';
  static const _confirmed =
      'SELECT operation_id, draft_id, payload, version, replayed FROM confirmed_itinerary_replaces';

  static ItineraryReplaceOperation _decode(QueryRow row) =>
      ItineraryReplacePayloadCodec.decode(
        row.read<String>('operation_id'),
        row.read<String>('draft_id'),
        row.read<String>('payload'),
      );

  static Future<_Origin?> _origin(
    PrivateAccountDatabase db,
    String draftId,
  ) async {
    final creation = await PrivateItineraryCreateConfirmation.findInTransaction(
      db,
      draftId,
    );
    final recovery = await PrivateItineraryRecovery.findInTransaction(
      db,
      draftId,
    );
    if (creation != null && recovery != null) {
      throw StateError('El borrador tiene dos referencias de origen.');
    }
    if (creation == null && recovery == null) return null;
    return (creation: creation, recovery: recovery);
  }

  static Future<_Origin> _requiredOrigin(
    PrivateAccountDatabase db,
    String draftId,
  ) async {
    final origin = await _origin(db, draftId);
    if (origin == null) throw StateError('Referencia de origen no encontrada.');
    return origin;
  }

  static Future<ConfirmedItineraryReplacement?> _latest(
    PrivateAccountDatabase db,
    String draftId,
    _Origin origin,
  ) async {
    final row = await db
        .customSelect(
          '$_confirmed WHERE draft_id = ?',
          variables: [Variable<String>(draftId)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    final operation = _decode(row);
    final receipt = ItineraryReplaceReceipt(
      operationId: operation.operationId,
      id: origin.creation?.remoteId ?? origin.recovery!.remoteId,
      version: row.read<String>('version'),
      replayed: row.read<int>('replayed') == 1,
    );
    receipt.verify(operation);
    final baseVersion = origin.creation?.version ?? origin.recovery!.version;
    if (operation.draftId != draftId ||
        operation.operationId == origin.creation?.operationId ||
        BigInt.parse(operation.version) < BigInt.parse(baseVersion)) {
      throw const FormatException('Identidad confirmada contradictoria.');
    }
    return (operation: operation, receipt: receipt);
  }

  static Future<void> _checkReference(
    PrivateAccountDatabase db,
    ItineraryReplaceOperation operation,
  ) async {
    final origin = await _requiredOrigin(db, operation.draftId);
    final latest = await _latest(db, operation.draftId, origin);
    final stops =
        latest?.operation.stops ??
        origin.creation?.submitted.stops ??
        origin.recovery!.stops;
    final known = stops.map((stop) => stop.poiId).toSet();
    final draft = ItineraryDraft(
      id: operation.draftId,
      name: operation.name,
      startDate: operation.startDate,
      endDate: operation.endDate,
      stops: operation.stops.map(
        (stop) => DraftPlace(id: stop.poiId, name: stop.poiId),
      ),
    );
    final additions = operation.stops.where(
      (stop) => !known.contains(stop.poiId),
    );
    final rebuilt = latest != null
        ? ItineraryReplaceOperation.afterReplacement(
            previous: latest.operation,
            receipt: latest.receipt,
            operationId: operation.operationId,
            draft: draft,
            additions: additions,
          )
        : origin.creation != null
        ? ItineraryReplaceOperation.fromCreation(
            confirmed: origin.creation!,
            operationId: operation.operationId,
            draft: draft,
            additions: additions,
          )
        : ItineraryReplaceOperation.fromRecovery(
            recovered: origin.recovery!,
            operationId: operation.operationId,
            draft: draft,
            additions: additions,
          );
    if (jsonEncode(rebuilt.toJson()) != jsonEncode(operation.toJson())) {
      throw StateError('La referencia de actualización cambió.');
    }
  }

  @override
  Future<ItineraryReplaceOperation> stage(
    String accountId,
    ItineraryReplaceOperation operation,
  ) => _accounts.use(accountId, (db) async {
    final payload = jsonEncode(operation.toJson());
    final existing = await db
        .customSelect(
          '$_pending WHERE draft_id = ? OR operation_id = ?',
          variables: [
            Variable<String>(operation.draftId),
            Variable<String>(operation.operationId),
          ],
        )
        .get();
    if (existing.isNotEmpty) {
      if (existing.length != 1 ||
          existing.single.read<String>('draft_id') != operation.draftId ||
          existing.single.read<String>('payload') != payload ||
          existing.single.read<String>('operation_id') !=
              operation.operationId) {
        throw StateError('Ya existe una actualización pendiente distinta.');
      }
      final saved = _decode(existing.single);
      await _checkReference(db, saved);
      return saved;
    }
    final used = await db
        .customSelect(
          'SELECT operation_id FROM pending_itinerary_creates WHERE operation_id = ? '
          'UNION ALL SELECT operation_id FROM confirmed_itinerary_creates WHERE operation_id = ? '
          'UNION ALL SELECT operation_id FROM confirmed_itinerary_replaces WHERE operation_id = ?',
          variables: List.generate(
            3,
            (_) => Variable<String>(operation.operationId),
          ),
        )
        .get();
    if (used.isNotEmpty) {
      throw StateError('Identidad de operación ya utilizada.');
    }
    await _checkReference(db, operation);
    await checkStoredItineraryDraft(db, operation);
    await db.customStatement(
      'INSERT INTO pending_itinerary_replaces (operation_id, draft_id, payload) VALUES (?, ?, ?)',
      [operation.operationId, operation.draftId, payload],
    );
    return operation;
  });

  @override
  Future<List<ItineraryReplaceOperation>> list(String accountId) =>
      _accounts.use(accountId, (db) async {
        final rows = await db
            .customSelect('$_pending ORDER BY operation_id LIMIT 51')
            .get();
        if (rows.length > 50) {
          throw StateError('Demasiadas actualizaciones pendientes.');
        }
        final operations = <ItineraryReplaceOperation>[];
        for (final row in rows) {
          final operation = _decode(row);
          await _checkReference(db, operation);
          operations.add(operation);
        }
        return List.unmodifiable(operations);
      });

  @override
  Future<ConfirmedItineraryReplacement?> find(
    String accountId,
    String draftId,
  ) => _accounts.use(accountId, (db) async {
    if (!RecordIdentity.validId(draftId)) {
      throw ArgumentError('Identidad de borrador no válida.');
    }
    final origin = await _origin(db, draftId);
    if (origin == null) {
      final orphan = await db
          .customSelect(
            '$_confirmed WHERE draft_id = ?',
            variables: [Variable<String>(draftId)],
          )
          .getSingleOrNull();
      if (orphan != null) {
        throw StateError('Actualización sin referencia de origen.');
      }
      return null;
    }
    return _latest(db, draftId, origin);
  });

  @override
  Future<ConfirmedItineraryReplacement> confirm(
    String accountId,
    ItineraryReplaceOperation operation,
    ItineraryReplaceReceipt receipt,
  ) async {
    receipt.verify(operation);
    return _accounts.use(accountId, (db) async {
      final payload = jsonEncode(operation.toJson());
      final origin = await _requiredOrigin(db, operation.draftId);
      final latest = await _latest(db, operation.draftId, origin);
      if (latest != null &&
          latest.operation.operationId == operation.operationId) {
        if (jsonEncode(latest.operation.toJson()) != payload) {
          throw StateError('Recibo contradictorio.');
        }
        return (operation: latest.operation, receipt: receipt);
      }
      final pending = await db
          .customSelect(
            '$_pending WHERE draft_id = ?',
            variables: [Variable<String>(operation.draftId)],
          )
          .getSingleOrNull();
      if (pending == null ||
          pending.read<String>('operation_id') != operation.operationId ||
          pending.read<String>('payload') != payload) {
        throw StateError(
          'El recibo no corresponde a una actualización pendiente.',
        );
      }
      await _checkReference(db, _decode(pending));
      await db.customStatement(
        'INSERT INTO confirmed_itinerary_replaces (operation_id, draft_id, version, payload, replayed) VALUES (?, ?, ?, ?, ?) '
        'ON CONFLICT(draft_id) DO UPDATE SET operation_id = excluded.operation_id, version = excluded.version, payload = excluded.payload, replayed = excluded.replayed',
        [
          operation.operationId,
          operation.draftId,
          receipt.version,
          payload,
          receipt.replayed ? 1 : 0,
        ],
      );
      await db.customStatement(
        'DELETE FROM pending_itinerary_replaces WHERE operation_id = ?',
        [operation.operationId],
      );
      return (operation: operation, receipt: receipt);
    });
  }
}
