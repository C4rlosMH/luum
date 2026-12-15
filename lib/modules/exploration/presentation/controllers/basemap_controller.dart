import 'package:flutter/foundation.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/network/binary_cancellation.dart';
import '../../data/local/published_basemap_store.dart';
import '../../data/local/qa_offline_basemap.dart';
import '../../data/models/basemap_manifest.dart';
import '../../data/repositories/basemap_repository.dart';

/// Owned by the app shell, not by Settings or the Map widget.
final class BasemapController extends ChangeNotifier {
  BasemapController(this._repository, {this.onInstalled});
  final BasemapRepository _repository;
  final VoidCallback? onInstalled;
  Future<InstalledBasemap?>? _local;
  Future<QaOfflineBasemap?>? _map;
  Future<InstalledBasemap?> get local => _local ??= _repository.read();
  Future<QaOfflineBasemap?> get map =>
      _map ??= local.then((value) => value?.map);
  Future<void> _pending = Future<void>.value();
  Future<void> get drained => _pending;
  BinaryCancellation? _cancellation;
  bool _disposed = false;
  bool installing = false;
  bool get busy => _cancellation != null;
  bool get remoteAvailable => _repository.remoteAvailable;
  BasemapOffer? offer;
  String? message;
  int? percent;

  Future<void> consult() {
    if (_disposed || busy || !remoteAvailable) return Future<void>.value();
    final cancellation = BinaryCancellation();
    _cancellation = cancellation;
    offer = null;
    message = null;
    return _pending = _consult(cancellation);
  }

  Future<void> _consult(BinaryCancellation cancellation) async {
    _notify();
    try {
      offer = await _repository.consult(cancellation);
    } catch (_) {
      message = 'No se pudo consultar la cartografía publicada.';
    } finally {
      _cancellation = null;
      _notify();
    }
  }

  Future<void> install() {
    final selected = offer;
    if (_disposed || busy || selected == null || !remoteAvailable) {
      return Future<void>.value();
    }
    final cancellation = BinaryCancellation();
    _cancellation = cancellation;
    installing = true;
    percent = 0;
    offer = null;
    message = null;
    return _pending = _install(selected, cancellation);
  }

  Future<void> _install(
    BasemapOffer selected,
    BinaryCancellation cancellation,
  ) async {
    _notify();
    try {
      final result = await _repository.install(selected, cancellation, (
        received,
        total,
      ) {
        final next = received * 100 ~/ total;
        if (next != percent) {
          percent = next;
          _notify();
        }
      });
      if (!_disposed) {
        // Publish only a verified and committed path. No rehash on tab change.
        final previous = _local;
        InstalledBasemap? before;
        if (previous != null) {
          try {
            before = await previous;
          } catch (_) {
            /* A newer package may recover a damaged one. */
          }
        }
        if (_disposed) return;
        if (before?.identity != result.identity ||
            before?.version != result.version) {
          _local = Future.value(result);
          _map = Future.value(result.map);
          onInstalled?.call();
        }
        message = 'Mapa sin conexión disponible · Versión ${result.version}.';
      }
    } catch (error) {
      message = error is ApiFailure && error.kind == ApiFailureKind.cancelled
          ? 'Descarga cancelada. El mapa anterior se conserva.'
          : 'No se pudo instalar. No se activó una descarga incompleta.';
    } finally {
      _cancellation = null;
      installing = false;
      percent = null;
      _notify();
    }
  }

  void cancel() {
    _cancellation?.cancel();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancellation?.cancel();
    super.dispose();
  }
}
