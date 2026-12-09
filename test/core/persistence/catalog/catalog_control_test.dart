import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/persistence/catalog/catalog_database.dart';
import 'package:luum/core/persistence/connection/sqlite_connection.dart';

// Identidades y hashes sintéticos, sin contenido editorial real.
const systemId = '00000000-0000-4000-8000-000000000001';
const sectionId = '00000000-0000-4000-8000-000000000002';
const packageA = '00000000-0000-4000-8000-000000000003';
const packageB = '00000000-0000-4000-8000-000000000004';
const systemScope = '$systemId/sistema';
const sectionScope = '$systemId/tramo/$sectionId';
const hashA =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const timestamp = '2026-12-08T00:00:00Z';

Future<void> addScope(CatalogDatabase db, {bool section = false}) {
  return db.customStatement(
    'INSERT INTO catalog_scopes (scope_key, system_id, section_id) VALUES (?, ?, ?)',
    [
      section ? sectionScope : systemScope,
      systemId,
      section ? sectionId : null,
    ],
  );
}

Future<void> addPackage(
  CatalogDatabase db, {
  String id = packageA,
  String scope = systemScope,
  String version = '1',
  String hash = hashA,
  int bytes = 100,
  int schema = 1,
}) {
  return db.customStatement(
    'INSERT INTO catalog_packages (package_id, scope_key, version, schema_version, zip_sha256, zip_bytes, published_at, installed_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [id, scope, version, schema, hash, bytes, timestamp, timestamp],
  );
}

Future<void> addHead(
  CatalogDatabase db, {
  String scope = systemScope,
  String? active,
  String? previous,
}) {
  return db.customStatement(
    'INSERT INTO catalog_heads (scope_key, active_package_id, previous_package_id, highest_activated_version, highest_activated_package_id, highest_activated_sha256) VALUES (?, ?, ?, ?, ?, ?)',
    [scope, active, previous, '1', packageA, hashA],
  );
}

Future<void> addMedia(
  CatalogDatabase db, {
  String hash = hashA,
  int bytes = 10,
  String? path,
}) {
  return db.customStatement(
    'INSERT INTO media_objects (sha256, bytes, relative_path) VALUES (?, ?, ?)',
    [hash, bytes, path ?? 'media/objects/$hash.webp'],
  );
}

void main() {
  late CatalogDatabase db;
  final constraintError = throwsA(isA<SqliteException>());

  setUp(() {
    db = CatalogDatabase(SqliteConnection.openMemory());
    addTearDown(db.close);
  });

  test('crea las cuatro tablas y habilita FK', () async {
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      tables.map((row) => row.read<String>('name')),
      unorderedEquals([
        'catalog_scopes',
        'catalog_packages',
        'catalog_heads',
        'media_objects',
      ]),
    );
    final foreignKeys = await db
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.read<int>('foreign_keys'), 1);
  });

  test('admite sistema y tramo independientes', () async {
    await addScope(db);
    await addScope(db, section: true);
    await addPackage(db);
    await addPackage(db, id: packageB, scope: sectionScope);
    await addHead(db, active: packageA);
    expect(await db.select(db.catalogScopes).get(), hasLength(2));
    expect(await db.select(db.catalogPackages).get(), hasLength(2));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('rechaza alcance no canónico y UUID inválido', () async {
    const sql =
        'INSERT INTO catalog_scopes (scope_key, system_id) VALUES (?, ?)';
    await expectLater(
      db.customStatement(sql, ['incorrecto', systemId]),
      constraintError,
    );
    await expectLater(
      db.customStatement(sql, ['no-uuid/sistema', 'no-uuid']),
      constraintError,
    );
  });

  test('rechaza duplicados de alcance', () async {
    await addScope(db);
    await expectLater(addScope(db), constraintError);
  });

  test('rechaza paquete sin alcance', () async {
    await expectLater(addPackage(db), constraintError);
  });

  test('rechaza identificador de paquete inválido', () async {
    await addScope(db);
    await expectLater(addPackage(db, id: 'invalid'), constraintError);
  });

  test('rechaza versiones no canónicas o fuera de rango', () async {
    await addScope(db);
    for (final version in [
      '',
      '0',
      '01',
      '-1',
      '1.0',
      '1e2',
      '9223372036854775808',
    ]) {
      await expectLater(addPackage(db, version: version), constraintError);
    }
  });

  test('conserva el límite bigint como texto sin pérdida', () async {
    await addScope(db);
    await addPackage(db, version: '9223372036854775807');
    final row = await db.select(db.catalogPackages).getSingle();
    expect(row.version, '9223372036854775807');
  });

  test('rechaza versión duplicada en el mismo alcance', () async {
    await addScope(db);
    await addPackage(db);
    await expectLater(addPackage(db, id: packageB), constraintError);
  });

  test('rechaza esquema, hash o tamaño inválidos', () async {
    await addScope(db);
    await expectLater(addPackage(db, schema: 2), constraintError);
    await expectLater(addPackage(db, hash: 'invalid'), constraintError);
    await expectLater(addPackage(db, bytes: 0), constraintError);
    await expectLater(addPackage(db, bytes: 268435457), constraintError);
  });

  test('rechaza punteros a otro alcance', () async {
    await addScope(db);
    await addScope(db, section: true);
    await addPackage(db);
    await expectLater(
      addHead(db, scope: sectionScope, active: packageA),
      constraintError,
    );
    await expectLater(
      addHead(db, scope: sectionScope, previous: packageA),
      constraintError,
    );
  });

  test('rechaza punteros activo y anterior iguales', () async {
    await addScope(db);
    await addPackage(db);
    await expectLater(
      addHead(db, active: packageA, previous: packageA),
      constraintError,
    );
  });

  test('rechaza activación sin evidencia histórica completa', () async {
    await addScope(db);
    await addPackage(db);
    await expectLater(
      db.customStatement(
        'INSERT INTO catalog_heads (scope_key, active_package_id) VALUES (?, ?)',
        [systemScope, packageA],
      ),
      constraintError,
    );
    await expectLater(
      db.customStatement(
        'INSERT INTO catalog_heads (scope_key, highest_activated_version) VALUES (?, ?)',
        [systemScope, '1'],
      ),
      constraintError,
    );
  });

  test('rechaza estado de inventario desconocido al contrato local', () async {
    await addScope(db);
    await expectLater(
      db.customStatement(
        'INSERT INTO catalog_heads (scope_key, inventory_state) VALUES (?, ?)',
        [systemScope, 'revoked'],
      ),
      constraintError,
    );
    await db.customStatement(
      'INSERT INTO catalog_heads (scope_key) VALUES (?)',
      [systemScope],
    );
    final row = await db.select(db.catalogHeads).getSingle();
    expect(row.inventoryState, 'unknown');
  });

  test('protege un paquete activo contra borrado directo', () async {
    await addScope(db);
    await addPackage(db);
    await addHead(db, active: packageA);
    await expectLater(
      db.customStatement('DELETE FROM catalog_packages WHERE package_id = ?', [
        packageA,
      ]),
      constraintError,
    );
  });

  test('conserva evidencia de versión máxima después de desinstalar', () async {
    await addScope(db);
    await addPackage(db);
    await addHead(db, active: packageA);
    await db.transaction(() async {
      await db.customStatement(
        'UPDATE catalog_heads SET active_package_id = NULL WHERE scope_key = ?',
        [systemScope],
      );
      await db.customStatement(
        'DELETE FROM catalog_packages WHERE package_id = ?',
        [packageA],
      );
    });
    final row = await db.select(db.catalogHeads).getSingle();
    expect(row.activePackageId, isNull);
    expect(row.highestActivatedVersion, '1');
    expect(row.highestActivatedPackageId, packageA);
    expect(row.highestActivatedSha256, hashA);
  });

  test('valida identidad, tamaño y ruta de objetos multimedia', () async {
    await addMedia(db);
    await expectLater(addMedia(db), constraintError);
    await expectLater(addMedia(db, hash: 'bad'), constraintError);
    final otherHash = hashA.replaceAll('a', 'b');
    await expectLater(addMedia(db, hash: otherHash, bytes: 0), constraintError);
    await expectLater(
      addMedia(db, hash: otherHash, bytes: 67108865),
      constraintError,
    );
    await expectLater(
      addMedia(db, hash: otherHash, path: '../bad.webp'),
      constraintError,
    );
    expect(await db.select(db.mediaObjects).get(), hasLength(1));
  });

  test('revierte inserciones ante error de integridad', () async {
    await expectLater(
      db.transaction(() async {
        await addScope(db);
        await addPackage(db);
        await addPackage(db, id: packageB);
      }),
      constraintError,
    );
    expect(await db.select(db.catalogScopes).get(), isEmpty);
    expect(await db.select(db.catalogPackages).get(), isEmpty);
  });
}
