/// Comparison of public metadata against a checked local scope, not an
/// authorization to install or evidence of archive integrity on the server.
enum OfflinePublicationRelation {
  notPublished,
  noActiveCatalog,
  activeVersion,
  newerVersion,
  belowHistoricalMaximum,
  historicalMaximum,
  inconsistentIdentity,
}

final class PublishedPackageSummary {
  const PublishedPackageSummary({
    required this.version,
    required this.bytes,
    required this.publishedAt,
  });
  final String version;
  final int bytes;
  final DateTime publishedAt;
}

final class OfflinePublication {
  const OfflinePublication({
    required this.package,
    required this.relation,
    required this.otherScopeCount,
  });

  final PublishedPackageSummary? package;
  final OfflinePublicationRelation relation;
  final int otherScopeCount;
}
