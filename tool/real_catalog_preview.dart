// QA only: imports a published archive fetched from the local Aura beh API.
// No demo repositories, no login, no production storage, no network fallback.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart'
    show CatalogDatabase;
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/exploration/data/local/local_catalog_media_locator.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_browse_repository.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_map_repository.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_reload.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const importPath = String.fromEnvironment('LUUM_REAL_IMPORT_DIR');
  Directory? root;
  CatalogDatabase? database;
  Future<void> close() async {
    await database?.close();
    await root?.delete(recursive: true);
  }

  try {
    if (importPath.isEmpty) {
      throw StateError('Falta LUUM_REAL_IMPORT_DIR');
    }
    final input = Directory(importPath);
    final metadata = OfflinePackageMetadata.fromJson(
      jsonDecode(
        await File.fromUri(input.uri.resolve('metadata.json')).readAsString(),
      ),
    );
    if (metadata.systemSlug != 'tren-maya') {
      throw StateError('Alcance QA inesperado');
    }
    final archive = File.fromUri(input.uri.resolve('catalog.zip'));
    final work = await Directory.systemTemp.createTemp('luum-real-qa-');
    root = work;
    final db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(work.uri.resolve('catalog.sqlite')),
      ),
    );
    database = db;
    final coordinator = CatalogExplorationCoordinator(db, root: work);
    // QA budget, not a production default. All existing strict checks remain.
    await coordinator.install(
      archive,
      metadata,
      policy: OfflineMediaPolicy(
        maxEncodedBytes: 16 * 1024 * 1024,
        maxPixels: 16 * 1024 * 1024,
      ),
    );
    final status = await coordinator.checkStatus(metadata.scopeKey);
    final home = await coordinator.home(
      metadata.scopeKey,
      expectedPackageId: metadata.id,
    );
    if (status == null || home == null || status.packageId != metadata.id) {
      throw StateError('No se pudo abrir la instantánea real');
    }
    debugPrint(
      'AURA_BEH_QA paquete=${metadata.id} version=${metadata.version} '
      'lugares=${status.placeCount} estaciones=${status.stationCount} multimedia=${status.mediaCount}',
    );
    for (final place in home.places.places.take(5)) {
      debugPrint('AURA_BEH_QA lugar=${place.id} nombre=${place.name}');
    }
    if (home.places.places.isEmpty) {
      throw StateError('El paquete publicado no contiene lugares culturales');
    }
    final sectionId = metadata.sectionId;
    // Initial regional QA window, only used when a section is selected.
    final bounds = GeoBounds(west: -94, south: 14, east: -85, north: 23);
    final viewport = sectionId == null
        ? null
        : await coordinator.viewport(
            metadata.scopeKey,
            sectionId: sectionId,
            bounds: bounds,
            expectedPackageId: metadata.id,
          );
    final controller = ExplorationPreviewController(
      initialHome: home,
      initialViewport: viewport,
      initialBounds: bounds,
      media: LocalCatalogMediaLocator(work),
      reloader: LocalCatalogReload(
        coordinator,
        scopeKey: metadata.scopeKey,
        sectionId: sectionId,
      ).read,
      repository: LocalCatalogBrowseRepository(
        coordinator,
        scopeKey: metadata.scopeKey,
        packageId: metadata.id,
      ),
      mapRepository: sectionId == null
          ? null
          : LocalCatalogMapRepository(
              coordinator,
              scopeKey: metadata.scopeKey,
              packageId: metadata.id,
              sectionId: sectionId,
            ),
    );
    runApp(
      LuumExplorationPreview(
        synthetic: false,
        controller: controller,
        onClose: () async {
          await coordinator.drained;
          await close();
        },
      ),
    );
  } catch (error, stack) {
    debugPrint('AURA_BEH_QA ERROR: $error');
    debugPrintStack(stackTrace: stack);
    try {
      await close();
    } catch (cleanup) {
      debugPrint('AURA_BEH_QA limpieza: $cleanup');
    }
    runApp(
      LuumExplorationPreview(
        synthetic: false,
        controller: ExplorationPreviewController(
          initialError: 'Catálogo real no disponible: $error',
        ),
      ),
    );
  }
}
