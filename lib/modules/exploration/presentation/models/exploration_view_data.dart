import '../../../offline/application/catalog_exploration_coordinator.dart';

typedef FilterOption = ({String id, String label});
typedef PlaceCardData = ({
  String id,
  String name,
  String contextLabel,
  String access,
});

final class HomeViewData {
  HomeViewData.fromCatalog(CatalogHome home)
    : version = home.places.version,
      categories = List.unmodifiable(
        home.categories.items.map((c) => (id: c.id, label: c.name)),
      ),
      municipalities = List.unmodifiable(
        home.municipalities.items.map((m) => (id: m.id, label: m.name)),
      ),
      places = List.unmodifiable(_cards(home));

  final String version;
  final List<FilterOption> categories;
  final List<FilterOption> municipalities;
  final List<PlaceCardData> places;

  static Iterable<PlaceCardData> _cards(CatalogHome home) {
    final categories = {for (final c in home.categories.items) c.id: c.name};
    final municipalities = {
      for (final m in home.municipalities.items) m.id: m.name,
    };
    return home.places.places.map(
      (p) => (
        id: p.id,
        name: p.name,
        contextLabel:
            '${categories[p.categoryId] ?? 'Lugar cultural'} · ${municipalities[p.municipalityId] ?? 'Territorio'}',
        access: p.accessStatus,
      ),
    );
  }
}

final class DetailViewData {
  DetailViewData.fromCatalog(CatalogDetail detail)
    : name = detail.place.place.name,
      territory =
          '${detail.place.municipalityName} · ${detail.place.stateName}',
      access = detail.place.place.accessStatus,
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
  final String name;
  final String territory;
  final String access;
  final List<String> sources;
  final List<String> distances;
  final List<String> attributions;
}
