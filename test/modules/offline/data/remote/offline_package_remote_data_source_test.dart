import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_client.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/offline/data/remote/offline_package_remote_data_source.dart';

const _system = '11111111-1111-4111-8111-111111111111';
const _otherSystem = '99999999-9999-4999-8999-999999999999';
const _section = '22222222-2222-4222-8222-222222222222';
const _otherSection = '55555555-5555-4555-8555-555555555555';
const _packageA = '33333333-3333-4333-8333-333333333333';
const _packageB = '44444444-4444-4444-8444-444444444444';

Map<String, dynamic> _row([Map<String, dynamic> changes = const {}]) => {
  'id': _packageA,
  'systemId': _system,
  'systemSlug': 'tren-maya',
  'sectionId': null,
  'version': '9',
  'schemaVersion': 1,
  'sha256': List.filled(64, 'a').join(),
  'bytes': '1024',
  'publishedAt': '2026-12-08T18:00:00.123Z',
  ...changes,
};

final class _FakeApiClient implements ApiClient {
  final Object? response;
  final ApiFailure? failure;
  int calls = 0;
  String? path;
  Map<String, String>? queryParameters;
  bool closed = false;

  _FakeApiClient({this.response, this.failure});

  @override
  Future<Object?> getJson(
    String path, {
    Map<String, String> query = const {},
  }) async {
    calls++;
    this.path = path;
    queryParameters = Map.of(query);
    final error = failure;
    if (error != null) throw error;
    return response;
  }

  @override
  void close() {
    closed = true;
  }
}

Matcher _invalidResponse() => isA<ApiFailure>().having(
  (failure) => failure.kind,
  'kind',
  ApiFailureKind.invalidResponse,
);

void main() {
  group('OfflinePackageRemoteDataSource', () {
    test('consulta el endpoint y selector exactos', () async {
      final client = _FakeApiClient(response: [_row()]);
      final source = OfflinePackageRemoteDataSource(client);
      final packages = await source.listPublishedPackages('tren-maya');
      expect(client.calls, 1);
      expect(client.path, '/api/v1/offline/packages');
      expect(client.queryParameters, {'system': 'tren-maya'});
      expect(packages.single.id, _packageA);
      expect(packages.single.sectionId, isNull);
    });

    test('acepta inventario vacío sin considerarlo un error', () async {
      final source = OfflinePackageRemoteDataSource(
        _FakeApiClient(response: []),
      );
      expect(await source.listPublishedPackages('tren-maya'), isEmpty);
    });

    test('conserva alcances y orden sin fusionar versiones', () async {
      final source = OfflinePackageRemoteDataSource(
        _FakeApiClient(
          response: [
            _row({'id': _packageB, 'sectionId': _section, 'version': '10'}),
            _row(),
          ],
        ),
      );
      final packages = await source.listPublishedPackages('tren-maya');
      expect(packages.map((p) => p.id), [_packageB, _packageA]);
      expect(packages.map((p) => p.version), ['10', '9']);
      expect(packages.first.sectionId, _section);
    });

    test('devuelve una lista inmutable', () async {
      final source = OfflinePackageRemoteDataSource(
        _FakeApiClient(response: [_row()]),
      );
      final packages = await source.listPublishedPackages('tren-maya');
      expect(() => packages.clear(), throwsUnsupportedError);
    });

    test('rechaza selector inválido antes de llamar al cliente', () async {
      final client = _FakeApiClient(response: []);
      final source = OfflinePackageRemoteDataSource(client);
      for (final slug in [
        '',
        'Tren-Maya',
        'a/b',
        'a--b',
        'a\n',
        List.filled(129, 'a').join(),
      ]) {
        await expectLater(
          source.listPublishedPackages(slug),
          throwsArgumentError,
        );
      }
      expect(client.calls, 0);
    });

    test('rechaza respuestas que no son listas', () async {
      for (final body in <Object?>[null, {}, '[]', 1, true]) {
        final source = OfflinePackageRemoteDataSource(
          _FakeApiClient(response: body),
        );
        await expectLater(
          source.listPublishedPackages('tren-maya'),
          throwsA(_invalidResponse()),
        );
      }
    });

    test(
      'rechaza filas incompatibles sin devolver resultados parciales',
      () async {
        for (final bad in <Object?>[
          null,
          1,
          _row({'schemaVersion': 3}),
          _row({'extra': true}),
        ]) {
          final source = OfflinePackageRemoteDataSource(
            _FakeApiClient(response: [_row(), bad]),
          );
          await expectLater(
            source.listPublishedPackages('tren-maya'),
            throwsA(_invalidResponse()),
          );
        }
      },
    );

    test('rechaza un slug distinto del solicitado', () async {
      final source = OfflinePackageRemoteDataSource(
        _FakeApiClient(
          response: [
            _row({'systemSlug': 'otro-sistema'}),
          ],
        ),
      );
      await expectLater(
        source.listPublishedPackages('tren-maya'),
        throwsA(_invalidResponse()),
      );
    });

    test(
      'rechaza UUID de sistema contradictorios para un mismo slug',
      () async {
        final source = OfflinePackageRemoteDataSource(
          _FakeApiClient(
            response: [
              _row(),
              _row({
                'id': _packageB,
                'systemId': _otherSystem,
                'sectionId': _section,
              }),
            ],
          ),
        );
        await expectLater(
          source.listPublishedPackages('tren-maya'),
          throwsA(_invalidResponse()),
        );
      },
    );

    test(
      'rechaza un identificador de paquete repetido en distintos alcances',
      () async {
        final source = OfflinePackageRemoteDataSource(
          _FakeApiClient(
            response: [
              _row(),
              _row({'sectionId': _section}),
            ],
          ),
        );
        await expectLater(
          source.listPublishedPackages('tren-maya'),
          throwsA(_invalidResponse()),
        );
      },
    );

    test('rechaza dos publicaciones del sistema completo', () async {
      final source = OfflinePackageRemoteDataSource(
        _FakeApiClient(
          response: [
            _row(),
            _row({'id': _packageB, 'version': '10'}),
          ],
        ),
      );
      await expectLater(
        source.listPublishedPackages('tren-maya'),
        throwsA(_invalidResponse()),
      );
    });

    test('rechaza dos publicaciones de un mismo tramo', () async {
      final source = OfflinePackageRemoteDataSource(
        _FakeApiClient(
          response: [
            _row({'sectionId': _section}),
            _row({'id': _packageB, 'sectionId': _section, 'version': '10'}),
          ],
        ),
      );
      await expectLater(
        source.listPublishedPackages('tren-maya'),
        throwsA(_invalidResponse()),
      );
    });

    test('acepta tramos distintos y no fija el sistema al Tren Maya', () async {
      final client = _FakeApiClient(
        response: [
          _row({'systemSlug': 'otro-sistema', 'sectionId': _section}),
          _row({
            'id': _packageB,
            'systemSlug': 'otro-sistema',
            'sectionId': _otherSection,
          }),
        ],
      );
      final source = OfflinePackageRemoteDataSource(client);
      final packages = await source.listPublishedPackages('otro-sistema');
      expect(packages.map((p) => p.sectionId), [_section, _otherSection]);
      expect(client.queryParameters, {'system': 'otro-sistema'});
    });

    test(
      'propaga errores de transporte sin cerrar el cliente compartido',
      () async {
        for (final failure in [
          const ApiFailure.connection(),
          const ApiFailure.timeout(),
          const ApiFailure.security(),
          ApiFailure.fromHttpStatus(400),
          ApiFailure.fromHttpStatus(500),
        ]) {
          final client = _FakeApiClient(failure: failure);
          final source = OfflinePackageRemoteDataSource(client);
          await expectLater(
            source.listPublishedPackages('tren-maya'),
            throwsA(same(failure)),
          );
          expect(client.calls, 1);
          expect(client.closed, isFalse);
        }
        final client = _FakeApiClient(response: []);
        await OfflinePackageRemoteDataSource(client)
            .listPublishedPackages('tren-maya');
        expect(client.closed, isFalse);
      },
    );
  });
}
