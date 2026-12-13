import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/app/app.dart';
import 'package:luum/core/config/aura_beh_config.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixtures = jsonDecode(
    File('test/fixtures/offline_install_cases.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final fixture = fixtures['v1'] as Map<String, dynamic>;
  final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
  final scope = OfflineCatalogScope(
    systemId: metadata.systemId,
    systemSlug: metadata.systemSlug,
    sectionId: metadata.sectionId,
  );
  final bounds = GeoBounds(west: -180, south: -90, east: 180, north: 90);
  late Directory support;
  setUp(() async {
    support = await Directory.systemTemp.createTemp('luum-app-test-');
  });
  tearDown(() async {
    await support.delete(recursive: true);
  });
  Future<Directory> seed({bool damaged = false}) async {
    final dir = await Directory.fromUri(support.uri.resolve('qa-real-test/'))
        .create();
    await File.fromUri(dir.uri.resolve('metadata.json')).writeAsString(
      jsonEncode(fixture['metadata']),
    );
    await File.fromUri(dir.uri.resolve('catalog.zip')).writeAsBytes(
      damaged ? [1, 2, 3] : base64Decode(fixture['archive'] as String),
    );
    return dir;
  }

  Future<void> close(LuumExplorationPreview app) async {
    app.controller.dispose();
    app.session?.dispose();
    await app.controller.drained;
    await app.onClose!();
  }

  test('arranque sin instalación ni red no inventa datos', () async {
    final app = await openLuumApp(support: support, scope: scope, bounds: bounds);
    try {
      expect(app.controller.error, isNull);
      expect(app.controller.home, isNull);
      expect(app.loadOfflinePublication, isNull);
      expect(app.session, isNull);
      expect(app.loadItineraries, isNull);
      expect(app.editFavorite, isNull);
      expect(await app.loadOfflineStatus!(), isNull);
    } finally {
      await close(app);
    }
  });

  test('reabre el catálogo y el medio persistente sin semilla ni red', () async {
    final input = await seed();
    final first = await openLuumApp(
      support: support, scope: scope, bounds: bounds, qaSeed: input,
    );
    try {
      expect(first.controller.error, isNull);
      expect(first.controller.home?.packageId, metadata.id);
      expect((await first.loadOfflineStatus!())?.placeCount, 1);
    } finally {
      await close(first);
    }
    await input.delete(recursive: true);
    final reopened = await openLuumApp(
      support: support, scope: scope, bounds: bounds,
      // No network call is necessary even with an unavailable remote.
      remoteConfig: AuraBehConfig.fromUrl('https://example.invalid'),
    );
    try {
      expect(reopened.controller.error, isNull);
      expect(reopened.controller.home?.packageId, metadata.id);
      final image = reopened.controller.home!.places.single.cover!;
      expect(await File.fromUri(image.uri).exists(), isTrue);
      reopened.controller.openPlace(reopened.controller.home!.places.single.id);
      await reopened.controller.drained;
      expect(reopened.controller.detail?.id, reopened.controller.home!.places.single.id);
    } finally {
      await close(reopened);
    }
  });

  test('composición HTTPS conecta servicios privados sin login automático', () async {
    final app = await openLuumApp(
      support: support, scope: scope, bounds: bounds,
      remoteConfig: AuraBehConfig.fromUrl('https://example.invalid'),
    );
    try {
      expect(app.session, isNotNull);
      expect(app.session!.profile, isNull);
      expect(app.loadFavorites, isNotNull);
      expect(app.loadFavoriteInventory, isNotNull);
      expect(app.editFavorite, isNotNull);
      expect(app.syncFavorite, isNotNull);
      expect(app.loadPendingFavorites, isNotNull);
      expect(app.dispatchPendingFavorites, isNotNull);
      expect(app.loadItineraries, isNotNull);
      expect(app.loadItineraryDetail, isNotNull);
      expect(app.saveItineraryDraft, isNotNull);
      await expectLater(app.loadItineraryDrafts!(), throwsA(isA<ApiFailure>()));
      await expectLater(app.loadFavorites!(refresh: false), throwsA(isA<ApiFailure>()));
      expect(await app.loadOfflineStatus!(), isNull);
    } finally {
      await close(app);
    }
  });

  test('una semilla dañada no activa el catálogo', () async {
    final app = await openLuumApp(
      support: support, scope: scope, bounds: bounds, qaSeed: await seed(damaged: true),
    );
    try {
      expect(app.controller.error, isNotNull);
      expect(app.controller.home, isNull);
      expect(await app.loadOfflineStatus!(), isNull);
    } finally {
      await close(app);
    }
  });

  test('el transporte de paquetes rechaza HTTP', () async {
    await expectLater(
      openLuumApp(
        support: support, scope: scope, bounds: bounds,
        remoteConfig: AuraBehConfig.fromUrl('http://127.0.0.1:4000'),
      ),
      throwsFormatException,
    );
  });

  testWidgets('ajustes públicos accesibles sin cuenta', (tester) async {
    await tester.pumpWidget(LuumExplorationPreview(
      synthetic: false,
      controller: ExplorationPreviewController(reloader: (_) async => null),
      loadOfflineStatus: () async => null,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('header-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Configuración'), findsOneWidget);
    final check = find.text('Comprobar contenido');
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.text('No hay catálogo activo para este territorio.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
