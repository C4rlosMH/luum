import '../../../../core/identity/record_identity.dart';

/// Immutable wire operation. Never contains a token or account credentials.
/// M05.04 supports POI save/unsave only; no dispatcher yet.
final class PendingFavoriteOperation {
  PendingFavoriteOperation({
    required this.operationId,
    required this.targetId,
    required this.baseVersion,
    required this.save,
  }) {
    if (!validId(operationId) ||
        !validId(targetId) ||
        !validVersion(baseVersion) ||
        (!save && baseVersion == '0')) {
      throw const FormatException('Operación de favorito no válida.');
    }
  }
  final String operationId;
  final String targetId;
  final String baseVersion;
  final bool save;

  static bool validId(String value) =>
      value.length == 36 &&
      RegExp(r'^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$')
          .hasMatch(value);
  static bool validVersion(String value) =>
      value.isNotEmpty &&
      value.length <= 19 &&
      !value.contains(RegExp(r'[^0-9]')) &&
      (value == '0' || !value.startsWith('0')) &&
      BigInt.parse(value) <= BigInt.parse('9223372036854775807');

  static String newId() => RecordIdentity.newId();

  Map<String, Object?> toJson() => {
    'operationId': operationId,
    'action': save ? 'save' : 'unsave',
    'payload': {'id': targetId, 'version': baseVersion},
  };
}
