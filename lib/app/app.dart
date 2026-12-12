import 'dart:convert';
import 'dart:io';

import '../core/config/aura_beh_config.dart';
import '../core/geography/geo_bounds.dart';
import '../core/network/dio_api_client.dart';
import '../core/persistence/catalog/catalog_database.dart' show CatalogDatabase;
import '../core/persistence/connection/sqlite_connection.dart';
import '../modules/exploration/application/catalog_reload.dart';
import '../modules/exploration/application/catalog_update_flow.dart';
import '../modules/exploration/data/local/local_catalog_media_locator.dart';
import '../modules/exploration/data/repositories/local_catalog_reload.dart';
import '../modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import '../modules/exploration/data/local/published_basemap_store.dart';
import '../modules/exploration/data/remote/basemap_remote_data_source.dart';
import '../modules/exploration/data/repositories/basemap_repository.dart';
import '../modules/exploration/presentation/controllers/basemap_controller.dart';
import '../modules/exploration/presentation/map/luum_map_policy.dart';
import '../modules/exploration/presentation/luum_exploration_preview.dart';
import '../modules/offline/application/catalog_exploration_coordinator.dart';
import '../modules/offline/application/offline_publication_service.dart';
import '../modules/offline/data/local/offline_package_download_service.dart';
import '../modules/offline/data/local/offline_webp_verifier.dart';
import '../modules/offline/data/models/offline_package_metadata.dart';
import '../modules/offline/data/remote/offline_package_binary_data_source.dart';
import '../modules/offline/data/remote/offline_package_remote_data_source.dart';

/// Composition root for the local-first pilot. No network on startup.
/// The platform supplies an app-private support directory, not a cache.
Future<LuumExplorationPreview> openLuumApp({
  required Directory support,
  required OfflineScope scope,
  required GeoBounds bounds,
  AuraBehConfig? remoteConfig,
  Directory? qaSeed,
}) async {
  if (remoteConfig != null && remoteConfig.baseUri.scheme != 'https') {
    throw const FormatException('La descarga requiere HTTPS.');
  }
  final root = await Directory.fromUri(support.uri.resolve('catalog-v1/'))
      .create(recursive: true);
  final db = CatalogDatabase(SqliteConnection.openFile(
    File.fromUri(root.uri.resolve('catalog.sqlite')),
  ));
  DioApiClient? client;
  try {
    final coordinator = CatalogExplorationCoordinator(db, root: root);
    final reloader = LocalCatalogReload(
      coordinator,
      scopeKey: scope.scopeKey,
      sectionId: scope.sectionId,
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
        final metadata = OfflinePackageMetadata.fromJson(jsonDecode(
          await File.fromUri(qaSeed.uri.resolve('metadata.json')).readAsString(),
        ));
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
    return LuumExplorationPreview(
      synthetic: false,
      controller: controller,
      loadOfflineStatus: () => coordinator.checkStatus(scope.scopeKey),
      loadOfflinePublication: publication?.read,
      loadOfflineOffer: publication?.readOffer,
      installOfflineOffer: flow?.apply,
      basemap: scope.systemSlug == 'tren-maya' ? BasemapController(
        BasemapRepository(PublishedBasemapStore(support),
          api == null ? null : BasemapRemoteDataSource(api)),
        onInstalled: () => controller.selectMapMode(LuumMapMode.online),
      ) : null,
      onClose: () async {
        try {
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
