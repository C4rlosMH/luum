import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_failure.dart';
import '../models/offline_package_metadata.dart';

/// Fuente remota del inventario público de paquetes de Aura beh.
/// No instala, elimina ni modifica datos locales.
final class OfflinePackageRemoteDataSource {
  final ApiClient _client;

  const OfflinePackageRemoteDataSource(this._client);

  Future<List<OfflinePackageMetadata>> listPublishedPackages(
    String systemSlug,
  ) async {
    if (!OfflinePackageMetadata.isValidSystemSlug(systemSlug)) {
      throw ArgumentError('El identificador del sistema no es válido.');
    }

    final response = await _client.getJson(
      '/api/v1/offline/packages',
      query: {'system': systemSlug},
    );

    if (response is! List<Object?>) {
      throw const ApiFailure.invalidResponse();
    }

    final packages = <OfflinePackageMetadata>[];
    final ids = <String>{};
    final scopes = <String>{};
    String? systemId;

    try {
      for (final item in response) {
        final package = OfflinePackageMetadata.fromJson(item);
        systemId ??= package.systemId;
        if (package.systemSlug != systemSlug ||
            package.systemId != systemId ||
            !ids.add(package.id) ||
            !scopes.add(package.scopeKey)) {
          throw const ApiFailure.invalidResponse();
        }
        packages.add(package);
      }
    } on FormatException {
      throw const ApiFailure.invalidResponse();
    }

    return List<OfflinePackageMetadata>.unmodifiable(packages);
  }
}
