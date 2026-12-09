import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/core/network/binary_cancellation.dart';
import 'package:luum/core/network/dio_api_client.dart';
import 'package:luum/modules/offline/data/local/offline_package_download_service.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';
import 'package:luum/modules/offline/data/remote/offline_package_binary_data_source.dart';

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

Stream<Uint8List> _chunks(List<List<int>> values) =>
    Stream.fromIterable(values.map(Uint8List.fromList));

Matcher _failure(ApiFailureKind kind) =>
    isA<ApiFailure>().having((error) => error.kind, 'kind', kind);

final class _Adapter implements HttpClientAdapter {
  final Stream<Uint8List> Function()? body;
  final bool invalidHeaders;
  final bool waitForCancel;
  final bool stallBody;
  final started = Completer<void>();
  final cancelled = Completer<void>();
  int requests = 0;

  _Adapter({
    this.body,
    this.invalidHeaders = false,
    this.waitForCancel = false,
    this.stallBody = false,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    if (!started.isCompleted) started.complete();
    if (cancelFuture != null) {
      unawaited(
        cancelFuture.then((_) {
          if (!cancelled.isCompleted) cancelled.complete();
        }),
      );
    }
    DioException cancellationError() =>
        DioException(requestOptions: options, type: DioExceptionType.cancel);
    if (waitForCancel) {
      await cancelFuture!;
      throw cancellationError();
    }
    Stream<Uint8List> stalled() async* {
      yield Uint8List.fromList([1, 2]);
      await cancelFuture!;
      // Dio propaga la cancelación del stream. El adaptador termina sin
      // lanzar una segunda excepción durante la cancelación de la suscripción.
    }

    final headers = _headers();
    if (invalidHeaders) headers['content-length'] = ['5'];
    return ResponseBody(
      stallBody
          ? stalled()
          : (body?.call() ??
                _chunks([
                  [1, 2],
                  [3, 4],
                ])),
      200,
      headers: headers,
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-download-test-');
  });
  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  OfflinePackageDownloadService service(
    _Adapter adapter, {
    Directory? directory,
  }) {
    final client = DioApiClient(
      AuraBehConfig.fromUrl('https://example.test'),
      adapter: adapter,
    );
    addTearDown(client.close);
    return OfflinePackageDownloadService(
      OfflinePackageBinaryDataSource(client),
      root: directory ?? root,
    );
  }

  Future<void> empty() async => expect(await root.list().toList(), isEmpty);

  test(
    'escribe bloques, informa progreso y entrega solo ZIP completo',
    () async {
      final progress = <int>[];
      final result = await service(_Adapter()).download(
        _metadata,
        onProgress: (value) {
          expect(value.totalBytes, 4);
          progress.add(value.writtenBytes);
        },
      );
      expect(result.metadata, same(_metadata));
      expect(progress, [0, 2, 4]);
      expect(await result.file.readAsBytes(), [1, 2, 3, 4]);
      expect(result.file.uri.pathSegments.last, 'package.zip');
      expect(await result.file.parent.list().length, 1);
      await result.discard();
      await empty();
    },
  );

  test(
    'descargas sucesivas tienen directorios distintos y descarte idempotente',
    () async {
      final downloader = service(_Adapter());
      final a = await downloader.download(_metadata);
      final b = await downloader.download(_metadata);
      expect(a.file.path, isNot(b.file.path));
      await a.discard();
      await a.discard();
      expect(await b.file.exists(), isTrue);
      await b.discard();
      await empty();
    },
  );

  test('cabeceras inválidas no dejan archivos', () async {
    await expectLater(
      service(_Adapter(invalidHeaders: true)).download(_metadata),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    await empty();
  });

  test('truncamiento elimina el parcial', () async {
    await expectLater(
      service(
        _Adapter(
          body: () => _chunks([
            [1, 2],
          ]),
        ),
      ).download(_metadata),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    await empty();
  });

  test('exceso elimina el parcial', () async {
    await expectLater(
      service(
        _Adapter(
          body: () => _chunks([
            [1, 2],
            [3, 4, 5],
          ]),
        ),
      ).download(_metadata),
      throwsA(_failure(ApiFailureKind.invalidResponse)),
    );
    await empty();
  });

  test('error de socket durante escritura elimina el parcial', () async {
    final adapter = _Adapter(
      body: () async* {
        yield Uint8List.fromList([1, 2]);
        throw const SocketException('fallo sintético');
      },
    );
    await expectLater(
      service(adapter).download(_metadata),
      throwsA(_failure(ApiFailureKind.connection)),
    );
    await empty();
  });

  test('error de observador preserva causa y elimina parcial', () async {
    final error = StateError('observador sintético');
    await expectLater(
      service(_Adapter()).download(
        _metadata,
        onProgress: (p) {
          if (p.writtenBytes > 0) throw error;
        },
      ),
      throwsA(same(error)),
    );
    await empty();
  });

  test('cancelación previa no abre red ni crea directorios', () async {
    final adapter = _Adapter();
    final cancellation = BinaryCancellation()..cancel();
    await expectLater(
      service(adapter).download(_metadata, cancellation: cancellation),
      throwsA(_failure(ApiFailureKind.cancelled)),
    );
    expect(adapter.requests, 0);
    await empty();
  });

  test('cancelación antes de cabeceras llega al adaptador', () async {
    final adapter = _Adapter(waitForCancel: true);
    final cancellation = BinaryCancellation();
    final pending = service(adapter)
        .download(_metadata, cancellation: cancellation);
    final result = expectLater(
      pending,
      throwsA(_failure(ApiFailureKind.cancelled)),
    );
    await adapter.started.future.timeout(const Duration(seconds: 5));
    cancellation.cancel();
    await result.timeout(const Duration(seconds: 5));
    await adapter.cancelled.future.timeout(const Duration(seconds: 5));
    await empty();
  });

  test(
    'cancelación durante descarga detenida llega al adaptador y limpia',
    () async {
      final adapter = _Adapter(stallBody: true);
      final cancellation = BinaryCancellation();
      final first = Completer<void>();
      final pending = service(adapter).download(
        _metadata,
        cancellation: cancellation,
        onProgress: (p) {
          if (p.writtenBytes == 2) first.complete();
        },
      );
      final result = expectLater(
        pending,
        throwsA(_failure(ApiFailureKind.cancelled)),
      );
      await first.future.timeout(const Duration(seconds: 5));
      cancellation.cancel();
      await result.timeout(const Duration(seconds: 5));
      await adapter.cancelled.future.timeout(const Duration(seconds: 5));
      await empty();
    },
  );

  test('cancelación al 100 por ciento no entrega ZIP', () async {
    final cancellation = BinaryCancellation();
    await expectLater(
      service(_Adapter()).download(
        _metadata,
        cancellation: cancellation,
        onProgress: (p) {
          if (p.writtenBytes == p.totalBytes) cancellation.cancel();
        },
      ),
      throwsA(_failure(ApiFailureKind.cancelled)),
    );
    await empty();
  });

  test(
    'rechaza concurrencia en la misma instancia y permite nuevo intento',
    () async {
      final release = Completer<void>();
      final adapter = _Adapter(
        body: () async* {
          await release.future;
          yield Uint8List.fromList([1, 2, 3, 4]);
        },
      );
      final downloader = service(adapter);
      final pending = downloader.download(_metadata);
      await adapter.started.future.timeout(const Duration(seconds: 5));
      try {
        await expectLater(downloader.download(_metadata), throwsStateError);
        expect(adapter.requests, 1);
      } finally {
        release.complete();
      }
      final first = await pending;
      await first.discard();
      final next = await downloader.download(_metadata);
      await next.discard();
      await empty();
    },
  );

  test('raíz inexistente falla sin abrir red', () async {
    final adapter = _Adapter();
    final missing = Directory.fromUri(root.uri.resolve('missing/'));
    await expectLater(
      service(adapter, directory: missing).download(_metadata),
      throwsA(isA<FileSystemException>()),
    );
    expect(adapter.requests, 0);
    await empty();
  });

  test(
    'limpieza conserva archivos ajenos y permite repetir tras fallo',
    () async {
      final other = File.fromUri(root.uri.resolve('other.txt'));
      await other.writeAsString('conservar');
      final downloader = service(_Adapter());
      final cancellation = BinaryCancellation();
      await expectLater(
        downloader.download(
          _metadata,
          cancellation: cancellation,
          onProgress: (_) => cancellation.cancel(),
        ),
        throwsA(_failure(ApiFailureKind.cancelled)),
      );
      expect(await other.readAsString(), 'conservar');
      final next = await downloader.download(_metadata);
      await next.discard();
      expect(await root.list().length, 1);
    },
  );
}
