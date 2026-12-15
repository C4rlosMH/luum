/// A single device fix. Never persisted or transmitted to Aura beh.
final class DeviceLocationFix {
  DeviceLocationFix({
    required this.longitude,
    required this.latitude,
    required this.accuracy,
    required this.timestamp,
  }) {
    if (!longitude.isFinite ||
        longitude < -180 ||
        longitude > 180 ||
        !latitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        !accuracy.isFinite ||
        accuracy < 0) {
      throw const FormatException('Ubicación del dispositivo inválida.');
    }
  }

  final double longitude, latitude, accuracy;
  final DateTime timestamp;
}

enum DeviceLocationFailure implements Exception {
  servicesDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  unavailable,
}
