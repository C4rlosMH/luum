import '../../../core/network/binary_cancellation.dart';
import '../../offline/application/catalog_exploration_coordinator.dart';
import '../../offline/data/local/offline_package_download_service.dart';
import '../../offline/data/models/offline_package_metadata.dart';

typedef CatalogInstall = Future<PublishedInstallResult> Function(
  OfflinePackageMetadata selected,
  BinaryCancellation cancellation,
  void Function(OfflineDownloadProgress) progress,
);

typedef CatalogReloadQueue = Future<void> Function(
  Future<void> Function() install,
);

enum CatalogUpdateOutcome { refreshed, cleanupWarning, reloadRequired }

/// Runs the installation inside the same queue as exploration reads. The
/// queue must invalidate the old projections before invoking the callback and
/// attempt a fresh read even after an installation error. An installation
/// failure is not a reload failure, and a committed install is never undone
/// just because presentation could not reload.
final class CatalogUpdateFlow {
  const CatalogUpdateFlow({
    required this.install,
    required this.reload,
    required this.isDisplayed,
  });
  final CatalogInstall install;
  final CatalogReloadQueue reload;
  final bool Function(OfflinePackageMetadata) isDisplayed;

  Future<CatalogUpdateOutcome> apply(
    OfflinePackageMetadata selected,
    BinaryCancellation cancellation,
    void Function(OfflineDownloadProgress) progress,
  ) async {
    PublishedInstallResult? installed;
    Object? failure;
    StackTrace? failureStack;
    await reload(() async {
      try {
        cancellation.throwIfCancelled();
        installed = await install(selected, cancellation, progress);
      } catch (error, stack) {
        failure = error;
        failureStack = stack;
      }
    });
    final error = failure;
    if (error != null) {
      Error.throwWithStackTrace(error, failureStack!);
    }
    final result = installed;
    if (result == null) {
      throw StateError('La instalación no se inició.');
    }
    if (!isDisplayed(selected)) {
      return CatalogUpdateOutcome.reloadRequired;
    }
    return result.cleanupError == null
        ? CatalogUpdateOutcome.refreshed
        : CatalogUpdateOutcome.cleanupWarning;
  }
}
