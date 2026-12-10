/// Closed WGS84 viewport. West > east denotes antimeridian crossing.
/// Equal longitude bounds represent a meridian, not the whole world.
final class GeoBounds {
  GeoBounds({
    required this.west,
    required this.south,
    required this.east,
    required this.north,
  }) {
    _validate(west, -180, 180, 'west');
    _validate(east, -180, 180, 'east');
    _validate(south, -90, 90, 'south');
    _validate(north, -90, 90, 'north');
    if (south > north) {
      throw ArgumentError('south must be <= north');
    }
  }
  final double west;
  final double south;
  final double east;
  final double north;
  bool get crossesAntimeridian => west > east;

  static void _validate(double value, double min, double max, String name) {
    if (!value.isFinite || value < min || value > max) {
      throw ArgumentError.value(
        value,
        name,
        'Expected finite WGS84 coordinate',
      );
    }
  }
}
