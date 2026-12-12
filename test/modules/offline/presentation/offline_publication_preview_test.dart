import 'dart:async';
import 'dart:convert';

import 'package:luum/modules/exploration/application/catalog_update_flow.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';
import 'package:luum/modules/offline/data/local/offline_package_download_service.dart';

import '../../../../tool/fixtures/catalog_update_fixture.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/offline/domain/entities/offline_publication.dart';
import 'package:luum/modules/offline/presentation/controllers/offline_publication_controller.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';

import '../../../../tool/fixtures/demo_auth_repository.dart';

const _empty = OfflinePublication(
  package: null,
  relation: OfflinePublicationRelation.notPublished,
  otherScopeCount: 0,
);

void main() {
  test('permite primera instalación desde oferta explícita', () async {
    final fixture = jsonDecode(catalogUpdateFixture) as Map<String, dynamic>;
    final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
    final value = OfflinePublication(
      package: PublishedPackageSummary(
        version: metadata.version,
        bytes: metadata.bytes,
        publishedAt: metadata.publishedAt,
      ),
      relation: OfflinePublicationRelation.noActiveCatalog,
      otherScopeCount: 0,
    );
    var calls = 0;
    final c = OfflinePublicationController(
      () async => value,
      loadOffer: () async => (publication: value, selected: metadata),
      installOffer: (selected, cancellation, progress) async {
        calls++;
        expect(selected, same(metadata));
        return CatalogUpdateOutcome.refreshed;
      },
    );
    addTearDown(c.dispose);
    await c.refresh();
    expect(c.canInstall, isTrue);
    await c.install();
    expect(calls, 1);
    expect(c.canInstall, isFalse);
  });

  test('controlador descarta estado obsoleto y permite reintento', () async {
    var calls = 0;
    final controller = OfflinePublicationController(() async {
      if (++calls == 2) {
        throw const ApiFailure.connection();
      }
      return _empty;
    });
    addTearDown(controller.dispose);
    await controller.refresh();
    expect(controller.value, same(_empty));
    await controller.refresh();
    expect(controller.value, isNull);
    expect(controller.error, contains('contenido local'));
    await controller.refresh();
    expect(controller.value, same(_empty));
    expect(controller.error, isNull);
  });
  test('ignora consulta duplicada y respuesta tras cierre', () async {
    final pending = Completer<OfflinePublication>();
    var calls = 0;
    final controller = OfflinePublicationController(() {
      calls++;
      return pending.future;
    });
    final first = controller.refresh();
    await controller.refresh();
    expect(calls, 1);
    controller.dispose();
    pending.complete(_empty);
    await first;
    expect(controller.value, isNull);
  });
  testWidgets('visitante consulta publicación desde ajustes', (tester) async {
    final session = SessionController(SessionService(DemoAuthRepository()));
    await tester.pumpWidget(
      LuumExplorationPreview(
        controller: ExplorationPreviewController(),
        session: session,
        loadOfflinePublication: () async => _empty,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('header-settings')));
    await tester.pumpAndSettle();
    final action = find.text('Consultar publicación');
    await tester.ensureVisible(action);
    expect(action.hitTestable(), findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(
      find.text('No hay paquete publicado para este alcance.'),
      findsOneWidget,
    );
    expect(session.profile, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('instalación usa oferta exacta, excluye duplicados y retira oferta al terminar', () async {
    final fixture = jsonDecode(catalogUpdateFixture) as Map<String, dynamic>;
    final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
    final value = OfflinePublication(
      package: PublishedPackageSummary(
        version: metadata.version,
        bytes: metadata.bytes,
        publishedAt: metadata.publishedAt,
      ),
      relation: OfflinePublicationRelation.newerVersion,
      otherScopeCount: 0,
    );
    final pending = Completer<CatalogUpdateOutcome>();
    var calls = 0;
    final c = OfflinePublicationController(
      () async => value,
      loadOffer: () async => (publication: value, selected: metadata),
      installOffer: (selected, cancellation, progress) {
        calls++;
        expect(selected, same(metadata));
        progress(OfflineDownloadProgress(0, selected.bytes));
        return pending.future;
      },
    );
    addTearDown(c.dispose);
    await c.refresh();
    expect(c.canInstall, isTrue);
    final first = c.install();
    expect(c.installing, isTrue);
    expect(c.canCancel, isTrue);
    await c.install();
    await c.refresh();
    expect(calls, 1);
    pending.complete(CatalogUpdateOutcome.refreshed);
    await first;
    expect(c.canInstall, isFalse);
    expect(c.notice, contains('recargada'));
  });

  test(
    'cancelación se propaga y requiere consultar nuevamente la oferta',
    () async {
      final fixture = jsonDecode(catalogUpdateFixture) as Map<String, dynamic>;
      final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
      final value = OfflinePublication(
        package: PublishedPackageSummary(
          version: metadata.version,
          bytes: metadata.bytes,
          publishedAt: metadata.publishedAt,
        ),
        relation: OfflinePublicationRelation.newerVersion,
        otherScopeCount: 0,
      );
      final pending = Completer<CatalogUpdateOutcome>();
      final c = OfflinePublicationController(
        () async => value,
        loadOffer: () async => (publication: value, selected: metadata),
        installOffer: (_, cancellation, progress) {
          cancellation.listen(
            () => pending.completeError(const ApiFailure.cancelled()),
          );
          return pending.future;
        },
      );
      addTearDown(c.dispose);
      await c.refresh();
      final operation = c.install();
      c.cancel();
      await operation;
      expect(c.error, contains('cancelada'));
      expect(c.canInstall, isFalse);
      expect(c.installing, isFalse);
    },
  );

  testWidgets('consulta pendiente y resultado sobreviven al salir de ajustes', (
    tester,
  ) async {
    final pending = Completer<OfflinePublication>();
    var calls = 0;
    final session = SessionController(SessionService(DemoAuthRepository()));
    await tester.pumpWidget(
      LuumExplorationPreview(
        controller: ExplorationPreviewController(),
        session: session,
        loadOfflinePublication: () {
          calls++;
          return pending.future;
        },
      ),
    );
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('header-settings')));
    await _tapVisible(tester, find.text('Consultar publicación'));
    expect(find.text('Consultando publicación…'), findsOneWidget);
    await _tapVisible(tester, find.text('Volver a explorar'));
    await _tapVisible(tester, find.byKey(const ValueKey('header-settings')));
    expect(find.text('Consultando publicación…'), findsOneWidget);
    expect(calls, 1);
    pending.complete(_empty);
    await tester.pumpAndSettle();
    expect(
      find.text('No hay paquete publicado para este alcance.'),
      findsOneWidget,
    );
    await _tapVisible(tester, find.text('Volver a explorar'));
    await _tapVisible(tester, find.byKey(const ValueKey('header-settings')));
    expect(
      find.text('No hay paquete publicado para este alcance.'),
      findsOneWidget,
    );
    expect(calls, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final cancel in [true, false]) {
    testWidgets(
      cancel
          ? 'descarga conserva progreso y permite cancelar al volver a ajustes'
          : 'descarga finaliza fuera de ajustes y conserva resultado al regresar',
      (tester) async {
        final fixture =
            jsonDecode(catalogUpdateFixture) as Map<String, dynamic>;
        final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
        final value = OfflinePublication(
          package: PublishedPackageSummary(
            version: metadata.version,
            bytes: metadata.bytes,
            publishedAt: metadata.publishedAt,
          ),
          relation: OfflinePublicationRelation.newerVersion,
          otherScopeCount: 0,
        );
        final pending = Completer<CatalogUpdateOutcome>();
        var calls = 0;
        await tester.pumpWidget(
          LuumExplorationPreview(
            controller: ExplorationPreviewController(
              reloader: (_) async => null,
            ),
            session: SessionController(SessionService(DemoAuthRepository())),
            loadOfflinePublication: () async => value,
            loadOfflineOffer: () async =>
                (publication: value, selected: metadata),
            installOfflineOffer: (_, cancellation, progress) {
              calls++;
              cancellation.listen(
                () => pending.completeError(const ApiFailure.cancelled()),
              );
              progress(OfflineDownloadProgress(1, metadata.bytes));
              return pending.future;
            },
          ),
        );
        await tester.pumpAndSettle();
        await _tapVisible(
          tester,
          find.byKey(const ValueKey('header-settings')),
        );
        await _tapVisible(tester, find.text('Consultar publicación'));
        await _tapVisible(
          tester,
          find.text('Descargar e instalar actualización'),
        );
        final progress = find.text('Descarga: 1 / ${metadata.bytes} bytes');
        expect(progress, findsOneWidget);
        await _tapVisible(tester, find.text('Volver a explorar'));
        if (!cancel) {
          pending.complete(CatalogUpdateOutcome.refreshed);
          await tester.pumpAndSettle();
        }
        await _tapVisible(
          tester,
          find.byKey(const ValueKey('header-settings')),
        );
        expect(find.text('Descargar e instalar actualización'), findsNothing);
        if (cancel) {
          expect(progress, findsOneWidget);
          await _tapVisible(tester, find.text('Cancelar descarga'));
          expect(
            find.text('Descarga cancelada. Consulta de nuevo la publicación.'),
            findsOneWidget,
          );
        } else {
          expect(progress, findsNothing);
          expect(
            find.text('Contenido instalado y exploración recargada.'),
            findsOneWidget,
          );
        }
        expect(calls, 1);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'cierre de la raíz espera la consulta pendiente antes de cerrar almacén',
    (tester) async {
      final pending = Completer<OfflinePublication>();
      var closed = false;
      await tester.pumpWidget(
        LuumExplorationPreview(
          controller: ExplorationPreviewController(),
          session: SessionController(SessionService(DemoAuthRepository())),
          loadOfflinePublication: () => pending.future,
          onClose: () async {
            closed = true;
          },
        ),
      );
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(const ValueKey('header-settings')));
      await _tapVisible(tester, find.text('Consultar publicación'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(closed, isFalse);
      pending.complete(_empty);
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
