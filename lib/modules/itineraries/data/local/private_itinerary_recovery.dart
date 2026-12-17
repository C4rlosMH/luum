import 'package:drift/drift.dart' show QueryRow, Variable;

import '../../../../core/identity/record_identity.dart';
import '../../../../core/persistence/private_account/private_account_database.dart'
    show PrivateAccountDatabase;
import '../../../../core/persistence/private_account/private_account_store.dart';
import '../../domain/entities/itinerary_recovery_reference.dart';
import '../../domain/repositories/itinerary_recovery_store.dart';
import 'itinerary_recovery_payload_codec.dart';
import 'private_itinerary_create_confirmation.dart';
import 'private_itinerary_drafts.dart';

/// One atomic import; never overwrites an editable draft or advances its base.
final class PrivateItineraryRecovery implements ItineraryRecoveryStore {
  PrivateItineraryRecovery(this._accounts);
  final PrivateAccountStore _accounts;
  static const _select =
      'SELECT draft_id, remote_id, version, payload FROM recovered_itinerary_references';

  static ItineraryRecoveryReference _decode(QueryRow row) =>
      ItineraryRecoveryPayloadCodec.decode(
        draftId: row.read<String>('draft_id'),
        remoteId: row.read<String>('remote_id'),
        version: row.read<String>('version'),
        payload: row.read<String>('payload'),
      );

  @override
  Future<ItineraryRecoveryResult> recover(
    String accountId,
    ItineraryRecoveryReference reference,
  ) => _accounts.use(accountId, (db) async {
    final remote = Variable<String>(reference.remoteId);
    final recovered = await db
        .customSelect('$_select WHERE remote_id = ?', variables: [remote])
        .getSingleOrNull();
    final created = await db
        .customSelect(
          'SELECT draft_id FROM confirmed_itinerary_creates WHERE remote_id = ?',
          variables: [remote],
        )
        .getSingleOrNull();
    if (recovered != null && created != null) {
      throw StateError('Identidad remota vinculada dos veces.');
    }
    if (recovered != null) {
      final existing = _decode(recovered);
      return (draftId: existing.draft.id, imported: false);
    }
    if (created != null) {
      final draftId = created.read<String>('draft_id');
      final link = await PrivateItineraryCreateConfirmation.findInTransaction(
        db,
        draftId,
      );
      if (link == null || link.remoteId != reference.remoteId) {
        throw StateError('Creación local contradictoria.');
      }
      return (draftId: draftId, imported: false);
    }
    // A pending create may already exist on the server with an unknown ID.
    // Resolve/retry that exact operation before importing a new remote ID.
    final pending = await db
        .customSelect(
          'SELECT operation_id FROM pending_itinerary_creates LIMIT 1',
        )
        .getSingleOrNull();
    if (pending != null) {
      throw StateError(
        'Resuelve las creaciones pendientes antes de recuperar.',
      );
    }
    final payload = ItineraryRecoveryPayloadCodec.encode(reference);
    ItineraryRecoveryPayloadCodec.decode(
      draftId: reference.draft.id,
      remoteId: reference.remoteId,
      version: reference.version,
      payload: payload,
    );
    await PrivateItineraryDrafts.saveInTransaction(
      db,
      reference.draft,
      create: true,
    );
    await db.customStatement(
      'INSERT INTO recovered_itinerary_references (draft_id, remote_id, version, payload) VALUES (?, ?, ?, ?)',
      [reference.draft.id, reference.remoteId, reference.version, payload],
    );
    return (draftId: reference.draft.id, imported: true);
  });

  static Future<ItineraryRecoveryReference?> findInTransaction(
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
    return row == null ? null : _decode(row);
  }

  @override
  Future<ItineraryRecoveryReference?> find(String accountId, String draftId) =>
      _accounts.use(accountId, (db) => findInTransaction(db, draftId));
}
