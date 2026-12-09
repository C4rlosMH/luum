import 'dart:typed_data';

import '../../../../core/network/api_failure.dart';
import '../models/offline_package_metadata.dart';

/// Comprobaciones del contrato binario offline v1, independientes de Dio.
/// No autentica bytes ni abre conexiones o archivos.
abstract final class OfflinePackageDownloadContract {
  /// Invocar solo después de que el transporte acepte el estado HTTP 200.
  /// Ante un error de cabeceras, el transporte debe cerrar el cuerpo remoto.
  static void validateHeaders(
    OfflinePackageMetadata metadata,
    Map<String, List<String>> headers,
  ) {
    final type = _single(headers, 'content-type');
    final length = _single(headers, 'content-length');
    final hash = _single(headers, 'x-content-sha256');
    final encoding = _single(headers, 'content-encoding', optional: true);
    if (type?.toLowerCase() != 'application/zip' ||
        length != metadata.bytes.toString() ||
        hash != metadata.sha256 ||
        (encoding != null && encoding.toLowerCase() != 'identity')) {
      throw const ApiFailure.invalidResponse();
    }
  }

  /// Cuenta bytes sin acumular el archivo. No entrega el bloque que excede
  /// el tamaño declarado. Un cierre prematuro se considera respuesta inválida.
  /// El consumidor debe descartar cualquier salida parcial ante un error.
  static Stream<Uint8List> validateBody(
    OfflinePackageMetadata metadata,
    Stream<Uint8List> body,
  ) async* {
    if (body.isBroadcast) throw const ApiFailure.invalidResponse();
    var received = 0;
    await for (final chunk in body) {
      if (chunk.length > metadata.bytes - received) {
        throw const ApiFailure.invalidResponse();
      }
      received += chunk.length;
      if (chunk.isNotEmpty) yield chunk;
    }
    if (received != metadata.bytes) {
      throw const ApiFailure.invalidResponse();
    }
  }

  static String? _single(
    Map<String, List<String>> headers,
    String name, {
    bool optional = false,
  }) {
    final matches = headers.entries
        .where((entry) => entry.key.toLowerCase() == name)
        .toList();
    if (matches.isEmpty && optional) return null;
    if (matches.length != 1 || matches.single.value.length != 1) {
      throw const ApiFailure.invalidResponse();
    }
    return matches.single.value.single.trim();
  }
}
