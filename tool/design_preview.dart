// Synthetic demo; never opens the production catalog.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:luum/core/geography/geo_bounds.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart'
    show CatalogDatabase;
import 'package:luum/core/persistence/connection/sqlite_connection.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_browse_repository.dart';
import 'package:luum/modules/exploration/data/local/local_catalog_media_locator.dart';
import 'package:luum/modules/exploration/data/repositories/local_catalog_map_repository.dart';
import 'package:luum/modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'package:luum/modules/exploration/presentation/luum_exploration_preview.dart';
import 'package:luum/modules/offline/application/catalog_exploration_coordinator.dart';
import 'package:luum/modules/offline/data/local/offline_webp_verifier.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/favorites/application/favorites_service.dart';
import 'package:luum/modules/favorites/data/local/private_favorites_store.dart';
import 'package:luum/modules/users/presentation/controllers/session_controller.dart';

import 'fixtures/catalog_preview_fixture.dart';
import 'fixtures/demo_auth_repository.dart';
import 'fixtures/demo_favorites_repository.dart';
import 'fixtures/demo_itinerary_repository.dart';

import 'package:luum/core/persistence/private_account/private_account_store.dart';
import 'package:luum/modules/itineraries/application/itinerary_service.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_cache.dart';
import 'package:luum/modules/itineraries/data/local/private_itinerary_drafts.dart';

SessionController _demoSession() =>
    SessionController(SessionService(DemoAuthRepository()));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Directory? root;
  CatalogDatabase? database;
  Future<void> close() async {
    await database?.close();
    await root?.delete(recursive: true);
  }

  try {
    final fixture = jsonDecode(catalogPreviewFixture) as Map<String, dynamic>;
    final metadata = OfflinePackageMetadata.fromJson(fixture['metadata']);
    final work = await Directory.systemTemp.createTemp('luum-ui-demo-');
    root = work;
    final db = CatalogDatabase(
      SqliteConnection.openFile(
        File.fromUri(work.uri.resolve('catalog.sqlite')),
      ),
    );
    database = db;
    final coordinator = CatalogExplorationCoordinator(db, root: work);
    final zip = File.fromUri(work.uri.resolve('demo.zip'));
    await zip.writeAsBytes(base64Decode(fixture['archive'] as String));
    await coordinator.install(
      zip,
      metadata,
      policy: OfflineMediaPolicy(
        maxEncodedBytes: 1024 * 1024,
        maxPixels: 100000,
      ),
    );
    final home = await coordinator.home(
      metadata.scopeKey,
      expectedPackageId: metadata.id,
    );
    final sectionId = metadata.sectionId;
    final bounds = GeoBounds(west: -91, south: 16, east: -89, north: 18);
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
      media: LocalCatalogMediaLocator(work),
      repository: LocalCatalogBrowseRepository(
        coordinator,
        scopeKey: metadata.scopeKey,
        packageId: metadata.id,
      ),
      initialBounds: bounds,
      mapRepository: sectionId == null
          ? null
          : LocalCatalogMapRepository(
              coordinator,
              scopeKey: metadata.scopeKey,
              packageId: metadata.id,
              sectionId: sectionId,
            ),
    );
    final accountRoot = await Directory.fromUri(work.uri.resolve('private/'))
        .create();
    final session = SessionService(DemoAuthRepository());
    final accounts = PrivateAccountStore(accountRoot);
    final privateStore = PrivateFavoritesStore.withAccounts(accounts);
    final demoItineraries = DemoItineraryRepository();
    final itineraries = ItineraryService(
      session,
      demoItineraries,
      PrivateItineraryCache(accounts),
      details: demoItineraries,
      drafts: PrivateItineraryDrafts(accounts),
    );
    final demoFavorites = DemoFavoritesRepository();
    final favorites = FavoritesService(
      session,
      demoFavorites,
      privateStore,
      edits: privateStore,
      sync: demoFavorites,
    );
    runApp(
      LuumExplorationPreview(
        controller: controller,
        onClose: () async {
          await favorites.drained;
          await itineraries.drained;
          await close();
        },
        session: SessionController(session),
        loadFavorites: favorites.load,
        loadFavoriteInventory: favorites.inventory,
        editFavorite: favorites.edit,
        syncFavorite: favorites.synchronize,
        loadPendingFavorites: favorites.pending,
        dispatchPendingFavorites: favorites.synchronizePending,
        loadItineraries: itineraries.load,
        loadItineraryDetail: itineraries.detail,
        loadItineraryDrafts: itineraries.listDrafts,
        saveItineraryDraft: itineraries.saveDraft,
      ),
    );
  } catch (error) {
    try {
      await close();
    } catch (cleanup) {
      debugPrint('Limpieza de demo: ${cleanup.runtimeType}');
    }
    runApp(
      LuumExplorationPreview(
        controller: ExplorationPreviewController(
          initialError:
              'No se pudo preparar la vista de prueba: ${error.runtimeType}',
        ),
        session: _demoSession(),
      ),
    );
  }
}
