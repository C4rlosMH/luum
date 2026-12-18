import 'dart:convert';
import 'dart:io';

import '../core/config/aura_beh_config.dart';
import '../core/geography/geo_bounds.dart';
import '../core/network/dio_api_client.dart';
import '../core/persistence/catalog/catalog_database.dart' show CatalogDatabase;
import '../core/persistence/connection/sqlite_connection.dart';
import '../core/persistence/private_account/private_account_store.dart';
import '../modules/exploration/application/catalog_reload.dart';
import '../modules/exploration/application/catalog_update_flow.dart';
import '../modules/exploration/data/local/local_catalog_media_locator.dart';
import '../modules/exploration/data/local/editorial_language_store.dart';
import '../modules/exploration/data/repositories/local_catalog_reload.dart';
import '../modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import '../modules/exploration/data/local/published_basemap_store.dart';
import '../modules/exploration/data/remote/basemap_remote_data_source.dart';
import '../modules/exploration/data/repositories/basemap_repository.dart';
import '../modules/exploration/presentation/controllers/basemap_controller.dart';
import '../modules/exploration/presentation/map/luum_map_policy.dart';
import '../modules/exploration/presentation/luum_exploration_preview.dart';
import '../modules/favorites/application/favorites_service.dart';
import '../modules/favorites/data/local/private_favorites_store.dart';
import '../modules/favorites/data/repositories/remote_favorites_repository.dart';
import '../modules/itineraries/application/itinerary_service.dart';
import '../modules/itineraries/application/itinerary_create_dispatcher.dart';
import '../modules/itineraries/application/itinerary_replace_dispatcher.dart';
import '../modules/itineraries/data/local/private_itinerary_replaces.dart';
import '../modules/itineraries/data/local/private_itinerary_recovery.dart';
import '../modules/itineraries/data/repositories/remote_itinerary_replace_repository.dart';
import '../modules/itineraries/data/local/private_itinerary_create_queue.dart';
import '../modules/itineraries/data/local/private_itinerary_create_confirmation.dart';
import '../modules/itineraries/data/repositories/remote_itinerary_create_repository.dart';
import '../modules/itineraries/data/local/private_itinerary_cache.dart';
import '../modules/itineraries/data/local/private_itinerary_drafts.dart';
import '../modules/itineraries/data/repositories/remote_itinerary_repository.dart';
import '../modules/offline/application/catalog_exploration_coordinator.dart';
import '../modules/offline/application/offline_publication_service.dart';
import '../modules/offline/data/local/offline_package_download_service.dart';
import '../modules/offline/data/local/offline_webp_verifier.dart';
import '../modules/offline/data/models/offline_package_metadata.dart';
import '../modules/offline/data/remote/offline_package_binary_data_source.dart';
import '../modules/offline/data/remote/offline_package_remote_data_source.dart';
import '../modules/sync/data/repositories/remote_favorite_sync_repository.dart';
import '../modules/users/application/session_service.dart';
import '../modules/users/data/repositories/remote_auth_repository.dart';
import '../modules/users/domain/repositories/session_store.dart';
import '../modules/users/presentation/controllers/session_controller.dart';

/// Composition root for the local-first pilot. No network on startup.
/// The platform supplies an app-private support directory, not a cache.
Future<LuumExplorationPreview> openLuumApp({
  required Directory support,
  required OfflineScope scope,
  required GeoBounds bounds,
  AuraBehConfig? remoteConfig,
  Directory? qaSeed,
  SessionStore? sessionStore,
}) async {
  if (remoteConfig != null && remoteConfig.baseUri.scheme != 'https') {
    throw const FormatException('La descarga requiere HTTPS.');
  }
  final root = await Directory.fromUri(support.uri.resolve('catalog-v1/'))
      .create(recursive: true);
  final db = CatalogDatabase(
    SqliteConnection.openFile(File.fromUri(root.uri.resolve('catalog.sqlite'))),
  );
  DioApiClient? client;
  try {
    final coordinator = CatalogExplorationCoordinator(db, root: root);
    final language = EditorialLanguageStore(support);
    await language.restore();
    final reloader = LocalCatalogReload(
      coordinator,
      scopeKey: scope.scopeKey,
      sectionId: scope.sectionId,
      editorialLanguage: () => language.language,
    );
    // Explicit pilot budget, not a final product limit.
    final policy = OfflineMediaPolicy(
      maxEncodedBytes: 16 * 1024 * 1024,
      maxPixels: 16 * 1024 * 1024,
    );
    CatalogReload? initial;
    String? error;
    try {
      final status = await coordinator.checkStatus(scope.scopeKey);
      // Debug seed is optional, and never replaces an active local snapshot.
      if (status == null && qaSeed != null) {
        final metadata = OfflinePackageMetadata.fromJson(
          jsonDecode(
            await File.fromUri(qaSeed.uri.resolve('metadata.json'))
                .readAsString(),
          ),
        );
        if (metadata.scopeKey != scope.scopeKey ||
            metadata.systemSlug != scope.systemSlug) {
          throw const FormatException('Alcance QA diferente.');
        }
        await coordinator.install(
          File.fromUri(qaSeed.uri.resolve('catalog.zip')),
          metadata,
          policy: policy,
        );
      }
      initial = await reloader.read(bounds);
    } catch (_) {
      // A damaged catalog is not an empty catalog. Do not delete or replace it.
      error = 'No se pudo verificar el catálogo local. Revisa Configuración.';
    }
    final controller = ExplorationPreviewController(
      initialHome: initial?.home,
      initialViewport: initial?.viewport,
      repository: initial?.repository,
      mapRepository: initial?.mapRepository,
      initialBounds: bounds,
      initialError: error,
      reloader: reloader.read,
      initialEditorialLanguage: language.language,
      initialLanguageNotice: language.notice,
      saveEditorialLanguage: language.save,
      media: LocalCatalogMediaLocator(root),
    );
    final api = remoteConfig == null ? null : DioApiClient(remoteConfig);
    client = api;
    final inventory = api == null ? null : OfflinePackageRemoteDataSource(api);
    final publication = inventory == null
        ? null
        : OfflinePublicationService(
            inventory,
            scope: scope,
            checkLocal: () => coordinator.checkStatus(scope.scopeKey),
          );
    final downloader = api == null
        ? null
        : OfflinePackageDownloadService(
            OfflinePackageBinaryDataSource(api),
            root: root,
          );
    final flow = inventory == null || downloader == null
        ? null
        : CatalogUpdateFlow(
            install: (selected, cancellation, progress) =>
                coordinator.installPublished(
                  selected,
                  inventory: inventory,
                  downloader: downloader,
                  policy: policy,
                  maxDownloadBytes: 64 * 1024 * 1024,
                  cancellation: cancellation,
                  onProgress: progress,
                ),
            reload: (install) {
              if (!controller.canReload) {
                throw StateError('El catálogo está ocupado.');
              }
              return controller.reloadCatalog(beforeReload: install);
            },
            isDisplayed: (selected) =>
                controller.canRead &&
                controller.home?.packageId == selected.id &&
                controller.home?.version == selected.version,
          );
    // The private services already exist; compose them only when HTTPS is
    // configured. Restoration is local, never an automatic HTTP login.
    SessionService? session;
    FavoritesService? favorites;
    ItineraryService? itineraries;
    if (api != null) {
      final accountRoot = await Directory.fromUri(
        support.uri.resolve('private/'),
      ).create(recursive: true);
      final accounts = PrivateAccountStore(accountRoot);
      final privateSession = SessionService(
        RemoteAuthRepository(api),
        store: sessionStore,
      );
      try {
        await privateSession.restore();
      } on SessionStorageFailure {
        // Storage unavailable: public catalog must still open.
        // No cached identity is exposed if the secure read failed.
      }
      session = privateSession;
      final favoriteStore = PrivateFavoritesStore.withAccounts(accounts);
      favorites = FavoritesService(
        privateSession,
        RemoteFavoritesRepository(api),
        favoriteStore,
        edits: favoriteStore,
        sync: RemoteFavoriteSyncRepository(api),
      );
      final itineraryRemote = RemoteItineraryRepository(api);
      final createQueue = PrivateItineraryCreateQueue(accounts);
      final createConfirmation = PrivateItineraryCreateConfirmation(accounts);
      final createDispatcher = ItineraryCreateDispatcher(
        privateSession,
        createQueue,
        RemoteItineraryCreateRepository(api),
        confirmation: createConfirmation,
      );
      final replaceStore = PrivateItineraryReplaces(accounts);
      final replaceDispatcher = ItineraryReplaceDispatcher(
        privateSession,
        replaceStore,
        RemoteItineraryReplaceRepository(api),
      );
      itineraries = ItineraryService(
        privateSession,
        itineraryRemote,
        PrivateItineraryCache(accounts),
        details: itineraryRemote,
        drafts: PrivateItineraryDrafts(accounts),
        createQueue: createQueue,
        createConfirmation: createConfirmation,
        createDispatcher: createDispatcher,
        stationOptions: controller.itineraryStations,
        replaceStore: replaceStore,
        replaceDispatcher: replaceDispatcher,
        recoveryStore: PrivateItineraryRecovery(accounts),
      );
    }
    return LuumExplorationPreview(
      synthetic: false,
      controller: controller,
      session: session == null ? null : SessionController(session),
      loadFavorites: favorites?.load,
      loadFavoriteInventory: favorites?.inventory,
      editFavorite: favorites?.edit,
      syncFavorite: favorites?.synchronize,
      loadPendingFavorites: favorites?.pending,
      dispatchPendingFavorites: favorites?.synchronizePending,
      loadItineraries: itineraries?.load,
      loadItineraryDetail: itineraries?.detail,
      loadItineraryDrafts: itineraries?.listDrafts,
      saveItineraryDraft: itineraries?.saveDraft,
      loadCreationStatus: itineraries?.creationStatus,
      prepareCreation: itineraries?.prepareCreation,
      sendCreation: itineraries?.sendCreation,
      recoverItinerary: itineraries?.recoverItinerary,
      loadRecovery: itineraries?.recoveryReference,
      replacement: itineraries == null
          ? null
          : (
              load: itineraries.replacementStatus,
              prepare: itineraries.prepareReplacement,
              send: itineraries.sendReplacement,
            ),
      loadOfflineStatus: () => coordinator.checkStatus(scope.scopeKey),
      loadOfflinePublication: publication?.read,
      loadOfflineOffer: publication?.readOffer,
      installOfflineOffer: flow?.apply,
      basemap: scope.systemSlug == 'tren-maya'
          ? BasemapController(
              BasemapRepository(
                PublishedBasemapStore(support),
                api == null ? null : BasemapRemoteDataSource(api),
              ),
              onInstalled: () => controller.selectMapMode(LuumMapMode.online),
            )
          : null,
      onClose: () async {
        session?.close();
        try {
          await favorites?.drained;
          await itineraries?.drained;
          await coordinator.drained;
          await db.close();
        } finally {
          api?.close();
        }
      },
    );
  } catch (_) {
    client?.close();
    await db.close();
    rethrow;
  }
}
