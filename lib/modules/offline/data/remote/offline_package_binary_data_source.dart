import 'dart:typed_data';

import '../../../../core/network/api_failure.dart';
import '../../../../core/network/binary_api_client.dart';
import '../../../../core/network/binary_cancellation.dart';
import '../models/offline_package_metadata.dart';
import 'offline_package_download_contract.dart';

/// Fuente remota de bytes de un paquete publicado.
/// No abre archivos, verifica hashes reales ni instala contenido.
final class OfflinePackageBinaryDataSource {
  final BinaryApiClient _client;

  const OfflinePackageBinaryDataSource(this._client);

  /// El consumidor debe esperar el final del stream y limpiar su salida
  /// parcial si ocurre un error. No debe retener el stream.
  Future<T> download<T>(
    OfflinePackageMetadata metadata, {
    required Future<T> Function(Stream<Uint8List> body) consume,
    BinaryCancellation? cancellation,
  }) {
    return _client.consumeBinary<T>(
      '/api/v1/offline/packages/${metadata.id}/download',
      cancellation: cancellation,
      consume: (headers, body) async {
        OfflinePackageDownloadContract.validateHeaders(metadata, headers);
        var completed = false;
        Stream<Uint8List> validatedBody() async* {
          await for (final chunk in OfflinePackageDownloadContract.validateBody(
            metadata,
            body,
          )) {
            yield chunk;
          }
          completed = true;
        }

        final result = await consume(validatedBody());
        if (!completed) throw const ApiFailure.invalidResponse();
        return result;
      },
    );
  }
}
