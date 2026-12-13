import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../models/offline_package_metadata.dart';
import 'offline_package_hash_verifier.dart';
import 'offline_zip_payload_auditor.dart';

/// A mismatch includes noncanonical JSON, missing or extra fields, invalid
/// package identity, or a manifest that disagrees with the audited payload.
final class OfflinePackageManifestFailure implements Exception {
  const OfflinePackageManifestFailure();

  @override
  String toString() => 'OfflinePackageManifestFailure(canonicalMismatch)';
}

/// Validates the current Aura beh producer's canonical manifest (schemas 1 and 2), not the
/// catalog semantics. No extraction, database mutation or authorization.
/// The caller must own the private ZIP exclusively for the entire operation.
final class OfflinePackageManifestVerifier {
  const OfflinePackageManifestVerifier();

  Future<List<OfflineZipPayloadAuditEntry>> verify(
    File file,
    OfflinePackageMetadata metadata, {
    void Function(String path, Uint8List chunk)? onEntryChunk,
    Future<void> Function(OfflineZipPayloadAuditEntry entry)? onEntryComplete,
  }) async {
    await const OfflinePackageHashVerifier().verify(file, metadata);
    final entries = await const OfflineZipPayloadAuditor().audit(
      file,
      onEntryChunk: onEntryChunk,
      onEntryComplete: onEntryComplete,
    );
    final manifest = entries.singleWhere(
      (entry) => entry.path == 'manifest.json',
    );
    final payloads =
        entries.where((entry) => entry.path != 'manifest.json').toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    // The inspected paths and metadata identifiers are restricted to ASCII.
    // Python's sort_keys=True, separators=(',', ':') produces the same JSON
    // for these strings and integer byte counts. Do not generalize to catalog
    // JSON (Unicode and floating point numbers have different constraints).
    final result = _ManifestDigestSink();
    final hash = sha256.startChunkedConversion(result);
    var expectedBytes = 0;
    void add(String text) {
      final bytes = utf8.encode(text);
      expectedBytes += bytes.length;
      hash.add(bytes);
    }

    try {
      add('{"files":[');
      for (var i = 0; i < payloads.length; i++) {
        final entry = payloads[i];
        if (i != 0) add(',');
        add(
          jsonEncode(<String, Object>{
            'bytes': entry.bytes,
            'path': entry.path,
            'sha256': entry.sha256,
          }),
        );
      }
      add('],"schemaVersion":${metadata.schemaVersion}');
      add(',"scopeRule":"municipios_de_estaciones_publicadas_no_acceso"');
      add(',"sectionId":${jsonEncode(metadata.sectionId)}');
      add(',"systemId":${jsonEncode(metadata.systemId)}');
      add(',"version":${jsonEncode(metadata.version)}}');
    } finally {
      hash.close();
    }
    if (manifest.bytes != expectedBytes ||
        manifest.sha256 != result.value!.toString()) {
      throw const OfflinePackageManifestFailure();
    }
    return entries;
  }
}

final class _ManifestDigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
