import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../../application/catalog_media_locator.dart';

typedef FilterOption = ({String id, String label});
typedef PlaceImageData = ({
  Uri uri,
  int width,
  String attribution,
  String license,
});
typedef PlaceCardData = ({
  String id,
  String name,
  String contextLabel,
  String access,
  PlaceImageData? thumbnail,
  PlaceImageData? cover,
});

PlaceImageData? _image(
  CatalogMediaLocator? locator,
  String sha256,
  int width,
  String attribution,
  String license,
) {
  final uri = locator?.locate(sha256);
  if (uri == null) {
    return null;
  }
  return (uri: uri, width: width, attribution: attribution, license: license);
}

final class HomeViewData {
  HomeViewData.fromCatalog(CatalogHome home, {CatalogMediaLocator? media})
    : packageId = home.places.packageId,
      version = home.places.version,
      hasNext = home.places.hasNext,
      categories = List.unmodifiable(
        home.categories.items.map((c) => (id: c.id, label: c.name)),
      ),
      municipalities = List.unmodifiable(
        home.municipalities.items.map((m) => (id: m.id, label: m.name)),
      ),
      places = List.unmodifiable(_cards(home, media));

  final String packageId;
  final String version;
  final bool hasNext;
  final List<FilterOption> categories;
  final List<FilterOption> municipalities;
  final List<PlaceCardData> places;

  static Iterable<PlaceCardData> _cards(
    CatalogHome home,
    CatalogMediaLocator? media,
  ) {
    final categories = {for (final c in home.categories.items) c.id: c.name};
    final municipalities = {
      for (final m in home.municipalities.items) m.id: m.name,
    };
    return home.places.places.map((p) {
      final cover = p.cover;
      return (
        id: p.id,
        name: p.name,
        contextLabel:
            '${categories[p.categoryId] ?? 'Lugar cultural'} · ${municipalities[p.municipalityId] ?? 'Territorio'}',
        access: p.accessStatus,
        thumbnail: cover == null
            ? null
            : _image(
                media,
                cover.thumbnailSha256,
                cover.thumbnailWidth,
                cover.attribution,
                cover.license,
              ),
        cover: cover == null
            ? null
            : _image(
                media,
                cover.coverSha256,
                cover.coverWidth,
                cover.attribution,
                cover.license,
              ),
      );
    });
  }
}

final class DetailViewData {
  DetailViewData.fromCatalog(CatalogDetail detail, {CatalogMediaLocator? media})
    : id = detail.place.place.id,
      name = detail.place.place.name,
      territory =
          '${detail.place.municipalityName} · ${detail.place.stateName}',
      access = detail.place.place.accessStatus,
      translationLanguage = detail.place.translation?.language,
      description = detail.place.translation?.description,
      relevance = detail.place.translation?.relevance,
      recommendations = detail.place.translation?.recommendations,
      visitInfo = detail.place.translation?.visitInfo,
      image = _detailImage(detail, media),
      sources = List.unmodifiable(detail.sources.items.map((s) => s.title)),
      distances = List.unmodifiable(
        detail.distances.items.map(
          (d) => '${d.stationName}: ${d.directMeters} m en línea directa',
        ),
      ),
      attributions = List.unmodifiable(
        detail.images.items
            .where((i) => i.kind == 'portada')
            .map((i) => '${i.attribution} · ${i.license}'),
      );
  final String id;
  final String name;
  final String territory;
  final String access;
  final String? translationLanguage;
  final String? description;
  final String? relevance;
  final String? recommendations;
  final String? visitInfo;
  final PlaceImageData? image;
  static PlaceImageData? _detailImage(
    CatalogDetail detail,
    CatalogMediaLocator? media,
  ) {
    for (final variant in detail.images.items) {
      if (variant.cover && variant.kind == 'portada') {
        return _image(
          media,
          variant.sha256,
          variant.width,
          variant.attribution,
          variant.license,
        );
      }
    }
    return null;
  }

  final List<String> sources;
  final List<String> distances;
  final List<String> attributions;
}
