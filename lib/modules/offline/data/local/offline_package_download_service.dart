import 'dart:io';

import '../../../../core/network/api_failure.dart';
import '../../../../core/network/binary_cancellation.dart';
import '../models/offline_package_metadata.dart';
import '../remote/offline_package_binary_data_source.dart';

/// Progreso de bytes escritos, no de verificación ni de instalación.
final class OfflineDownloadProgress {
  final int writtenBytes;
  final int totalBytes;
  const OfflineDownloadProgress(this.writtenBytes, this.totalBytes);
}

/// ZIP temporal completo por longitud, aún NO verificado criptográficamente.
/// Su propietario debe descartarlo después de utilizarlo o si no lo necesita.
final class DownloadedOfflinePackage {
  final OfflinePackageMetadata metadata;
  final File file;
  final Directory _workspace;

  const DownloadedOfflinePackage._(this.metadata, this.file, this._workspace);

  Future<void> discard() async {
    if (await _workspace.exists()) {
      await _workspace.delete(recursive: true);
    }
  }
}

/// Conserva la causa original cuando además falla el cierre o la limpieza.
final class OfflineDownloadCleanupFailure implements Exception {
  final Object original;
  final Object cleanup;
  const OfflineDownloadCleanupFailure(this.original, this.cleanup);
}

/// Descarga a un directorio temporal privado inyectado por la composición.
/// No verifica SHA-256 real, no extrae el ZIP ni activa el catálogo.
final class OfflinePackageDownloadService {
  final OfflinePackageBinaryDataSource _remote;
  final Directory _root;
  bool _busy = false;

  OfflinePackageDownloadService(this._remote, {required this._root});

  Future<DownloadedOfflinePackage> download(
    OfflinePackageMetadata metadata, {
    BinaryCancellation? cancellation,
    void Function(OfflineDownloadProgress)? onProgress,
  }) async {
    cancellation?.throwIfCancelled();
    if (_busy) throw StateError('Ya existe una descarga en curso.');
    _busy = true;
    Directory? workspace;
    try {
      // La raíz debe existir y pertenecer al almacenamiento privado de Lúum.
      final work = await _root.createTemp('luum-download-');
      workspace = work;
      final partial = File.fromUri(work.uri.resolve('package.part'));
      final complete = File.fromUri(work.uri.resolve('package.zip'));
      cancellation?.throwIfCancelled();
      onProgress?.call(OfflineDownloadProgress(0, metadata.bytes));
      cancellation?.throwIfCancelled();

      await _remote.download<void>(
        metadata,
        cancellation: cancellation,
        consume: (body) async {
          final handle = await partial.open(mode: FileMode.write);
          var written = 0;
          try {
            await for (final chunk in body) {
              cancellation?.throwIfCancelled();
              // Esperar cada escritura para no acumular bloques pendientes.
              await handle.writeFrom(chunk);
              written += chunk.length;
              cancellation?.throwIfCancelled();
              onProgress?.call(
                OfflineDownloadProgress(written, metadata.bytes),
              );
              cancellation?.throwIfCancelled();
            }
            cancellation?.throwIfCancelled();
            if (written != metadata.bytes) {
              throw const ApiFailure.invalidResponse();
            }
            await handle.flush();
          } catch (error, stack) {
            try {
              await handle.close();
            } catch (cleanup) {
              Error.throwWithStackTrace(
                OfflineDownloadCleanupFailure(error, cleanup),
                stack,
              );
            }
            rethrow;
          }
          await handle.close();
        },
      );
      cancellation?.throwIfCancelled();
      if (await partial.length() != metadata.bytes) {
        throw const ApiFailure.invalidResponse();
      }
      await partial.rename(complete.path);
      cancellation?.throwIfCancelled();
      return DownloadedOfflinePackage._(metadata, complete, work);
    } catch (error, stack) {
      if (workspace != null) {
        try {
          await workspace.delete(recursive: true);
        } catch (cleanup) {
          Error.throwWithStackTrace(
            OfflineDownloadCleanupFailure(error, cleanup),
            stack,
          );
        }
      }
      rethrow;
    } finally {
      _busy = false;
    }
  }
}
