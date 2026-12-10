import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/geography/geo_bounds.dart';

void main() {
  test('límites globales WGS84 y meridiano válido', () {
    final world = GeoBounds(west: -180, south: -90, east: 180, north: 90);
    expect(world.crossesAntimeridian, isFalse);
    expect(
      GeoBounds(west: 0, south: 0, east: 0, north: 0).crossesAntimeridian,
      isFalse,
    );
    expect(
      GeoBounds(
        west: 170,
        south: -10,
        east: -170,
        north: 10,
      ).crossesAntimeridian,
      isTrue,
    );
  });
  test('rechaza valores fuera de rango, no finitos y latitudes invertidas', () {
    for (final value in [double.nan, double.infinity, -181.0, 181.0]) {
      expect(
        () => GeoBounds(west: value, south: 0, east: 0, north: 1),
        throwsArgumentError,
      );
    }
    expect(
      () => GeoBounds(west: 0, south: -91, east: 1, north: 0),
      throwsArgumentError,
    );
    expect(
      () => GeoBounds(west: 0, south: 2, east: 1, north: 1),
      throwsArgumentError,
    );
  });
}
