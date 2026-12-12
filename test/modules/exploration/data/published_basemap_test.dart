import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/binary_api_client.dart';
import 'package:luum/core/network/binary_cancellation.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/exploration/data/local/published_basemap_store.dart';
import 'package:luum/modules/exploration/data/models/basemap_manifest.dart';
import 'package:luum/modules/exploration/data/remote/basemap_remote_data_source.dart';
import 'package:luum/modules/exploration/data/repositories/basemap_repository.dart';

class _Server implements BinaryApiClient {
  int version = 1;
  int marker = 1;
  bool corrupt = false;
  bool invalidPath = false;
  int downloads = 0;
  Map<String, List<int>> get files => {
    'territory.mbtiles': [marker, 2, 3],
    'fonts/OFL.txt': [4, 5],
    'fonts/Noto Sans Regular/0-255.pbf': [6, 7],
    if (invalidPath) '../escape': [8],
  };
  List<int> get manifest => utf8.encode(jsonEncode({
    'schema': 1,
    'source': 'OpenStreetMap / OpenMapTiles; fonts: Protomaps Noto Sans OFL',
    'tiles': {'tiles': 313292, 'minzoom': 0, 'maxzoom': 14, 'bounds': '-96,13,-84,24'},
    'files': files.map((name, bytes) => MapEntry(name, {
      'bytes': bytes.length, 'sha256': sha256.convert(bytes).toString(),
    })),
  }));
  String get identity => sha256.convert(manifest).toString();

  @override
  Future<T> consumeBinary<T>(String path, {
    required BinaryResponseConsumer<T> consume,
    BinaryCancellation? cancellation,
  }) async {
    cancellation?.throwIfCancelled();
    final base = BasemapRemoteDataSource.path;
    if (path == base) {
      return consume({
        'content-type': ['application/json; charset=utf-8'],
        'x-content-sha256': [identity],
        'x-basemap-version': [version.toString()],
      }, Stream.value(Uint8List.fromList(manifest)));
    }
    expect(path, startsWith('$base/$identity/resources/'));
    final hash = path.split('/').last;
    final bytes = files.values.firstWhere((value) => sha256.convert(value).toString() == hash);
    downloads++;
    final result = await consume({
      'content-type': ['application/octet-stream'],
      'content-length': [bytes.length.toString()],
      'x-content-sha256': [hash],
    }, Stream.value(Uint8List.fromList(corrupt ? [for (final byte in bytes) byte ^ 1] : bytes)));
    cancellation?.throwIfCancelled();
    return result;
  }
}

void main() {
  late Directory support;
  late _Server server;
  late PublishedBasemapStore store;
  late BasemapRepository repository;
  setUp(() async {
    support = await Directory.systemTemp.createTemp('luum-published-map-');
    server = _Server();
    store = PublishedBasemapStore(support);
    repository = BasemapRepository(store, BasemapRemoteDataSource(server));
  });
  tearDown(() => support.delete(recursive: true));

  Future<InstalledBasemap> install({BinaryCancellation? cancellation, BasemapProgress? progress}) async {
    final token = cancellation ?? BinaryCancellation();
    final offer = await repository.consult(token);
    return repository.install(offer, token, progress ?? (_, _) {});
  }

  test('instala por streaming, reabre sin red y no redescarga la misma versión', () async {
    expect(await repository.read(), isNull);
    final installed = await install();
    expect(installed.version, 1);
    expect(installed.identity, server.identity);
    expect(server.downloads, 3);
    final offline = BasemapRepository(PublishedBasemapStore(support), null);
    final reopened = await offline.read();
    expect(reopened?.map.sourceUrl, installed.map.sourceUrl);
    expect(reopened?.identity, server.identity);
    await install();
    expect(server.downloads, 3);
  });

  test('corrupción del mismo tamaño no activa la versión nueva', () async {
    final original = await install();
    server.version = 2;
    server.marker = 9;
    server.corrupt = true;
    await expectLater(install(), throwsFormatException);
    expect((await repository.read())?.identity, original.identity);
    expect(await store.root.list().length, 1);
    server.corrupt = false;
    final updated = await install();
    expect(updated.version, 2);
    expect((await repository.read())?.identity, updated.identity);
    expect(await original.map.directory.exists(), isTrue);
  });

  test('rechaza retroceso y conflicto de identidad en una misma versión', () async {
    server.version = 2;
    final original = await install();
    server.version = 1;
    await expectLater(install(), throwsFormatException);
    server.version = 2;
    server.marker = 9;
    await expectLater(install(), throwsFormatException);
    expect((await repository.read())?.identity, original.identity);
    expect(server.downloads, 3);
  });

  test('cancelación y restos de descarga no crean mapa activo', () async {
    final token = BinaryCancellation();
    await expectLater(install(cancellation: token, progress: (_, _) => token.cancel()),
        throwsA(isA<ApiFailure>()));
    expect(await repository.read(), isNull);
    expect(await store.root.list().length, 0);
    await Directory.fromUri(store.root.uri.resolve('.pending-interrupted/')).create();
    expect(await repository.read(), isNull);
    await install();
    expect(await store.root.list().length, 1);
  });

  test('manifiesto con ruta no autorizada se rechaza antes de descargar', () async {
    server.invalidPath = true;
    await expectLater(install(), throwsFormatException);
    expect(server.downloads, 0);
    expect(await repository.read(), isNull);
  });

  test('el manifiesto debe coincidir con su digest y presupuesto', () {
    expect(() => BasemapManifest.parse(server.manifest, List.filled(64, '0').join(), published: true),
        throwsFormatException);
    final raw = utf8.encode(jsonEncode({'schema': 1, 'files': {
      'territory.mbtiles': {'bytes': BasemapManifest.maxBytes + 1, 'sha256': List.filled(64, 'a').join()},
      'fonts/OFL.txt': {'bytes': 1, 'sha256': List.filled(64, 'a').join()},
      'fonts/Noto Sans Regular/0-255.pbf': {'bytes': 1, 'sha256': List.filled(64, 'a').join()},
    }}));
    expect(() => BasemapManifest.parse(raw, sha256.convert(raw).toString()), throwsFormatException);
  });
}
