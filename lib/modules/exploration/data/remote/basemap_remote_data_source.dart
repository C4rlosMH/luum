import 'dart:typed_data';

import '../../../../core/network/binary_api_client.dart';
import '../../../../core/network/binary_cancellation.dart';
import '../models/basemap_manifest.dart';

/// Uses the existing HTTPS-only streaming transport, no additional client.
final class BasemapRemoteDataSource {
  const BasemapRemoteDataSource(this._client);
  final BinaryApiClient _client;
  static const path = '/api/v1/basemaps/tren-maya/normal';

  static String? _header(Map<String, List<String>> headers, String name) {
    final matches = headers.entries.where((e) => e.key.toLowerCase() == name).toList();
    if (matches.isEmpty) return null;
    if (matches.length != 1 || matches.single.value.length != 1) {
      throw const FormatException('Cabeceras cartográficas inválidas.');
    }
    return matches.single.value.single.trim();
  }

  static void _identityEncoding(Map<String, List<String>> headers) {
    final encoding = _header(headers, 'content-encoding');
    if (encoding != null && encoding.toLowerCase() != 'identity') {
      throw const FormatException('Codificación cartográfica no admitida.');
    }
  }

  Future<BasemapOffer> consult(BinaryCancellation cancellation) =>
      _client.consumeBinary<BasemapOffer>(path, cancellation: cancellation,
        consume: (headers, body) async {
          _identityEncoding(headers);
          final type = _header(headers, 'content-type');
          final hash = _header(headers, 'x-content-sha256');
          final rawVersion = _header(headers, 'x-basemap-version');
          final version = int.tryParse(rawVersion ?? '');
          if (type?.split(';').first.trim().toLowerCase() != 'application/json' ||
              hash == null || !BasemapManifest.validDigest(hash) || version == null ||
              version <= 0 || version > 9007199254740991 || version.toString() != rawVersion) {
            throw const FormatException('Publicación cartográfica inválida.');
          }
          final bytes = BytesBuilder(copy: false);
          await for (final chunk in body) {
            cancellation.throwIfCancelled();
            if (chunk.length > BasemapManifest.maxManifestBytes - bytes.length) {
              throw const FormatException('Manifiesto excesivo.');
            }
            bytes.add(chunk);
          }
          final raw = bytes.takeBytes();
          return BasemapOffer(version, BasemapManifest.parse(raw, hash, published: true), raw);
        });

  Future<void> download(BasemapOffer offer, ({int bytes, String sha256}) resource,
      BinaryCancellation cancellation, Future<void> Function(Stream<Uint8List>) consume) =>
      _client.consumeBinary<void>(
        '$path/${offer.manifest.identity}/resources/${resource.sha256}',
        cancellation: cancellation,
        consume: (headers, body) async {
          _identityEncoding(headers);
          if (_header(headers, 'content-type')?.toLowerCase() != 'application/octet-stream' ||
              _header(headers, 'content-length') != resource.bytes.toString() ||
              _header(headers, 'x-content-sha256') != resource.sha256) {
            throw const FormatException('Recurso cartográfico inválido.');
          }
          var received = 0;
          Stream<Uint8List> bounded() async* {
            await for (final chunk in body) {
              cancellation.throwIfCancelled();
              if (chunk.length > resource.bytes - received) {
                throw const FormatException('Recurso cartográfico excesivo.');
              }
              received += chunk.length;
              yield chunk;
            }
          }
          await consume(bounded());
          if (received != resource.bytes) throw const FormatException('Recurso incompleto.');
        },
      );
}
