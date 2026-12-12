import '../data/remote/offline_package_remote_data_source.dart';
import '../data/models/offline_package_metadata.dart';
import '../domain/entities/offline_catalog_status.dart';
import '../domain/entities/offline_publication.dart';

/// Full selected metadata stays in the application layer, not the panel.
typedef OfflinePublicationOffer = ({
  OfflinePublication publication,
  OfflinePackageMetadata? selected,
});

/// Read-only inventory for an explicit scope. The caller supplies a checked
/// status loader bound to that exact scope. Does not change local state.
final class OfflinePublicationService {
  const OfflinePublicationService(
    this._remote, {
    required this.scope,
    required this.checkLocal,
  });

  final OfflinePackageRemoteDataSource _remote;
  final OfflineScope scope;
  final Future<OfflineCatalogStatus?> Function() checkLocal;

  Future<OfflinePublication> read() async => (await readOffer()).publication;

  Future<OfflinePublicationOffer> readOffer() async {
    final packages = await _remote.listPublishedPackages(scope.systemSlug);
    OfflinePackageMetadata? selected;
    var otherScopes = 0;
    for (final package in packages) {
      if (package.systemId != scope.systemId) {
        throw const FormatException(
          'El sistema publicado no coincide con el alcance.',
        );
      }
      if (package.scopeKey == scope.scopeKey) {
        selected = package;
      } else {
        otherScopes++;
      }
    }
    final local = selected == null ? null : await checkLocal();
    final relation = _compare(selected, local);
    return (
      selected: selected,
      publication: OfflinePublication(
        package: selected == null
            ? null
            : PublishedPackageSummary(
                version: selected.version,
                bytes: selected.bytes,
                publishedAt: selected.publishedAt,
              ),
        relation: relation,
        otherScopeCount: otherScopes,
      ),
    );
  }

  static OfflinePublicationRelation _compare(
    OfflinePackageMetadata? package,
    OfflineCatalogStatus? local,
  ) {
    if (package == null) {
      return OfflinePublicationRelation.notPublished;
    }
    if (local == null) {
      return OfflinePublicationRelation.noActiveCatalog;
    }
    final remoteVersion = BigInt.parse(package.version);
    final active = BigInt.parse(local.version);
    final highest = BigInt.parse(local.highestVersion);
    if (package.id == local.packageId) {
      return remoteVersion == active
          ? OfflinePublicationRelation.activeVersion
          : OfflinePublicationRelation.inconsistentIdentity;
    }
    if (remoteVersion == active) {
      return OfflinePublicationRelation.inconsistentIdentity;
    }
    if (remoteVersion < highest) {
      return OfflinePublicationRelation.belowHistoricalMaximum;
    }
    if (remoteVersion == highest) {
      return OfflinePublicationRelation.historicalMaximum;
    }
    return OfflinePublicationRelation.newerVersion;
  }
}
