import 'package:geolocator/geolocator.dart';

import '../../domain/entities/device_location_fix.dart';

/// Foreground, on-demand only. No position stream or background service.
final class DeviceLocationSource {
  const DeviceLocationSource();

  Future<DeviceLocationFix> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw DeviceLocationFailure.servicesDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw DeviceLocationFailure.permissionPermanentlyDenied;
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw DeviceLocationFailure.permissionDenied;
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 25),
      ),
    );
    return DeviceLocationFix(
      longitude: position.longitude,
      latitude: position.latitude,
      accuracy: position.accuracy,
      timestamp: position.timestamp,
    );
  }
}
