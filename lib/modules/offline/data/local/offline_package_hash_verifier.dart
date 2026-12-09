import 'dart:io';

import 'package:crypto/crypto.dart';

import '../models/offline_package_metadata.dart';

/// Fallos de integridad del archivo, independientes del transporte HTTP.
enum OfflinePackageIntegrityKind {
  notRegularFile,
  lengthMismatch,
  hashMismatch,
}

final class OfflinePackageIntegrityFailure implements Exception {
  final OfflinePackageIntegrityKind kind;

  const OfflinePackageIntegrityFailure(this.kind);

  @override
  String toString() => 'OfflinePackageIntegrityFailure(${kind.name})';
}

/// Comprueba los bytes del ZIP frente a metadatos previamente validados.
/// No extrae, modifica, instala ni elimina el archivo.
/// El llamador conserva la propiedad exclusiva del directorio privado y
/// debe evitar modificaciones entre esta comprobación y la inspección ZIP.
final class OfflinePackageHashVerifier {
  const OfflinePackageHashVerifier();

  Future<void> verify(File file, OfflinePackageMetadata metadata) async {
    final type = await FileSystemEntity.type(file.path, followLinks: false);
    if (type != FileSystemEntityType.file) {
      throw const OfflinePackageIntegrityFailure(
        OfflinePackageIntegrityKind.notRegularFile,
      );
    }
    if (await file.length() != metadata.bytes) {
      throw const OfflinePackageIntegrityFailure(
        OfflinePackageIntegrityKind.lengthMismatch,
      );
    }

    final digest = await sha256
        .bind(_boundedBytes(file, metadata.bytes))
        .single;
    if (digest.toString() != metadata.sha256) {
      throw const OfflinePackageIntegrityFailure(
        OfflinePackageIntegrityKind.hashMismatch,
      );
    }
  }

  // Contar también durante la lectura: la longitud inicial no es suficiente.
  Stream<List<int>> _boundedBytes(File file, int expected) async* {
    var received = 0;
    await for (final chunk in file.openRead()) {
      received += chunk.length;
      if (received > expected) {
        throw const OfflinePackageIntegrityFailure(
          OfflinePackageIntegrityKind.lengthMismatch,
        );
      }
      yield chunk;
    }
    if (received != expected) {
      throw const OfflinePackageIntegrityFailure(
        OfflinePackageIntegrityKind.lengthMismatch,
      );
    }
  }
}
