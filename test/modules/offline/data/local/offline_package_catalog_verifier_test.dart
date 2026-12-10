import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/offline/data/local/offline_catalog_validator.dart';
import 'package:luum/modules/offline/data/local/offline_package_catalog_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

void main() {
  final cases = jsonDecode(
    File('test/fixtures/offline_catalog_cases.json').readAsStringSync(),
  ) as List<dynamic>;
  for (final raw in cases) {
    final fixture = raw as Map<String, dynamic>;
    test(fixture['name'] as String, () async {
      final directory = await Directory.systemTemp.createTemp('luum-catalog-');
      try {
        final file = File(
          '${directory.path}${Platform.pathSeparator}package.zip',
        );
        await file.writeAsBytes(base64Decode(fixture['archive'] as String));
        final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
        final result = const OfflinePackageCatalogVerifier().verify(
          file,
          metadata,
        );
        if (fixture['valid'] == true) {
          final catalog = await result;
          expect(catalog.catalog['sectionId'], metadata.sectionId);
          expect(() => catalog.catalog.clear(), throwsUnsupportedError);
          expect(
            () => (catalog.catalog['stations'] as List).clear(),
            throwsUnsupportedError,
          );
          expect(() => catalog.media.clear(), throwsUnsupportedError);
        } else {
          await expectLater(result, throwsA(isA<OfflineCatalogFailure>()));
        }
      } finally {
        await directory.delete(recursive: true);
      }
    });
  }
}
