import 'dart:math';

abstract final class RecordIdentity {
  static bool _matches(String pattern, String value) {
    final match = RegExp(pattern).matchAsPrefix(value);
    return match != null && match.end == value.length;
  }

  static bool validId(String value) => _matches(
    r'[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}',
    value,
  );

  static bool validVersion(String value) =>
      _matches(r'[1-9][0-9]{0,18}', value) &&
      BigInt.parse(value) <= BigInt.parse('9223372036854775807');
  static String newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
