import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/offline/data/local/offline_zip_inspector.dart';

const _valid =
    'UEsDBBQAAAAIAAAAIQBDv6ajBAAAAAIAAAAMAAAAY2F0YWxvZy5qc29uq64FAFBLAwQUAAAACAAAACEAL32pUw4AAAAMAAAAWwAAAG1lZGlhL29iamVjdHMvYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYS9wb3J0YWRhLndlYnAL8nRzS0xKTgl3dQoAAFBLAwQUAAAAAAAAACEAQ7+mowIAAAACAAAADQAAAG1hbmlmZXN0Lmpzb257fVBLAQIUAxQAAAAIAAAAIQBDv6ajBAAAAAIAAAAMAAAAAAAAAAAAAACAAQAAAABjYXRhbG9nLmpzb25QSwECFAMUAAAACAAAACEAL32pUw4AAAAMAAAAWwAAAAAAAAAAAAAAgAEuAAAAbWVkaWEvb2JqZWN0cy9hYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhL3BvcnRhZGEud2VicFBLAQIUAxQAAAAAAAAAIQBDv6ajAgAAAAIAAAANAAAAAAAAAAAAAACAAbUAAABtYW5pZmVzdC5qc29uUEsFBgAAAAADAAMA/gAAAOIAAAAAAA==';
const _duplicate =
    'UEsDBBQAAAAIAAAAIQBDv6ajBAAAAAIAAAAMAAAAY2F0YWxvZy5qc29uq64FAFBLAwQUAAAACAAAACEAQ7+mowQAAAACAAAADAAAAGNhdGFsb2cuanNvbquuBQBQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAQ7+mowQAAAACAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29uUEsBAhQDFAAAAAgAAAAhAEO/pqMEAAAAAgAAAAwAAAAAAAAAAAAAAIABLgAAAGNhdGFsb2cuanNvblBLAQIUAxQAAAAAAAAAIQBDv6ajAgAAAAIAAAANAAAAAAAAAAAAAACAAVwAAABtYW5pZmVzdC5qc29uUEsFBgAAAAADAAMArwAAAIkAAAAAAA==';
const _missing =
    'UEsDBBQAAAAIAAAAIQBDv6ajBAAAAAIAAAAMAAAAY2F0YWxvZy5qc29uq64FAFBLAwQUAAAACAAAACEAL32pUw4AAAAMAAAAWwAAAG1lZGlhL29iamVjdHMvYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYS9wb3J0YWRhLndlYnAL8nRzS0xKTgl3dQoAAFBLAQIUAxQAAAAIAAAAIQBDv6ajBAAAAAIAAAAMAAAAAAAAAAAAAACAAQAAAABjYXRhbG9nLmpzb25QSwECFAMUAAAACAAAACEAL32pUw4AAAAMAAAAWwAAAAAAAAAAAAAAgAEuAAAAbWVkaWEvb2JqZWN0cy9hYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhL3BvcnRhZGEud2VicFBLBQYAAAAAAgACAMMAAAC1AAAAAAA=';
const _traversal =
    'UEsDBBQAAAAIAAAAIQBDv6ajBAAAAAIAAAAMAAAAY2F0YWxvZy5qc29uq64FAFBLAwQUAAAAAAAAACEAgxbcjAEAAAABAAAADAAAAC4uL2V2aWwud2VicHhQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAQ7+mowQAAAACAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29uUEsBAhQDFAAAAAAAAAAhAIMW3IwBAAAAAQAAAAwAAAAAAAAAAAAAAIABLgAAAC4uL2V2aWwud2VicFBLAQIUAxQAAAAAAAAAIQBDv6ajAgAAAAIAAAANAAAAAAAAAAAAAACAAVkAAABtYW5pZmVzdC5qc29uUEsFBgAAAAADAAMArwAAAIYAAAAAAA==';
const _unknown =
    'UEsDBBQAAAAIAAAAIQBDv6ajBAAAAAIAAAAMAAAAY2F0YWxvZy5qc29uq64FAFBLAwQUAAAAAAAAACEAgxbcjAEAAAABAAAACQAAAG90aGVyLnR4dHhQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAQ7+mowQAAAACAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29uUEsBAhQDFAAAAAAAAAAhAIMW3IwBAAAAAQAAAAkAAAAAAAAAAAAAAIABLgAAAG90aGVyLnR4dFBLAQIUAxQAAAAAAAAAIQBDv6ajAgAAAAIAAAANAAAAAAAAAAAAAACAAVYAAABtYW5pZmVzdC5qc29uUEsFBgAAAAADAAMArAAAAIMAAAAAAA==';
const _largeTotal =
    'UEsDBBQAAAAIAAAAIQBDv6ajBAAAAAAAAAQMAAAAY2F0YWxvZy5qc29uq64FAFBLAwQUAAAACAAAACEAgxbcjAMAAAAAAAAEVQAAAG1lZGlhLzAvYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYS9wb3J0YWRhLndlYnCrAABQSwMEFAAAAAgAAAAhAIMW3IwDAAAAAAAABFUAAABtZWRpYS8xL2FhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWEvcG9ydGFkYS53ZWJwqwAAUEsDBBQAAAAIAAAAIQCDFtyMAwAAAAAAAARVAAAAbWVkaWEvMi9hYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhL3BvcnRhZGEud2VicKsAAFBLAwQUAAAACAAAACEAgxbcjAMAAAAAAAAEVQAAAG1lZGlhLzMvYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYS9wb3J0YWRhLndlYnCrAABQSwMEFAAAAAgAAAAhAIMW3IwDAAAAAAAABFUAAABtZWRpYS80L2FhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWEvcG9ydGFkYS53ZWJwqwAAUEsDBBQAAAAAAAAAIQBDv6ajAgAAAAIAAAANAAAAbWFuaWZlc3QuanNvbnt9UEsBAhQDFAAAAAgAAAAhAEO/pqMEAAAAAAAABAwAAAAAAAAAAAAAAIABAAAAAGNhdGFsb2cuanNvblBLAQIUAxQAAAAIAAAAIQCDFtyMAwAAAAAAAARVAAAAAAAAAAAAAACAAS4AAABtZWRpYS8wL2FhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWEvcG9ydGFkYS53ZWJwUEsBAhQDFAAAAAgAAAAhAIMW3IwDAAAAAAAABFUAAAAAAAAAAAAAAIABpAAAAG1lZGlhLzEvYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYS9wb3J0YWRhLndlYnBQSwECFAMUAAAACAAAACEAgxbcjAMAAAAAAAAEVQAAAAAAAAAAAAAAgAEaAQAAbWVkaWEvMi9hYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhL3BvcnRhZGEud2VicFBLAQIUAxQAAAAIAAAAIQCDFtyMAwAAAAAAAARVAAAAAAAAAAAAAACAAZABAABtZWRpYS8zL2FhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWEvcG9ydGFkYS53ZWJwUEsBAhQDFAAAAAgAAAAhAIMW3IwDAAAAAAAABFUAAAAAAAAAAAAAAIABBgIAAG1lZGlhLzQvYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYS9wb3J0YWRhLndlYnBQSwECFAMUAAAAAAAAACEAQ7+mowIAAAACAAAADQAAAAAAAAAAAAAAgAF8AgAAbWFuaWZlc3QuanNvblBLBQYAAAAABwAHAAQDAACpAgAAAAA=';
const _central = 226;
const _end = 480;

Matcher failure(OfflineZipFailureKind kind) =>
    throwsA(isA<OfflineZipFailure>().having((e) => e.kind, 'kind', kind));

void main() {
  const inspector = OfflineZipInspector();
  late Directory root;
  late File file;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-zip-test-');
    file = File.fromUri(root.uri.resolve('package.zip'));
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  Future<void> reject(
    String fixture,
    OfflineZipFailureKind kind, [
    void Function(ByteData)? mutate,
  ]) async {
    final data = base64Decode(fixture);
    mutate?.call(ByteData.sublistView(data));
    await file.writeAsBytes(data);
    await expectLater(inspector.inspect(file), failure(kind));
    expect(await file.readAsBytes(), data);
  }

  test('acepta perfil del productor y conserva archivo', () async {
    final data = base64Decode(_valid);
    await file.writeAsBytes(data);
    final result = await inspector.inspect(file);
    expect(result.map((e) => e.path), [
      'catalog.json',
      'media/objects/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/portada.webp',
      'manifest.json',
    ]);
    expect(result.map((e) => e.method), [8, 8, 0]);
    expect(result.first.bytes, 2);
    expect(result.first.dataOffset, 42);
    expect(() => result.clear(), throwsUnsupportedError);
    expect(await file.readAsBytes(), data);
  });
  test('rechaza archivo inexistente', () async {
    await expectLater(
      inspector.inspect(file),
      failure(OfflineZipFailureKind.structure),
    );
  });
  test('rechaza ZIP truncado', () async {
    final data = base64Decode(_valid);
    await file.writeAsBytes(data.sublist(0, data.length - 1));
    await expectLater(
      inspector.inspect(file),
      failure(OfflineZipFailureKind.structure),
    );
  });
  test(
    'rechaza duplicados',
    () => reject(_duplicate, OfflineZipFailureKind.duplicate),
  );
  test(
    'rechaza ausencia de manifiesto',
    () => reject(_missing, OfflineZipFailureKind.missing),
  );
  test(
    'rechaza recorrido de directorios',
    () => reject(_traversal, OfflineZipFailureKind.path),
  );
  test(
    'rechaza entrada ajena',
    () => reject(_unknown, OfflineZipFailureKind.path),
  );
  test(
    'rechaza cifrado',
    () => reject(
      _valid,
      OfflineZipFailureKind.unsupported,
      (d) => d.setUint16(_central + 8, 1, Endian.little),
    ),
  );
  test(
    'rechaza metodo ajeno',
    () => reject(
      _valid,
      OfflineZipFailureKind.unsupported,
      (d) => d.setUint16(_central + 10, 12, Endian.little),
    ),
  );
  test(
    'rechaza descriptor de datos fuera del perfil',
    () => reject(
      _valid,
      OfflineZipFailureKind.unsupported,
      (d) => d.setUint16(_central + 8, 8, Endian.little),
    ),
  );
  test(
    'rechaza enlace simbolico declarado',
    () => reject(
      _valid,
      OfflineZipFailureKind.unsupported,
      (d) => d.setUint32(_central + 38, 0xa0000000, Endian.little),
    ),
  );
  test(
    'rechaza exceso de entradas',
    () => reject(
      _valid,
      OfflineZipFailureKind.limits,
      (d) => d.setUint16(_end + 10, 4097, Endian.little),
    ),
  );
  test(
    'rechaza exceso individual declarado',
    () => reject(
      _valid,
      OfflineZipFailureKind.limits,
      (d) => d.setUint32(_central + 24, 67108865, Endian.little),
    ),
  );
  test(
    'rechaza exceso total declarado',
    () => reject(_largeTotal, OfflineZipFailureKind.limits),
  );
  test(
    'rechaza discrepancia local y central',
    () => reject(
      _valid,
      OfflineZipFailureKind.structure,
      (d) => d.setUint32(14, 0, Endian.little),
    ),
  );
  test(
    'rechaza desplazamiento local fuera de rango',
    () => reject(
      _valid,
      OfflineZipFailureKind.structure,
      (d) => d.setUint32(_central + 42, _central, Endian.little),
    ),
  );
  test(
    'rechaza discrepancia de nombre local',
    () => reject(
      _valid,
      OfflineZipFailureKind.structure,
      (d) => d.setUint8(30, 120),
    ),
  );
  test(
    'rechaza archivo multidisco',
    () => reject(
      _valid,
      OfflineZipFailureKind.unsupported,
      (d) => d.setUint16(_end + 4, 1, Endian.little),
    ),
  );
}
