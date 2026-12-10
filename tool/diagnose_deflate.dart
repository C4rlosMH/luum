import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:luum/modules/offline/data/local/offline_zip_inspector.dart';
import 'package:luum/modules/offline/data/local/offline_zip_payload_auditor.dart';

/// Diagnostic of the current auditor, not an installation gate or a passing
/// test suite. Differences against the strict oracle are reported explicitly.
Future<void> main() async {
  final cases = (jsonDecode(
    await File('tool/fixtures/deflate_termination.json').readAsString(),
  ) as List<Object?>).cast<Map<String, Object?>>();
  final root = await Directory.systemTemp.createTemp('luum_deflate_probe_');
  var differences = 0;
  var unexpectedFailures = 0;
  try {
    for (var index = 0; index < cases.length; index++) {
      final item = cases[index];
      final id = item['id'] as String;
      final expected = item['accept'] as bool;
      final bytes = base64Decode(item['zipBase64'] as String);
      if (sha256.convert(bytes).toString() != item['archiveSha256']) {
        throw StateError('Fixture SHA-256 mismatch: $id');
      }
      final file = File('${root.path}${Platform.pathSeparator}$index.zip');
      await file.writeAsBytes(bytes);
      // Every fixture is structurally valid; rejection here is unexpected.
      await const OfflineZipInspector().inspect(file);
      var accepted = false;
      var observed = 'accepted';
      try {
        await const OfflineZipPayloadAuditor().audit(file);
        accepted = true;
      } on OfflineZipPayloadFailure catch (error) {
        observed = 'rejected (${error.kind.name})';
      }
      final matches = accepted == expected;
      if (!matches) {
        differences++;
        if (expected) unexpectedFailures++;
      }
      stdout.writeln(
        '$id: strict=${expected ? 'accepted' : 'rejected'}; '
        'current=$observed; ${matches ? 'MATCH' : 'DIFFERENCE'}',
      );
    }
    stdout.writeln('Cases: ${cases.length}; differences: $differences');
    stdout.writeln('Unexpected valid-case rejections: $unexpectedFailures');
    stdout.writeln('Diagnostic only. Does not authorize package installation.');
    if (unexpectedFailures != 0) exitCode = 1;
  } finally {
    await root.delete(recursive: true);
  }
}
