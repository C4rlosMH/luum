import 'package:flutter/foundation.dart';

import '../../../../core/network/binary_cancellation.dart';
import '../../../exploration/application/catalog_update_flow.dart';
import '../../application/offline_publication_service.dart';
import '../../data/local/offline_package_download_service.dart';
import '../../data/models/offline_package_metadata.dart';
import '../../../../core/network/api_failure.dart';
import '../../domain/entities/offline_publication.dart';

typedef OfflinePublicationLoader = Future<OfflinePublication> Function();

typedef OfflineOfferLoader = Future<OfflinePublicationOffer> Function();
typedef OfflineOfferInstaller = Future<CatalogUpdateOutcome> Function(
  OfflinePackageMetadata selected,
  BinaryCancellation cancellation,
  void Function(OfflineDownloadProgress) progress,
);

final class OfflinePublicationController extends ChangeNotifier {
  OfflinePublicationController(this._load, {this.loadOffer, this.installOffer});
  final OfflineOfferLoader? loadOffer;
  final OfflineOfferInstaller? installOffer;
  OfflinePackageMetadata? _selected;
  BinaryCancellation? _cancellation;
  OfflineDownloadProgress? _progress;
  String? _notice;
  bool get installing => _cancellation != null;
  OfflineDownloadProgress? get progress => _progress;
  String? get notice => _notice;
  bool get canCancel =>
      installing &&
      !(_cancellation?.isCancelled ?? true) &&
      (_progress == null || _progress!.writtenBytes < _progress!.totalBytes);
  bool get canInstall =>
      !_disposed &&
      !_busy &&
      installOffer != null &&
      _selected != null &&
      _value?.package != null &&
      (_value?.relation == OfflinePublicationRelation.newerVersion ||
          _value?.relation == OfflinePublicationRelation.noActiveCatalog);

  void cancel() {
    if (!canCancel) {
      return;
    }
    _cancellation?.cancel();
    notifyListeners();
  }

  Future<void> install() {
    if (!canInstall) {
      return Future<void>.value();
    }
    return _pending = _install();
  }

  Future<void> _install() async {
    final selected = _selected!;
    final cancellation = BinaryCancellation();
    _cancellation = cancellation;
    _selected = null;
    _value = null;
    _busy = true;
    _error = null;
    _notice = null;
    _progress = null;
    notifyListeners();
    try {
      final result = await installOffer!(selected, cancellation, (progress) {
        if (!_disposed) {
          _progress = progress;
          notifyListeners();
        }
      });
      if (!_disposed) {
        _notice = switch (result) {
          CatalogUpdateOutcome.refreshed =>
            'Contenido instalado y exploración recargada.',
          CatalogUpdateOutcome.cleanupWarning => 'Contenido instalado y recargado. Queda limpieza temporal pendiente.',
          CatalogUpdateOutcome.reloadRequired =>
            'Contenido instalado. Recarga la exploración para mostrarlo.',
        };
      }
    } catch (error) {
      if (!_disposed) {
        _error = error is ApiFailure && error.kind == ApiFailureKind.cancelled
            ? 'Descarga cancelada. Consulta de nuevo la publicación.'
            : 'No se completó la actualización. Comprueba el contenido local y consulta de nuevo.';
      }
    } finally {
      _cancellation = null;
      _busy = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  final OfflinePublicationLoader _load;
  bool _disposed = false;
  bool _busy = false;
  OfflinePublication? _value;
  String? _error;

  bool get busy => _busy;
  OfflinePublication? get value => _value;
  String? get error => _error;

  Future<void> _pending = Future<void>.value();

  /// Await the outstanding operation before closing the shared storage.
  Future<void> get drained => _pending;

  Future<void> refresh() {
    if (_disposed || _busy) {
      return Future<void>.value();
    }
    return _pending = _refresh();
  }

  Future<void> _refresh() async {
    _busy = true;
    _value = null;
    _selected = null;
    _notice = null;
    _error = null;
    notifyListeners();
    try {
      final offer = await loadOffer?.call();
      final result = offer?.publication ?? await _load();
      if (!_disposed) {
        _selected = offer?.selected;
        _value = result;
      }
    } catch (error) {
      if (!_disposed) {
        _error =
            error is ApiFailure &&
                (error.kind == ApiFailureKind.connection ||
                    error.kind == ApiFailureKind.timeout)
            ? 'No se pudo conectar. Conservas el contenido local.'
            : 'No se pudo comprobar la publicación. Intenta de nuevo.';
      }
    } finally {
      _busy = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
