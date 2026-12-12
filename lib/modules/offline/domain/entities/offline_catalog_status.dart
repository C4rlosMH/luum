/// A locally checked snapshot. Does not attest current remote publication.
/// zipBytes describes the original archive, not current occupied disk space.
final class OfflineCatalogStatus {
  const OfflineCatalogStatus({
    required this.packageId,
    required this.systemName,
    required this.sectionName,
    required this.version,
    required this.previousVersion,
    required this.highestVersion,
    required this.zipBytes,
    required this.placeCount,
    required this.stationCount,
    required this.mediaCount,
  });

  final String packageId;
  final String systemName;
  final String? sectionName;
  final String version;
  final String? previousVersion;
  final String highestVersion;
  final int zipBytes;
  final int placeCount;
  final int stationCount;
  final int mediaCount;

  bool get atHighest => version == highestVersion;
}
