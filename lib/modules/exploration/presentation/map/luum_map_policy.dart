/// Presentation policy for the Tren Maya pilot, not a national border or a
/// catalog coverage rule. Future railway systems can supply their own extent.
enum LuumMapMode { online, local, vector, satellite }

/// Ephemeral camera data, independent of the native renderer.
typedef LuumMapCameraSnapshot = ({
  double longitude,
  double latitude,
  double zoom,
  double bearing,
});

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

  /// Explicit base changes only. Failure degradation and the schematic
  /// renderer do not inherit the native camera or its selected feature.
  static bool preservesContext(LuumMapMode from, LuumMapMode to) =>
      (from == LuumMapMode.online && to == LuumMapMode.satellite) ||
      (from == LuumMapMode.satellite && to == LuumMapMode.online);

  static LuumMapCameraSnapshot? captureCamera({
    required double longitude,
    required double latitude,
    required double zoom,
    required double bearing,
  }) {
    if (!contains(longitude, latitude) || !zoom.isFinite || !bearing.isFinite) {
      return null;
    }
    return (
      longitude: longitude,
      latitude: latitude,
      zoom: clampZoom(zoom),
      bearing: bearing % 360,
    );
  }

  static LuumMapMode afterFailure(LuumMapMode mode) => switch (mode) {
    LuumMapMode.online || LuumMapMode.satellite => LuumMapMode.local,
    LuumMapMode.local || LuumMapMode.vector => LuumMapMode.vector,
  };
}
