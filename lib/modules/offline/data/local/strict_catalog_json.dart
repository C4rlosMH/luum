import 'dart:convert';
import 'dart:typed_data';

/// Parser de perfil JSON acotado: conserva números de Dart, rechaza claves
/// duplicadas (también escapadas) y limita profundidad antes de construir el árbol.
final class StrictCatalogJson {
  static const maxBytes = 64 * 1024 * 1024;
  const StrictCatalogJson();

  Object? decode(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw const FormatException('Tamaño JSON incompatible');
    }
    return _Reader(utf8.decode(bytes)).read();
  }
}

final class _Reader {
  final String text;
  int pos = 0;
  static final _number = RegExp(
    r'-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?',
  );
  _Reader(this.text);

  Never _bad() => throw const FormatException('JSON de catálogo incompatible');
  void _space() {
    while (pos < text.length &&
        (text.codeUnitAt(pos) == 32 ||
            text.codeUnitAt(pos) == 9 ||
            text.codeUnitAt(pos) == 10 ||
            text.codeUnitAt(pos) == 13)) {
      pos++;
    }
  }

  bool _take(String token) {
    _space();
    if (!text.startsWith(token, pos)) return false;
    pos += token.length;
    return true;
  }

  void _expect(String token) {
    if (!_take(token)) _bad();
  }

  Object? read() {
    final result = _value(0);
    _space();
    if (pos != text.length) _bad();
    return result;
  }

  Object? _value(int depth) {
    if (depth > 16) _bad();
    _space();
    if (pos >= text.length) _bad();
    if (_take('{')) {
      final result = <String, Object?>{};
      if (!_take('}')) {
        do {
          _space();
          final key = _string();
          if (result.containsKey(key)) _bad();
          _expect(':');
          result[key] = _value(depth + 1);
        } while (_take(','));
        _expect('}');
      }
      return Map<String, Object?>.unmodifiable(result);
    }
    if (_take('[')) {
      final result = <Object?>[];
      if (!_take(']')) {
        do {
          result.add(_value(depth + 1));
        } while (_take(','));
        _expect(']');
      }
      return List<Object?>.unmodifiable(result);
    }
    if (text.startsWith('"', pos)) return _string();
    if (_take('true')) return true;
    if (_take('false')) return false;
    if (_take('null')) return null;
    final match = _number.matchAsPrefix(text, pos);
    if (match == null) _bad();
    final token = match.group(0)!;
    pos = match.end;
    final value = jsonDecode(token);
    if (value is! num || !value.isFinite) _bad();
    return value;
  }

  String _string() {
    if (pos >= text.length || text.codeUnitAt(pos) != 34) _bad();
    final start = pos++;
    while (pos < text.length) {
      final c = text.codeUnitAt(pos++);
      if (c == 92) {
        if (pos >= text.length) _bad();
        pos++;
      } else if (c == 34) {
        final value = jsonDecode(text.substring(start, pos)) as String;
        // Evitar sustitución silenciosa de surrogates aislados al persistir.
        for (var i = 0; i < value.length; i++) {
          final unit = value.codeUnitAt(i);
          if (unit >= 0xd800 && unit <= 0xdbff) {
            if (++i >= value.length) _bad();
            final low = value.codeUnitAt(i);
            if (low < 0xdc00 || low > 0xdfff) _bad();
          } else if (unit >= 0xdc00 && unit <= 0xdfff) {
            _bad();
          }
        }
        return value;
      } else if (c < 32) {
        _bad();
      }
    }
    _bad();
  }
}
