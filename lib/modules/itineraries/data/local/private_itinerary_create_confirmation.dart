import 'dart:convert';

import 'package:drift/drift.dart' show QueryRow, Variable;

import '../../../../core/identity/record_identity.dart';
import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../../../core/persistence/private_account/private_account_store.dart';
import '../../domain/entities/itinerary_create_link.dart';
import '../../domain/entities/itinerary_create_operation.dart';
import '../../domain/entities/itinerary_create_receipt.dart';
import '../../domain/repositories/itinerary_create_confirmation.dart';
import 'itinerary_create_payload_codec.dart';

/// Atomic transfer from pending intent to confirmed creation. The submitted
/// snapshot is kept separately from the editable draft. No network access.
final class PrivateItineraryCreateConfirmation
    implements ItineraryCreateConfirmation {
  PrivateItineraryCreateConfirmation(this._accounts);
  final PrivateAccountStore _accounts;

  static const _select =
      'SELECT operation_id, draft_id, remote_id, version, payload FROM confirmed_itinerary_creates';

  static ItineraryCreateLink _link(QueryRow row) => ItineraryCreateLink(
    draftId: row.read<String>('draft_id'),
    operationId: row.read<String>('operation_id'),
    remoteId: row.read<String>('remote_id'),
    version: row.read<String>('version'),
    submitted: ItineraryCreatePayloadCodec.decode(
      row.read<String>('operation_id'),
      row.read<String>('draft_id'),
      row.read<String>('payload'),
    ),
  );

  static Future<ItineraryCreateLink?> findInTransaction(
    PrivateAccountDatabase db,
    String draftId,
  ) async {
    if (!RecordIdentity.validId(draftId)) {
      throw ArgumentError('Identidad de borrador no válida.');
    }
    final row = await db
        .customSelect(
          '$_select WHERE draft_id = ?',
          variables: [Variable<String>(draftId)],
        )
        .getSingleOrNull();
    return row == null ? null : _link(row);
  }

  @override
  Future<ItineraryCreateLink?> find(String accountId, String draftId) async {
    if (!RecordIdentity.validId(draftId)) {
      throw ArgumentError('Identidad de borrador no válida.');
    }
    return _accounts.use(accountId, (db) => findInTransaction(db, draftId));
  }

  @override
  Future<ItineraryCreateLink> confirm(
    String accountId,
    ItineraryCreateOperation operation,
    ItineraryCreateReceipt receipt,
  ) async {
    receipt.verify(operation);
    final payload = jsonEncode(operation.toJson());
    final link = ItineraryCreateLink(
      draftId: operation.draftId,
      operationId: operation.operationId,
      remoteId: receipt.id,
      version: receipt.version,
      submitted: operation,
    );
    return _accounts.use(accountId, (db) async {
      final recovered = await db
          .customSelect(
            'SELECT draft_id FROM recovered_itinerary_references WHERE draft_id = ? OR remote_id = ?',
            variables: [
              Variable<String>(link.draftId),
              Variable<String>(link.remoteId),
            ],
          )
          .get();
      if (recovered.isNotEmpty) {
        throw StateError('Identidad ya vinculada a una recuperación.');
      }
      final existing = await db
          .customSelect(
            '$_select WHERE draft_id = ? OR operation_id = ? OR remote_id = ?',
            variables: [
              Variable<String>(link.draftId),
              Variable<String>(link.operationId),
              Variable<String>(link.remoteId),
            ],
          )
          .get();
      if (existing.isNotEmpty) {
        if (existing.length != 1) {
          throw StateError('Identidades confirmadas en conflicto.');
        }
        final row = existing.single;
        final saved = _link(row);
        if (saved.draftId != link.draftId ||
            saved.operationId != link.operationId ||
            saved.remoteId != link.remoteId ||
            saved.version != link.version ||
            row.read<String>('payload') != payload) {
          throw StateError('El recibo contradice una creación confirmada.');
        }
        return saved;
      }
      final pending = await db
          .customSelect(
            'SELECT draft_id, payload FROM pending_itinerary_creates WHERE operation_id = ?',
            variables: [Variable<String>(link.operationId)],
          )
          .getSingleOrNull();
      if (pending == null ||
          pending.read<String>('draft_id') != link.draftId ||
          pending.read<String>('payload') != payload) {
        throw StateError('El recibo no corresponde a una operación pendiente.');
      }
      await db.customStatement(
        'INSERT INTO confirmed_itinerary_creates (operation_id, draft_id, remote_id, version, payload) VALUES (?, ?, ?, ?, ?)',
        [link.operationId, link.draftId, link.remoteId, link.version, payload],
      );
      await db.customStatement(
        'DELETE FROM pending_itinerary_creates WHERE operation_id = ?',
        [link.operationId],
      );
      return link;
    });
  }
}
