import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/exploration/data/local/qa_satellite_basemap.dart';
import 'package:luum/modules/exploration/presentation/map/luum_map_style.dart';

void main() {
  late Directory root;
  late String digest;
  late File file;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-qa-raster-');
    final bytes = [1, 2, 3];
    digest = sha256.convert(bytes).toString();
    file = File.fromUri(root.uri.resolve('qa-raster-$digest.mbtiles'));
    await file.writeAsBytes(bytes);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('verifica bytes de fixture en isolate', () async {
    expect(
      (await QaSatelliteBasemap.openInWorker(root, digest)).path,
      file.path,
    );
  });

  test('rechaza alteración de igual longitud', () async {
    await file.writeAsBytes([3, 2, 1]);
    await expectLater(
      QaSatelliteBasemap.open(root, digest),
      throwsFormatException,
    );
  });

  test('rechaza identidad arbitraria y archivo faltante', () async {
    await expectLater(
      QaSatelliteBasemap.open(root, '../mapa'),
      throwsFormatException,
    );
    await file.delete();
    await expectLater(
      QaSatelliteBasemap.open(root, digest),
      throwsFormatException,
    );
  });

  test('rechaza recurso vacío', () async {
    final empty = sha256.convert(const <int>[]).toString();
    await File.fromUri(root.uri.resolve('qa-raster-$empty.mbtiles')).create();
    await expectLater(
      QaSatelliteBasemap.open(root, empty),
      throwsFormatException,
    );
  });

  test('QA no atribuye imágenes sintéticas a Sentinel y conserva validación de rutas', () {
    final source = LuumSatelliteSource.qa(path: '/private/qa.mbtiles');
    expect(source.attribution, 'QA synthetic raster · Not satellite imagery');
    expect(source.publicationYear, isNull);
    expect(source.sourceUrl, 'mbtiles:///private/qa.mbtiles');
    expect(
      () => LuumSatelliteSource.qa(path: 'https://example.com/a.mbtiles'),
      throwsFormatException,
    );
    expect(
      LuumSatelliteSource(
        path: '/private/satellite.mbtiles',
        publicationYear: 2026,
      ).attribution,
      'Contains modified Copernicus Sentinel data (2026)',
    );
  });
}
