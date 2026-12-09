import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/offline/data/local/offline_zip_inspector.dart';
import 'package:luum/modules/offline/data/local/offline_zip_payload_auditor.dart';

const _valid =
    'UEsDBBQAAAAIAAAAIQDCQSQ1BQAAAAMAAAAMAAAAY2F0YWxvZy5qc29uS0xKBgBQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0A'
    'AABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAwkEkNQUAAAADAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29u'
    'UEsBAhQDFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAAAAAAAAAAAAAIABLwAAAG1hbmlmZXN0Lmpzb25QSwUGAAAAAAIAAgB1AAAA'
    'XAAAAAAA';

const _large =
    'UEsDBBQAAAAIAAAAIQB7OuNWNAEAAOCTBAAMAAAAY2F0YWxvZy5qc29u7cEBDQAAAMKgbO9fyh4OKAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+DFQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAA'
    'AA0AAABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAezrjVjQBAADgkwQADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5q'
    'c29uUEsBAhQDFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAAAAAAAAAAAAAIABXgEAAG1hbmlmZXN0Lmpzb25QSwUGAAAAAAIAAgB1'
    'AAAAiwEAAAAA';

const _multi =
    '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';

const _wrongCrc =
    'UEsDBBQAAAAIAAAAIQAAAAAABQAAAAMAAAAMAAAAY2F0YWxvZy5qc29uS0xKBgBQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0A'
    'AABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAAAAAAAUAAAADAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29u'
    'UEsBAhQDFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAAAAAAAAAAAAAIABLwAAAG1hbmlmZXN0Lmpzb25QSwUGAAAAAAIAAgB1AAAA'
    'XAAAAAAA';

const _short =
    'UEsDBBQAAAAIAAAAIQDCQSQ1BQAAAAQAAAAMAAAAY2F0YWxvZy5qc29uS0xKBgBQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0A'
    'AABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAwkEkNQUAAAAEAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29u'
    'UEsBAhQDFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAAAAAAAAAAAAAIABLwAAAG1hbmlmZXN0Lmpzb25QSwUGAAAAAAIAAgB1AAAA'
    'XAAAAAAA';

const _excess =
    'UEsDBBQAAAAIAAAAIQB7OuNWNAEAAAIAAAAMAAAAY2F0YWxvZy5qc29u7cEBDQAAAMKgbO9fyh4OKAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
    'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+DFQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAA'
    'AA0AAABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAezrjVjQBAAACAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5q'
    'c29uUEsBAhQDFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAAAAAAAAAAAAAIABXgEAAG1hbmlmZXN0Lmpzb25QSwUGAAAAAAIAAgB1'
    'AAAAiwEAAAAA';

const _invalid =
    'UEsDBBQAAAAIAAAAIQDCQSQ1BQAAAAMAAAAMAAAAY2F0YWxvZy5qc29uB0xKBgBQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0A'
    'AABtYW5pZmVzdC5qc29ue31QSwECFAMUAAAACAAAACEAwkEkNQUAAAADAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29u'
    'UEsBAhQDFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAAAAAAAAAAAAAIABLwAAAG1hbmlmZXN0Lmpzb25QSwUGAAAAAAIAAgB1AAAA'
    'XAAAAAAA';

const _storedBad =
    'UEsDBBQAAAAIAAAAIQDCQSQ1BQAAAAMAAAAMAAAAY2F0YWxvZy5qc29uS0xKBgBQSwMEFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0A'
    'AABtYW5pZmVzdC5qc29uIX1QSwECFAMUAAAACAAAACEAwkEkNQUAAAADAAAADAAAAAAAAAAAAAAAgAEAAAAAY2F0YWxvZy5qc29u'
    'UEsBAhQDFAAAAAAAAAAhAEO/pqMCAAAAAgAAAA0AAAAAAAAAAAAAAIABLwAAAG1hbmlmZXN0Lmpzb25QSwUGAAAAAAIAAgB1AAAA'
    'XAAAAAAA';

void main() {
  const auditor = OfflineZipPayloadAuditor();
  late Directory root;
  late File file;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-zip-payload-');
    file = File.fromUri(root.uri.resolve('package.zip'));
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  Future<List<OfflineZipPayloadAuditEntry>> audit(String fixture) async {
    await file.writeAsBytes(base64Decode(fixture));
    return auditor.audit(file);
  }

  Matcher failure(OfflineZipPayloadFailureKind kind, String path) => throwsA(
    isA<OfflineZipPayloadFailure>()
        .having((e) => e.kind, 'kind', kind)
        .having((e) => e.path, 'path', path),
  );

  test('STORED y DEFLATE: hashes reales y resultado inmutable', () async {
    final result = await audit(_valid);
    expect(result.map((e) => e.path), ['catalog.json', 'manifest.json']);
    expect(result.map((e) => e.bytes), [3, 2]);
    expect(
      result.first.sha256,
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(
      result.last.sha256,
      '44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a',
    );
    expect(() => result.clear(), throwsUnsupportedError);
    expect(await file.readAsBytes(), base64Decode(_valid));
    expect(await root.list().length, 1);
  });
  test('expansion en multiples bloques de salida', () async {
    final result = await audit(_large);
    expect(result.first.bytes, 300000);
    expect(
      result.first.sha256,
      '3cdc92c3d725c404c8cfaa26d17a7ff0420dac1c5fc5a837c8d819f07a9ee698',
    );
  });
  test('lectura comprimida en multiples bloques', () async {
    final result = await audit(_multi);
    expect(result.first.bytes, 5000);
    expect(
      result.first.sha256,
      '49596aa6f9c6092ee009ed645857860eabdd472694bf8e001425a26309cf4c37',
    );
  });
  test('rechaza CRC incorrecto en DEFLATE', () async {
    await expectLater(
      audit(_wrongCrc),
      failure(OfflineZipPayloadFailureKind.crcMismatch, 'catalog.json'),
    );
  });
  test('rechaza salida inferior al tamano declarado', () async {
    await expectLater(
      audit(_short),
      failure(OfflineZipPayloadFailureKind.lengthMismatch, 'catalog.json'),
    );
  });
  test('rechaza expansion superior al tamano declarado', () async {
    await expectLater(
      audit(_excess),
      failure(OfflineZipPayloadFailureKind.lengthMismatch, 'catalog.json'),
    );
    expect(await root.list().length, 1);
  });
  test('rechaza bloque DEFLATE con tipo reservado', () async {
    await expectLater(
      audit(_invalid),
      failure(OfflineZipPayloadFailureKind.invalidDeflate, 'catalog.json'),
    );
  });
  test('rechaza corrupcion STORED y no devuelve resultado parcial', () async {
    await expectLater(
      audit(_storedBad),
      failure(OfflineZipPayloadFailureKind.crcMismatch, 'manifest.json'),
    );
  });
  test('aplica primero las restricciones estructurales', () async {
    final data = base64Decode(_valid);
    await file.writeAsBytes(data.sublist(0, data.length - 1));
    await expectLater(auditor.audit(file), throwsA(isA<OfflineZipFailure>()));
  });
}
