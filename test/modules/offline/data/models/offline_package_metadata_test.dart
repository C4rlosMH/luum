import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/offline/data/models/offline_package_metadata.dart';

const systemId = '11111111-1111-4111-8111-111111111111';
const sectionId = '22222222-2222-4222-8222-222222222222';
const packageId = '33333333-3333-4333-8333-333333333333';

Map<String, dynamic> fixture([Map<String, dynamic> changes = const {}]) => {
  'id': packageId,
  'systemId': systemId,
  'systemSlug': 'tren-maya',
  'sectionId': null,
  'version': '1',
  'schemaVersion': 1,
  'sha256': List.filled(64, 'a').join(),
  'bytes': '1024',
  'publishedAt': '2026-12-08T18:00:00.123Z',
  ...changes,
};

void main() {
  group('OfflinePackageMetadata', () {
    test('interpreta un paquete de sistema completo', () {
      final value = OfflinePackageMetadata.fromJson(fixture());
      expect(value.id, packageId);
      expect(value.systemId, systemId);
      expect(value.systemSlug, 'tren-maya');
      expect(value.sectionId, isNull);
      expect(value.version, '1');
      expect(value.schemaVersion, 1);
      expect(value.sha256, List.filled(64, 'a').join());
      expect(value.bytes, 1024);
      expect(value.publishedAt, DateTime.utc(2026, 12, 8, 18, 0, 0, 123));
      expect(value.scopeKey, '$systemId/sistema');
    });
    test('interpreta un paquete de tramo', () {
      final value = OfflinePackageMetadata.fromJson(
        fixture({'sectionId': sectionId}),
      );
      expect(value.sectionId, sectionId);
      expect(value.scopeKey, '$systemId/tramo/$sectionId');
    });
    test('conserva los límites exactos de versión y tamaño', () {
      final value = OfflinePackageMetadata.fromJson(
        fixture({'version': '9223372036854775807', 'bytes': '268435456'}),
      );
      expect(value.version, '9223372036854775807');
      expect(value.bytes, 268435456);
    });
    test('compara versiones numéricamente sin perder precisión', () {
      final a = OfflinePackageMetadata.fromJson(fixture({'version': '9'}));
      final b = OfflinePackageMetadata.fromJson(fixture({'version': '10'}));
      final c = OfflinePackageMetadata.fromJson(
        fixture({'version': '9223372036854775806'}),
      );
      final d = OfflinePackageMetadata.fromJson(
        fixture({'version': '9223372036854775807'}),
      );
      expect(a.compareVersionTo(b), lessThan(0));
      expect(b.compareVersionTo(a), greaterThan(0));
      expect(c.compareVersionTo(d), lessThan(0));
      expect(d.compareVersionTo(d), 0);
    });
    test('prohíbe comparar versiones de alcances distintos', () {
      final a = OfflinePackageMetadata.fromJson(fixture());
      final b = OfflinePackageMetadata.fromJson(
        fixture({'sectionId': sectionId}),
      );
      final c = OfflinePackageMetadata.fromJson(
        fixture({'systemId': sectionId}),
      );
      expect(() => a.compareVersionTo(b), throwsArgumentError);
      expect(() => a.compareVersionTo(c), throwsArgumentError);
    });
    test('rechaza JSON que no sea un objeto', () {
      for (final value in [null, [], 3, 'texto']) {
        expect(
          () => OfflinePackageMetadata.fromJson(value),
          throwsFormatException,
        );
      }
    });
    test('rechaza campos faltantes, incluidos los anulables', () {
      for (final key in fixture().keys) {
        final json = fixture()..remove(key);
        expect(
          () => OfflinePackageMetadata.fromJson(json),
          throwsFormatException,
        );
      }
    });
    test('rechaza campos no previstos', () {
      expect(
        () => OfflinePackageMetadata.fromJson(fixture({'url': 'x'})),
        throwsFormatException,
      );
    });
    final invalid = <String, List<Object?>>{
      'id': ['invalid', packageId.toUpperCase().replaceFirst('3', 'A'), null],
      'systemId': ['x', 1],
      'sectionId': ['', 1, 'invalid'],
      'systemSlug': [
        '',
        'Tren-Maya',
        'tren--maya',
        'a/b',
        'a\n',
        List.filled(129, 'a').join(),
      ],
      'version': ['0', '01', '-1', '1.0', '9223372036854775808', 1, '1\n'],
      'schemaVersion': [0, 2, '1', 1.0],
      'sha256': [
        'abc',
        List.filled(64, 'A').join(),
        List.filled(64, 'g').join(),
      ],
      'bytes': ['0', '01', '268435457', 1024, '-1'],
      'publishedAt': [
        '2026-02-30T00:00:00Z',
        '2026-12-08T24:00:00Z',
        '2026-12-08T18:00:00+01:00',
        '2026-12-08',
        '0000-01-01T00:00:00Z',
      ],
    };
    for (final entry in invalid.entries) {
      test('rechaza valores inválidos de ${entry.key}', () {
        for (final value in entry.value) {
          expect(
            () => OfflinePackageMetadata.fromJson(fixture({entry.key: value})),
            throwsFormatException,
            reason: entry.key,
          );
        }
      });
    }
    test('acepta fechas UTC válidas con y sin fracción', () {
      for (final value in [
        '2024-02-29T00:00:00Z',
        '2026-12-08T18:00:00.123456Z',
      ]) {
        expect(
          OfflinePackageMetadata.fromJson(fixture({'publishedAt': value}))
              .publishedAt
              .isUtc,
          isTrue,
        );
      }
    });
  });
}
