import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/offline/data/local/offline_catalog_validator.dart';
import 'package:luum/modules/offline/data/local/offline_package_catalog_verifier.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

import 'offline_media_cases.dart';

final offlineMediaCases = (jsonDecode(offlineMediaCasesJson) as List)
    .cast<Map<String, dynamic>>();

Future<void> runOfflineMediaCase(Map<String, dynamic> fixture) async {
  final directory = await Directory.systemTemp.createTemp('luum-media-');
  try {
    final file = File('${directory.path}${Platform.pathSeparator}package.zip');
    await file.writeAsBytes(base64Decode(fixture['archive'] as String));
    final result = const OfflinePackageCatalogVerifier().verifyWithMedia(
      file,
      OfflinePackageMetadata.fromJson(fixture['metadata']),
      policy: OfflineMediaPolicy(
        maxEncodedBytes: fixture['maxBytes'] as int,
        maxPixels: fixture['maxPixels'] as int,
      ),
    );
    final stage = fixture['stage'];
    if (stage == null) {
      final validated = await result;
      expect(validated.catalog['system'], isNotNull);
    } else {
      await expectLater(
        result,
        throwsA(
          isA<OfflineCatalogFailure>().having(
            (failure) => failure.stage,
            'stage',
            stage,
          ),
        ),
      );
    }
  } finally {
    await directory.delete(recursive: true);
  }
}
