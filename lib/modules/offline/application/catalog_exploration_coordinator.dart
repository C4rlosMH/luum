import 'dart:async';
import 'dart:io';

import '../../../core/geography/geo_bounds.dart';
import '../../../core/network/binary_cancellation.dart';
import '../../../core/persistence/catalog/catalog_database.dart';
import '../data/local/active_catalog_reader.dart';
import '../data/local/offline_catalog_status_reader.dart';
import '../domain/entities/offline_catalog_status.dart';
import '../data/local/offline_catalog_installer.dart';
import '../data/local/offline_package_download_service.dart';
import '../data/local/offline_webp_verifier.dart';
import '../data/models/offline_package_metadata.dart';
import '../data/remote/offline_package_remote_data_source.dart';

/// Bounded page for presentation, tied to one verified active snapshot.
typedef CatalogHome = ({
  ActivePlacesPage places,
  ActiveCatalogPage<ActiveCategory> categories,
  ActiveCatalogPage<ActiveMunicipality> municipalities,
});

/// Two bounded point layers and the full published section from one snapshot.
typedef CatalogViewport = ({
  ActivePlacesPage places,
  ActiveCatalogPage<ActiveStation> stations,
  ActiveCatalogPage<ActiveSectionGeometry> section,
});

typedef CatalogDetail = ({
  String packageId,
  String version,
  ActivePlaceDetail place,
  ActiveCatalogPage<ActiveSource> sources,
  ActiveCatalogPage<ActiveDistance> distances,
  ActiveCatalogPage<ActiveImageVariant> images,
});

final class CatalogAccessBusy implements Exception {
  const CatalogAccessBusy();
}

/// Remote selection no longer matches the explicitly selected publication.
final class PublishedPackageChanged implements Exception {
  const PublishedPackageChanged();
}

/// Success (including idempotent installation) with optional temp cleanup error.
/// A non-null cleanupError does not invalidate the active snapshot.
typedef PublishedInstallResult = ({bool activated, Object? cleanupError});

/// One instance per private catalog store. All callers must use this instance
/// (including writes); the owner is responsible for closing the database.
/// This is not an interprocess lock. Local verification is not remote validity.
final class CatalogExplorationCoordinator {
  final OfflineCatalogInstaller _installer;
  final ActiveCatalogReader _reader;
  bool _busy = false;
  Completer<void>? _activeOperation;
  final OfflineCatalogStatusReader _statusReader;

  /// Wait for the current exclusive operation before closing the store.
  Future<void> get drained => _activeOperation?.future ?? Future<void>.value();

  CatalogExplorationCoordinator(CatalogDatabase db, {required Directory root})
    : _installer = OfflineCatalogInstaller(db, root: root),
      _reader = ActiveCatalogReader(db),
      _statusReader = OfflineCatalogStatusReader(db);

  Future<T> _exclusive<T>(Future<T> Function() action) async {
    if (_busy) {
      throw const CatalogAccessBusy();
    }
    _busy = true;
    final completion = Completer<void>();
    _activeOperation = completion;
    try {
      return await action();
    } finally {
      _busy = false;
      _activeOperation = null;
      completion.complete();
    }
  }

  /// Read one scope, explicitly checking local references and media first.
  /// A null result means no active head; corruption is an error, not absence.
  Future<OfflineCatalogStatus?> checkStatus(String scopeKey) =>
      _exclusive(() async {
        if (!await _installer.checkActive(scopeKey)) {
          return null;
        }
        return _statusReader.readChecked(scopeKey);
      });

  Future<bool> install(
    File zip,
    OfflinePackageMetadata metadata, {
    required OfflineMediaPolicy policy,
  }) => _exclusive(() => _installer.install(zip, metadata, policy: policy));

  /// Refresh one explicitly selected package. Inventory is checked both before
  /// and after downloading. Cancellation is honored until installation starts;
  /// it cannot interrupt the atomic installation phase. The caller supplies
  /// a private download service and an explicit per-transfer compressed limit.
  /// No automatic retries, removals or production defaults.
  Future<PublishedInstallResult> installPublished(
    OfflinePackageMetadata selected, {
    required OfflinePackageRemoteDataSource inventory,
    required OfflinePackageDownloadService downloader,
    required OfflineMediaPolicy policy,
    required int maxDownloadBytes,
    BinaryCancellation? cancellation,
    void Function(OfflineDownloadProgress)? onProgress,
  }) => _exclusive(() async {
    if (maxDownloadBytes < 1 ||
        maxDownloadBytes > OfflinePackageMetadata.maxZipBytes) {
      throw ArgumentError.value(maxDownloadBytes, 'maxDownloadBytes');
    }
    if (selected.bytes > maxDownloadBytes) {
      throw const OfflineInstallFailure('downloadBudget');
    }
    Future<void> confirmPublication() async {
      cancellation?.throwIfCancelled();
      final packages = await inventory.listPublishedPackages(
        selected.systemSlug,
      );
      cancellation?.throwIfCancelled();
      if (!packages.any((item) => _samePublication(item, selected))) {
        throw const PublishedPackageChanged();
      }
    }

    await confirmPublication();
    final downloaded = await downloader.download(
      selected,
      cancellation: cancellation,
      onProgress: onProgress,
    );
    bool activated;
    try {
      await confirmPublication();
      cancellation?.throwIfCancelled();
      activated = await _installer.install(
        downloaded.file,
        selected,
        policy: policy,
      );
    } catch (error, stack) {
      try {
        await downloaded.discard();
      } catch (cleanup) {
        Error.throwWithStackTrace(
          OfflineDownloadCleanupFailure(error, cleanup),
          stack,
        );
      }
      rethrow;
    }
    try {
      await downloaded.discard();
      return (activated: activated, cleanupError: null);
    } catch (cleanup) {
      return (activated: activated, cleanupError: cleanup);
    }
  });

  static bool _samePublication(
    OfflinePackageMetadata a,
    OfflinePackageMetadata b,
  ) =>
      a.id == b.id &&
      a.scopeKey == b.scopeKey &&
      a.systemSlug == b.systemSlug &&
      a.version == b.version &&
      a.schemaVersion == b.schemaVersion &&
      a.sha256 == b.sha256 &&
      a.bytes == b.bytes &&
      a.publishedAt == b.publishedAt;

  Future<void> rollback(String scopeKey, {required String expectedActiveId}) =>
      _exclusive(
        () => _installer.rollback(scopeKey, expectedActiveId: expectedActiveId),
      );

  /// Explicit local recovery; must not be interpreted as current publication.
  Future<void> restoreHighest(
    String scopeKey, {
    required String expectedActiveId,
    required String expectedHighestId,
  }) => _exclusive(
    () => _installer.restoreHighest(
      scopeKey,
      expectedActiveId: expectedActiveId,
      expectedHighestId: expectedHighestId,
    ),
  );

  /// Null = no active snapshot. Empty places = a valid empty page/filter.
  /// Category and municipality lists are the first 100 rows, not exhaustive.
  Future<CatalogHome?> home(
    String scopeKey, {
    String? query,
    String? categoryId,
    String? municipalityId,
    String? expectedPackageId,
    int limit = 50,
    int offset = 0,
  }) => _exclusive(() async {
    if (!await _installer.checkActive(scopeKey)) {
      if (expectedPackageId != null) {
        throw ActiveSnapshotChanged(expectedPackageId, null);
      }
      return null;
    }
    final places = await _reader.places(
      scopeKey,
      query: query,
      categoryId: categoryId,
      municipalityId: municipalityId,
      expectedPackageId: expectedPackageId,
      limit: limit,
      offset: offset,
    );
    if (places == null) {
      throw StateError('Active snapshot disappeared during coordinated read');
    }
    final categories = await _reader.categories(
      scopeKey,
      expectedPackageId: places.packageId,
      limit: 100,
    );
    final municipalities = await _reader.municipalities(
      scopeKey,
      expectedPackageId: places.packageId,
      limit: 100,
    );
    return (
      places: places,
      categories: categories!,
      municipalities: municipalities!,
    );
  });

  /// Points within a closed WGS84 viewport. Places belong to the selected
  /// scope; stations belong to the selected section or system. Independent
  /// bounded pages. Intended for settled viewport requests, not each frame.
  Future<CatalogViewport?> viewport(
    String scopeKey, {
    required String? sectionId,
    required GeoBounds bounds,
    String? categoryId,
    String? municipalityId,
    String? expectedPackageId,
    int limit = 50,
    int placeOffset = 0,
    int stationOffset = 0,
  }) => _exclusive(() async {
    RangeError.checkValueInInterval(limit, 1, 100, 'limit');
    RangeError.checkValueInInterval(placeOffset, 0, 2147483647, 'placeOffset');
    RangeError.checkValueInInterval(
      stationOffset,
      0,
      2147483647,
      'stationOffset',
    );
    if (!await _installer.checkActive(scopeKey)) {
      if (expectedPackageId != null) {
        throw ActiveSnapshotChanged(expectedPackageId, null);
      }
      return null;
    }
    final places = await _reader.places(
      scopeKey,
      bounds: bounds,
      categoryId: categoryId,
      municipalityId: municipalityId,
      expectedPackageId: expectedPackageId,
      limit: limit,
      offset: placeOffset,
    );
    if (places == null) {
      throw StateError('Active snapshot disappeared during coordinated read');
    }
    final stations = await _reader.stations(
      scopeKey,
      sectionId,
      bounds: bounds,
      expectedPackageId: places.packageId,
      limit: limit,
      offset: stationOffset,
    );
    final section = await _reader.sectionGeometry(
      scopeKey,
      sectionId,
      expectedPackageId: places.packageId,
    );
    return (places: places, stations: stations!, section: section!);
  });

  /// Null = place absent from the selected snapshot. A stale selection throws.
  /// Sources, distances and images each contain at most the first 100 records.
  /// Images expose metadata only; rendering bytes is a separate responsibility.
  Future<CatalogDetail?> detail(
    String scopeKey,
    String poiId, {
    required String expectedPackageId,
    String language = 'es',
  }) => _exclusive(() async {
    if (!await _installer.checkActive(scopeKey)) {
      throw ActiveSnapshotChanged(expectedPackageId, null);
    }
    final detail = await _reader.detail(
      scopeKey,
      poiId,
      expectedPackageId: expectedPackageId,
      language: language,
    );
    if (detail == null || detail.items.isEmpty) {
      return null;
    }
    final sources = await _reader.sources(
      scopeKey,
      poiId,
      expectedPackageId: expectedPackageId,
      limit: 100,
    );
    final distances = await _reader.distances(
      scopeKey,
      poiId,
      expectedPackageId: expectedPackageId,
      limit: 100,
    );
    final images = await _reader.images(
      scopeKey,
      poiId,
      expectedPackageId: expectedPackageId,
      limit: 100,
    );
    return (
      packageId: detail.packageId,
      version: detail.version,
      place: detail.items.single,
      sources: sources!,
      distances: distances!,
      images: images!,
    );
  });
}
