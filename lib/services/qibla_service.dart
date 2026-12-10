import 'dart:math' as math;

class QiblaService {
  static const double kaabaLatitude = 21.422487;
  static const double kaabaLongitude = 39.826206;
  static const double earthRadiusKm = 6371.0;

  static double bearingDegrees(double latitude, double longitude) {
    _validate(latitude, longitude);
    final lat1 = _radians(latitude);
    final lat2 = _radians(kaabaLatitude);
    final deltaLon = _radians(kaabaLongitude - longitude);
    final y = math.sin(deltaLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLon);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  static double distanceKm(double latitude, double longitude) {
    _validate(latitude, longitude);
    final lat1 = _radians(latitude);
    final lat2 = _radians(kaabaLatitude);
    final deltaLat = lat2 - lat1;
    final deltaLon = _radians(kaabaLongitude - longitude);
    final a = math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _radians(double degrees) => degrees * math.pi / 180;

  static void _validate(double latitude, double longitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw ArgumentError('Invalid geographic coordinates.');
    }
  }
}
