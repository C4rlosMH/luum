/// Presentation policy for the Tren Maya pilot, not a national border or a
/// catalog coverage rule. Future railway systems can supply their own extent.
enum LuumMapMode { online, local, vector, satellite }

abstract final class LuumMapPolicy {
  static const defaultMode = LuumMapMode.online;
  static const double minZoom = 4;
  static const double maxZoom = 17;
  static const double fitMaxZoom = 14;
  static const double west = -96;
  static const double south = 13;
  static const double east = -84;
  static const double north = 24;

  static double clampZoom(double zoom) =>
      zoom.clamp(minZoom, maxZoom).toDouble();

  static bool contains(double longitude, double latitude) =>
      longitude >= west &&
      longitude <= east &&
      latitude >= south &&
      latitude <= north;

  static LuumMapMode afterFailure(LuumMapMode mode) => switch (mode) {
    LuumMapMode.online || LuumMapMode.satellite => LuumMapMode.local,
    LuumMapMode.local || LuumMapMode.vector => LuumMapMode.vector,
  };
}
