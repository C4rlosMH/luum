import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/offline/data/local/offline_package_hash_verifier.dart';
import 'package:luum/modules/offline/data/local/offline_package_manifest_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

void main() {
  final cases = jsonDecode(
    File('test/fixtures/offline_manifest_cases.json').readAsStringSync(),
  ) as List<dynamic>;
  for (final raw in cases) {
    final fixture = raw as Map<String, dynamic>;
    test(fixture['name'] as String, () async {
      final directory = await Directory.systemTemp.createTemp('luum-manifest-');
      try {
        final file = File(
          '${directory.path}${Platform.pathSeparator}package.zip',
        );
        await file.writeAsBytes(base64Decode(fixture['archive'] as String));
        final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
        final future = const OfflinePackageManifestVerifier().verify(
          file,
          metadata,
        );
        if (fixture['valid'] == true) {
          final evidence = await future;
          expect(
            evidence.map((item) => item.path),
            containsAll(['catalog.json', 'manifest.json']),
          );
          expect(() => evidence.clear(), throwsUnsupportedError);
        } else if (fixture['failure'] == 'hash') {
          await expectLater(
            future,
            throwsA(isA<OfflinePackageIntegrityFailure>()),
          );
        } else {
          await expectLater(
            future,
            throwsA(isA<OfflinePackageManifestFailure>()),
          );
        }
      } finally {
        await directory.delete(recursive: true);
      }
    });
  }
}
