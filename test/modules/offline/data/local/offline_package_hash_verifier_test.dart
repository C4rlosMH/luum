import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/offline/data/local/offline_package_hash_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

const _abcHash =
    'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad';
const _largeHash =
    '5576a58a474142a55f619be58eea2c14d7d7937cb99d5ef600a704fcde5ddbd8';

OfflinePackageMetadata metadata({int bytes = 3, String hash = _abcHash}) =>
    OfflinePackageMetadata.fromJson(<String, dynamic>{
      'id': '11111111-1111-4111-8111-111111111111',
      'systemId': '22222222-2222-4222-8222-222222222222',
      'systemSlug': 'tren-maya',
      'sectionId': null,
      'version': '1',
      'schemaVersion': 1,
      'sha256': hash,
      'bytes': bytes.toString(),
      'publishedAt': '2026-12-08T00:00:00Z',
    });

Matcher failure(OfflinePackageIntegrityKind kind) => throwsA(
  isA<OfflinePackageIntegrityFailure>().having((e) => e.kind, 'kind', kind),
);

void main() {
  late Directory root;
  late File file;
  const verifier = OfflinePackageHashVerifier();

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-hash-test-');
    file = File.fromUri(root.uri.resolve('package.zip'));
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('acepta vector SHA-256 conocido y conserva el archivo', () async {
    await file.writeAsBytes([97, 98, 99]);
    await verifier.verify(file, metadata());
    expect(await file.readAsBytes(), [97, 98, 99]);
  });

  test(
    'verifica archivo de 300000 bytes mediante lectura incremental',
    () async {
      await file.writeAsBytes(List<int>.generate(300000, (i) => i % 256));
      await verifier.verify(file, metadata(bytes: 300000, hash: _largeHash));
    },
  );

  test('rechaza modificación que conserva la longitud', () async {
    await file.writeAsBytes([97, 98, 100]);
    await expectLater(
      verifier.verify(file, metadata()),
      failure(OfflinePackageIntegrityKind.hashMismatch),
    );
    expect(await file.readAsBytes(), [97, 98, 100]);
  });

  test('rechaza archivo truncado', () async {
    await file.writeAsBytes([97, 98]);
    await expectLater(
      verifier.verify(file, metadata()),
      failure(OfflinePackageIntegrityKind.lengthMismatch),
    );
  });

  test('rechaza bytes adicionales', () async {
    await file.writeAsBytes([97, 98, 99, 100]);
    await expectLater(
      verifier.verify(file, metadata()),
      failure(OfflinePackageIntegrityKind.lengthMismatch),
    );
  });

  test('rechaza archivo vacío', () async {
    await file.create();
    await expectLater(
      verifier.verify(file, metadata()),
      failure(OfflinePackageIntegrityKind.lengthMismatch),
    );
  });

  test('rechaza archivo inexistente', () async {
    await expectLater(
      verifier.verify(file, metadata()),
      failure(OfflinePackageIntegrityKind.notRegularFile),
    );
  });

  test('rechaza directorio presentado como archivo', () async {
    await Directory(file.path).create();
    await expectLater(
      verifier.verify(file, metadata()),
      failure(OfflinePackageIntegrityKind.notRegularFile),
    );
  });

  test('no reutiliza el resultado de una verificación anterior', () async {
    await file.writeAsBytes([97, 98, 99]);
    await verifier.verify(file, metadata());
    await file.writeAsBytes([99, 98, 97]);
    await expectLater(
      verifier.verify(file, metadata()),
      failure(OfflinePackageIntegrityKind.hashMismatch),
    );
  });
}
