import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Shared QA and production resource contract. Names are never arbitrary paths.
final class BasemapManifest {
  BasemapManifest._(this.identity, this.files, this.bytes);

  final String identity;
  final Map<String, ({int bytes, String sha256})> files;
  final int bytes;
  static const maxManifestBytes = 256 * 1024;
  static const maxBytes = 1024 * 1024 * 1024;
  static final _digest = RegExp(r'^[a-f0-9]{64}$');
  static final _glyph = RegExp(r'^fonts/Noto Sans Regular/[0-9]+-[0-9]+\.pbf$');

  static bool validDigest(String value) =>
      value.length == 64 && _digest.hasMatch(value);

  static BasemapManifest parse(
    List<int> raw,
    String expected, {
    bool published = false,
  }) {
    if (!validDigest(expected) ||
        raw.length > maxManifestBytes ||
        sha256.convert(raw).toString() != expected) {
      throw const FormatException('Identidad cartográfica incorrecta.');
    }
    final decoded = jsonDecode(utf8.decode(raw));
    if (decoded is! Map<String, dynamic> ||
        decoded['schema'] != 1 ||
        decoded['files'] is! Map<String, dynamic>) {
      throw const FormatException('Contrato cartográfico no reconocido.');
    }
    if (published) {
      final tiles = decoded['tiles'];
      if (decoded.length != 4 ||
          decoded['source'] !=
              'OpenStreetMap / OpenMapTiles; fonts: Protomaps Noto Sans OFL' ||
          tiles is! Map<String, dynamic> ||
          tiles.length != 4 ||
          tiles['tiles'] is! int ||
          (tiles['tiles'] as int) <= 0 ||
          tiles['minzoom'] is! int ||
          (tiles['minzoom'] as int) < 0 ||
          (tiles['minzoom'] as int) > 4 ||
          tiles['maxzoom'] is! int ||
          (tiles['maxzoom'] as int) < 13 ||
          (tiles['maxzoom'] as int) > 15 ||
          tiles['bounds'] is! String ||
          (tiles['bounds'] as String).isEmpty ||
          (tiles['bounds'] as String).length > 256) {
        throw const FormatException('Metadatos territoriales inválidos.');
      }
    }
    final files = decoded['files'] as Map<String, dynamic>;
    if (files.length > 260 ||
        !files.containsKey('territory.mbtiles') ||
        !files.containsKey('fonts/OFL.txt') ||
        !files.containsKey('fonts/Noto Sans Regular/0-255.pbf')) {
      throw const FormatException('Recursos cartográficos incompletos.');
    }
    final records = <String, ({int bytes, String sha256})>{};
    var total = 0;
    for (final entry in files.entries) {
      final name = entry.key;
      final value = entry.value;
      if ((name != 'territory.mbtiles' &&
              name != 'fonts/OFL.txt' &&
              _glyph.firstMatch(name)?.end != name.length) ||
          value is! Map<String, dynamic> ||
          value.length != 2) {
        throw const FormatException('Entrada cartográfica inválida.');
      }
      final size = value['bytes'];
      final hash = value['sha256'];
      if (size is! int ||
          size <= 0 ||
          size > maxBytes ||
          hash is! String ||
          !validDigest(hash)) {
        throw const FormatException('Metadatos cartográficos inválidos.');
      }
      total += size;
      if (total > maxBytes) {
        throw const FormatException('Paquete demasiado grande.');
      }
      records[name] = (bytes: size, sha256: hash);
    }
    return BasemapManifest._(expected, Map.unmodifiable(records), total);
  }
}

/// Version is published separately from the exact manifest bytes.
final class BasemapOffer {
  BasemapOffer(this.version, this.manifest, List<int> raw)
    : raw = List.unmodifiable(raw);
  final int version;
  final BasemapManifest manifest;
  final List<int> raw;
}
