abstract final class Username {
  static String? normalize(String input) {
    final value = input.trim();
    final match = RegExp(r'[A-Za-z][A-Za-z0-9_]{2,31}').matchAsPrefix(value);
    if (match == null || match.end != value.length) return null;
    return value.toLowerCase();
  }
}
