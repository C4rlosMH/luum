import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/app/app.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/modules/exploration/data/local/editorial_language_store.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('luum-language-');
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('preferencia local valida, persiste y admite reemplazo', () async {
    final store = EditorialLanguageStore(root);
    await store.restore();
    expect(store.language, 'es');
    await store.save('en');
    final reopened = EditorialLanguageStore(root);
    await reopened.restore();
    expect(reopened.language, 'en');
    await expectLater(reopened.save('fr'), throwsArgumentError);
    expect(reopened.language, 'en');
    await reopened.save('es');
    final finalStore = EditorialLanguageStore(root);
    await finalStore.restore();
    expect(finalStore.language, 'es');
  });

  test('preferencia dañada se notifica y se puede reparar', () async {
    final file = File.fromUri(root.uri.resolve('editorial-language-v1.txt'));
    await file.writeAsString('zz');
    final store = EditorialLanguageStore(root);
    await store.restore();
    expect(store.language, 'es');
    expect(store.notice, isNotNull);
    await store.save('es');
    expect(store.notice, isNull);
    expect(await file.readAsString(), 'es');
  });

  test('fallo de guardado conserva idioma confirmado', () async {
    final c = ExplorationPreviewController(
      saveEditorialLanguage: (_) async => throw StateError('test'),
    );
    addTearDown(c.dispose);
    await c.selectEditorialLanguage('en');
    expect(c.editorialLanguage, 'es');
    expect(c.languageBusy, isFalse);
    expect(c.languageNotice, isNotNull);
  });

  test(
    'composición aplica el idioma a las fichas offline y lo restaura',
    () async {
      final fixtures = jsonDecode(
        File('test/fixtures/offline_editorial_cases.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final fixture = fixtures['editorial'] as Map<String, dynamic>;
      final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
      final scope = OfflineCatalogScope(
        systemId: metadata.systemId,
        systemSlug: metadata.systemSlug,
        sectionId: metadata.sectionId,
      );
      final bounds = GeoBounds(west: -180, south: -90, east: 180, north: 90);
      final seed = await root.createTemp('seed-');
      await File.fromUri(seed.uri.resolve('metadata.json'))
          .writeAsString(jsonEncode(fixture['metadata']));
      await File.fromUri(seed.uri.resolve('catalog.zip'))
          .writeAsBytes(base64Decode(fixture['archive'] as String));
      Future<void> close(LuumExplorationPreview app) async {
        app.controller.dispose();
        await app.controller.drained;
        await app.onClose!();
      }

      final first = await openLuumApp(
        support: root,
        scope: scope,
        bounds: bounds,
        qaSeed: seed,
      );
      late String poi;
      try {
        final c = first.controller;
        poi = c.home!.places.single.id;
        c.openPlace(poi);
        await c.drained;
        expect(c.detail!.translationLanguage, 'es');
        expect(c.detail!.description, 'Descripción sintética aprobada.');
        await c.selectEditorialLanguage('en');
        expect(c.detail, isNull);
        c.openPlace(poi);
        await c.drained;
        expect(c.detail!.id, poi);
        expect(c.detail!.description, isNull);
      } finally {
        await close(first);
      }
      final reopened = await openLuumApp(
        support: root,
        scope: scope,
        bounds: bounds,
      );
      try {
        final c = reopened.controller;
        expect(c.editorialLanguage, 'en');
        c.openPlace(poi);
        await c.drained;
        expect(c.detail!.description, isNull);
        await c.selectEditorialLanguage('es');
        c.openPlace(poi);
        await c.drained;
        expect(c.detail!.translationLanguage, 'es');
      } finally {
        await close(reopened);
      }
    },
  );
}
