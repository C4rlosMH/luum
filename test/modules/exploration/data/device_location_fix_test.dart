import 'package:flutter_test/flutter_test.dart';
import 'package:luum/modules/exploration/domain/entities/device_location_fix.dart';

void main() {
  final time = DateTime.utc(2026, 12, 13);
  test('conserva longitud, latitud y precisión en metros', () {
    final fix = DeviceLocationFix(longitude: -91, latitude: 18,
      accuracy: 12.5, timestamp: time);
    expect(fix.longitude, -91);
    expect(fix.latitude, 18);
    expect(fix.accuracy, 12.5);
    expect(fix.timestamp, time);
  });
  test('rechaza coordenadas y precisión inválidas', () {
    for (final values in [(181.0, 18.0, 1.0), (-91.0, 91.0, 1.0),
        (-91.0, 18.0, -1.0), (double.nan, 18.0, 1.0),
        (-91.0, 18.0, double.infinity)]) {
      expect(() => DeviceLocationFix(longitude: values.$1,
        latitude: values.$2, accuracy: values.$3, timestamp: time),
        throwsFormatException);
    }
  });
}
