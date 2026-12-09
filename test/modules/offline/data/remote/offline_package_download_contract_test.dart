import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';
import 'package:luum/modules/offline/data/remote/offline_package_download_contract.dart';

final _metadata = OfflinePackageMetadata.fromJson({
  'id': '33333333-3333-4333-8333-333333333333',
  'systemId': '11111111-1111-4111-8111-111111111111',
  'systemSlug': 'tren-maya',
  'sectionId': null,
  'version': '1',
  'schemaVersion': 1,
  'sha256': List.filled(64, 'a').join(),
  'bytes': '4',
  'publishedAt': '2026-12-08T18:00:00Z',
});

Map<String, List<String>> _headers() => {
  'content-type': ['application/zip'],
  'content-length': ['4'],
  'x-content-sha256': [_metadata.sha256],
};

Matcher _invalid() => isA<ApiFailure>().having(
  (error) => error.kind,
  'kind',
  ApiFailureKind.invalidResponse,
);

Stream<Uint8List> _body(List<List<int>> chunks) =>
    Stream.fromIterable(chunks.map(Uint8List.fromList));

void main() {
  group('OfflinePackageDownloadContract', () {
    test('acepta las cabeceras exactas del contrato', () {
      OfflinePackageDownloadContract.validateHeaders(_metadata, _headers());
    });
    test('acepta nombres sin distinción de mayúsculas e identity', () {
      OfflinePackageDownloadContract.validateHeaders(_metadata, {
        'Content-Type': ['Application/Zip'],
        'Content-Length': ['4'],
        'X-Content-SHA256': [_metadata.sha256],
        'Content-Encoding': ['identity'],
      });
    });
    test('rechaza tipo de contenido diferente', () {
      final headers = _headers()..['content-type'] = ['application/json'];
      expect(
        () =>
            OfflinePackageDownloadContract.validateHeaders(_metadata, headers),
        throwsA(_invalid()),
      );
    });
    test('rechaza longitud ausente', () {
      final headers = _headers()..remove('content-length');
      expect(
        () =>
            OfflinePackageDownloadContract.validateHeaders(_metadata, headers),
        throwsA(_invalid()),
      );
    });
    test('rechaza longitud distinta o no canónica', () {
      for (final size in ['3', '5', '04', '-4', '268435457', '4, 4']) {
        final headers = _headers()..['content-length'] = [size];
        expect(
          () => OfflinePackageDownloadContract.validateHeaders(
            _metadata,
            headers,
          ),
          throwsA(_invalid()),
        );
      }
    });
    test('rechaza longitud duplicada incluso con distinta capitalización', () {
      for (final headers in [
        _headers()..['content-length'] = ['4', '4'],
        _headers()..['Content-Length'] = ['4'],
      ]) {
        expect(
          () => OfflinePackageDownloadContract.validateHeaders(
            _metadata,
            headers,
          ),
          throwsA(_invalid()),
        );
      }
    });
    test('rechaza hash ausente o diferente', () {
      for (final headers in [
        _headers()..remove('x-content-sha256'),
        _headers()..['x-content-sha256'] = [List.filled(64, 'b').join()],
      ]) {
        expect(
          () => OfflinePackageDownloadContract.validateHeaders(
            _metadata,
            headers,
          ),
          throwsA(_invalid()),
        );
      }
    });
    test('rechaza codificación de contenido comprimida', () {
      final headers = _headers()..['content-encoding'] = ['gzip'];
      expect(
        () =>
            OfflinePackageDownloadContract.validateHeaders(_metadata, headers),
        throwsA(_invalid()),
      );
    });
    test('entrega bloques sin acumularlos y omite bloques vacíos', () async {
      final stream = OfflinePackageDownloadContract.validateBody(
        _metadata,
        _body([
          [1, 2],
          [],
          [3, 4],
        ]),
      );
      await expectLater(
        stream,
        emitsInOrder([
          orderedEquals([1, 2]),
          orderedEquals([3, 4]),
          emitsDone,
        ]),
      );
    });
    test('rechaza un cuerpo truncado', () async {
      final stream = OfflinePackageDownloadContract.validateBody(
        _metadata,
        _body([
          [1, 2],
        ]),
      );
      await expectLater(
        stream,
        emitsInOrder([
          orderedEquals([1, 2]),
          emitsError(_invalid()),
          emitsDone,
        ]),
      );
    });
    test('no entrega el bloque que excede el tamaño', () async {
      final stream = OfflinePackageDownloadContract.validateBody(
        _metadata,
        _body([
          [1, 2],
          [3, 4, 5],
        ]),
      );
      await expectLater(
        stream,
        emitsInOrder([
          orderedEquals([1, 2]),
          emitsError(_invalid()),
          emitsDone,
        ]),
      );
    });
    test('rechaza cuerpos broadcast', () async {
      final stream = OfflinePackageDownloadContract.validateBody(
        _metadata,
        _body([
          [1, 2, 3, 4],
        ]).asBroadcastStream(),
      );
      await expectLater(
        stream,
        emitsInOrder([emitsError(_invalid()), emitsDone]),
      );
    });
    test('propaga el error de origen sin tratarlo como éxito', () async {
      final error = StateError('fallo sintético de transporte');
      final stream = OfflinePackageDownloadContract.validateBody(
        _metadata,
        Stream<Uint8List>.error(error),
      );
      await expectLater(
        stream,
        emitsInOrder([emitsError(same(error)), emitsDone]),
      );
    });
    test('rechaza bytes adicionales después de alcanzar la longitud', () async {
      final stream = OfflinePackageDownloadContract.validateBody(
        _metadata,
        _body([
          [1, 2, 3, 4],
          [5],
        ]),
      );
      await expectLater(
        stream,
        emitsInOrder([
          orderedEquals([1, 2, 3, 4]),
          emitsError(_invalid()),
          emitsDone,
        ]),
      );
    });
  });
}
