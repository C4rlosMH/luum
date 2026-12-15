import '../../../../core/network/binary_cancellation.dart';
import '../local/published_basemap_store.dart';
import '../models/basemap_manifest.dart';
import '../remote/basemap_remote_data_source.dart';

final class BasemapRepository {
  const BasemapRepository(this._store, this._remote);
  final PublishedBasemapStore _store;
  final BasemapRemoteDataSource? _remote;
  bool get remoteAvailable => _remote != null;

  Future<InstalledBasemap?> read() => _store.read();

  Future<BasemapOffer> consult(BinaryCancellation cancellation) =>
      _remote!.consult(cancellation);

  Future<InstalledBasemap> install(
    BasemapOffer offer,
    BinaryCancellation cancellation,
    BasemapProgress progress,
  ) => _store.install(
    offer,
    (resource, consume) =>
        _remote!.download(offer, resource, cancellation, consume),
    cancellation,
    progress,
  );
}
