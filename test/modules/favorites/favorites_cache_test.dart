import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/favorites/data/local/private_favorites_store.dart';
import 'package:luum/modules/favorites/data/repositories/remote_favorites_repository.dart';
import 'package:luum/modules/favorites/domain/entities/favorite_record.dart';

const accountA = '00000000-0000-4000-8000-000000000001';
const accountB = '00000000-0000-4000-8000-000000000002';
const id = '00000000-0000-4000-8000-000000000003';
const poi = '00000000-0000-4000-8000-000000000004';
Map<String, Object?> jsonRow({String version = '1', bool deleted = false}) => {
  'id': id,
  'poiId': poi,
  'eventId': null,
  'version': version,
  'deleted': deleted,
};
FavoriteRecord record({bool deleted = false}) => FavoriteRecord(
  id: id,
  poiId: poi,
  eventId: null,
  version: '9223372036854775807',
  deleted: deleted,
);

void main() {
  test('decodifica versiones sin pérdida y tombstones', () {
    final rows = RemoteFavoritesRepository.decode([
      jsonRow(version: '9223372036854775807', deleted: true),
    ]);
    expect(rows.single.version, '9223372036854775807');
    expect(rows.single.deleted, isTrue);
    expect(RemoteFavoritesRepository.decode([]), isEmpty);
  });
  test('rechaza respuesta incompleta y versión fuera de contrato', () {
    expect(
      () => RemoteFavoritesRepository.decode([
        {'id': id},
      ]),
      throwsA(isA<ApiFailure>()),
    );
    for (final version in ['0', '01', '9223372036854775808']) {
      expect(
        () => RemoteFavoritesRepository.decode([jsonRow(version: version)]),
        throwsA(isA<ApiFailure>()),
      );
    }
  });
  test('rechaza identidades duplicadas y destinos ambiguos', () {
    expect(
      () => RemoteFavoritesRepository.decode([jsonRow(), jsonRow()]),
      throwsA(isA<ApiFailure>()),
    );
    expect(
      () => RemoteFavoritesRepository.decode([
        {...jsonRow(), 'eventId': poi},
      ]),
      throwsA(isA<ApiFailure>()),
    );
    expect(
      () => RemoteFavoritesRepository.decode([
        jsonRow(),
        {...jsonRow(), 'id': accountB},
      ]),
      throwsA(isA<ApiFailure>()),
    );
  });
  group('caché SQLite por cuenta', () {
    late Directory root;
    late PrivateFavoritesStore store;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('luum-private-test-');
      store = PrivateFavoritesStore(root);
    });
    tearDown(() async {
      await root.delete(recursive: true);
    });
    test('distingue ausencia de snapshot y snapshot vacío', () async {
      expect(await store.read(accountA), isNull);
      await store.replace(accountA, []);
      expect(await store.read(accountA), isEmpty);
    });
    test('dos cuentas aisladas; conserva tombstones al reabrir', () async {
      await store.replace(accountA, [record(deleted: true)]);
      expect(await store.read(accountB), isNull);
      await store.replace(accountB, [record()]);
      final reopened = PrivateFavoritesStore(root);
      expect((await reopened.read(accountA))!.single.deleted, isTrue);
      expect((await reopened.read(accountB))!.single.deleted, isFalse);
      expect(
        (await reopened.read(accountA))!.single.version,
        '9223372036854775807',
      );
    });
    test('rechaza identidad de ruta arbitraria', () async {
      await expectLater(store.read('../outside'), throwsArgumentError);
      expect(await root.list().toList(), isEmpty);
    });
    test('rechaza archivo perteneciente a otra cuenta', () async {
      await store.replace(accountA, [record()]);
      await File.fromUri(
        root.uri.resolve('account-$accountA.sqlite'),
      ).copy(File.fromUri(root.uri.resolve('account-$accountB.sqlite')).path);
      await expectLater(store.read(accountB), throwsStateError);
    });
    test('inventario inválido no reemplaza la copia previa', () async {
      await store.replace(accountA, [record()]);
      expect(
        () => store.replace(accountA, [record(), record(deleted: true)]),
        throwsFormatException,
      );
      expect((await store.read(accountA))!.single.deleted, isFalse);
    });
  });
}
