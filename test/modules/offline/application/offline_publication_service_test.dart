import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_client.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/offline/application/offline_publication_service.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';
import 'package:luum/modules/offline/data/remote/offline_package_remote_data_source.dart';
import 'package:luum/modules/offline/domain/entities/offline_catalog_status.dart';
import 'package:luum/modules/offline/domain/entities/offline_publication.dart';

const _system = '11111111-1111-4111-8111-111111111111';
const _section = '22222222-2222-4222-8222-222222222222';
const _active = '33333333-3333-4333-8333-333333333333';
const _other = '44444444-4444-4444-8444-444444444444';

Map<String, dynamic> row({
  String id = _active,
  String version = '2',
  String? section = _section,
}) => {
  'id': id,
  'systemId': _system,
  'systemSlug': 'tren-maya',
  'sectionId': section,
  'version': version,
  'schemaVersion': 1,
  'sha256': List.filled(64, 'a').join(),
  'bytes': '1024',
  'publishedAt': '2026-12-08T18:00:00Z',
};

const _status = OfflineCatalogStatus(
  packageId: _active,
  systemName: 'Prueba',
  sectionName: 'Tramo',
  version: '2',
  previousVersion: '1',
  highestVersion: '4',
  zipBytes: 1024,
  placeCount: 1,
  stationCount: 1,
  mediaCount: 0,
);

final class _Client implements ApiClient {
  _Client(this.response);
  final Object response;
  @override
  Future<Object?> getJson(
    String path, {
    Map<String, String> query = const {},
  }) async {
    expect(path, '/api/v1/offline/packages');
    expect(query, {'system': 'tren-maya'});
    if (response is ApiFailure) {
      throw response;
    }
    return response;
  }

  @override
  void close() {}
}

OfflinePublicationService service(
  Object response, {
  OfflineCatalogStatus? local = _status,
}) => OfflinePublicationService(
  OfflinePackageRemoteDataSource(_Client(response)),
  scope: OfflinePackageMetadata.fromJson(row()),
  checkLocal: () async => local,
);

void main() {
  test('ausencia de publicación no significa ausencia de catálogo', () async {
    final value = await service([row(id: _other, section: null)]).read();
    expect(value.relation, OfflinePublicationRelation.notPublished);
    expect(value.package, isNull);
    expect(value.otherScopeCount, 1);
  });
  test('identidad y versión activas, otros alcances no se comparan', () async {
    final value = await service([
      row(),
      row(id: _other, section: null, version: '99'),
    ]).read();
    expect(value.relation, OfflinePublicationRelation.activeVersion);
    expect(value.otherScopeCount, 1);
    expect(value.package!.version, '2');
  });
  test('versiones comparadas con máximo histórico, no solo activo', () async {
    for (final entry in {
      '3': OfflinePublicationRelation.belowHistoricalMaximum,
      '4': OfflinePublicationRelation.historicalMaximum,
      '10': OfflinePublicationRelation.newerVersion,
    }.entries) {
      final value = await service([row(id: _other, version: entry.key)]).read();
      expect(value.relation, entry.value);
    }
  });
  test('rechaza identidades inconsistentes incluso en igual versión', () async {
    for (final data in [row(id: _other), row(version: '5')]) {
      expect(
        (await service([data]).read()).relation,
        OfflinePublicationRelation.inconsistentIdentity,
      );
    }
  });
  test('sin catálogo activo se distingue de versión instalada', () async {
    expect(
      (await service([row()], local: null).read()).relation,
      OfflinePublicationRelation.noActiveCatalog,
    );
  });
  test('error de conexión no se convierte en inventario vacío', () async {
    await expectLater(
      service(const ApiFailure.connection()).read(),
      throwsA(isA<ApiFailure>()),
    );
  });
}
