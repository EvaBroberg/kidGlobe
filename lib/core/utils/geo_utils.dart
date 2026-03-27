import 'dart:math';

/// Geographic utility functions for globe rendering and hit detection.
class GeoUtils {
  /// Converts lat/lon (degrees) to 3D point on unit sphere.
  static List<double> latLonToSphere(double lat, double lon) {
    final latRad = lat * pi / 180;
    final lonRad = lon * pi / 180;
    return [
      cos(latRad) * cos(lonRad),
      cos(latRad) * sin(lonRad),
      sin(latRad),
    ];
  }

  /// Projects a 3D sphere point to 2D screen coordinates (orthographic).
  /// Returns null if point is on the back side of the globe.
  static List<double>? projectOrthographic(
    double x, double y, double z,
    double rotY, double rotX,
    double centerX, double centerY, double radius,
  ) {
    // Rotate around Y axis (longitude rotation)
    final cosY = cos(rotY);
    final sinY = sin(rotY);
    final x1 = x * cosY - y * sinY;
    final y1 = x * sinY + y * cosY;
    final z1 = z;

    // Rotate around X axis (latitude rotation)
    final cosX = cos(rotX);
    final sinX = sin(rotX);
    final x2 = x1;
    final y2 = y1 * cosX - z1 * sinX;
    final z2 = y1 * sinX + z1 * cosX;

    // Back-face cull
    if (x2 < 0) return null;

    return [
      centerX + y2 * radius,
      centerY - z2 * radius,
    ];
  }

  /// Converts screen tap position to lat/lon on the globe.
  /// Returns null if tap is outside the globe circle.
  static List<double>? screenToLatLon(
    double tapX, double tapY,
    double centerX, double centerY, double radius,
    double rotY, double rotX,
  ) {
    final dx = (tapX - centerX) / radius;
    final dy = -(tapY - centerY) / radius;

    if (dx * dx + dy * dy > 1.0) return null;

    final dz = sqrt(1.0 - dx * dx - dy * dy);

    // Screen coords map to rotated sphere: y2=sx, z2=sy, x2=depth
    final sx = dx;
    final sy = dy;
    final depth = dz;

    // Undo X rotation
    final cosX = cos(-rotX);
    final sinX = sin(-rotX);
    final x1 = depth;
    final y1u = sx * cosX + sy * sinX;
    final z1 = -sx * sinX + sy * cosX;

    // Undo Y rotation: x1=x*cosY - y*sinY, y1=x*sinY + y*cosY
    final cosY = cos(-rotY);
    final sinY = sin(-rotY);
    final x0 = x1 * cosY - y1u * sinY;
    final y0 = x1 * sinY + y1u * cosY;
    final z0 = z1;

    final lat = asin(z0.clamp(-1.0, 1.0)) * 180 / pi;
    final lon = atan2(y0, x0) * 180 / pi;

    return [lat, lon];
  }

  /// Point-in-polygon test using ray casting algorithm.
  /// Points are [lat, lon] pairs.
  static bool pointInPolygon(double lat, double lon, List<List<double>> polygon) {
    bool inside = false;
    int j = polygon.length - 1;

    for (int i = 0; i < polygon.length; i++) {
      final yi = polygon[i][0]; // lat
      final xi = polygon[i][1]; // lon
      final yj = polygon[j][0];
      final xj = polygon[j][1];

      if (((yi > lat) != (yj > lat)) &&
          (lon < (xj - xi) * (lat - yi) / (yj - yi) + xi)) {
        inside = !inside;
      }
      j = i;
    }
    return inside;
  }

  /// Special handling for Antarctica (wraps around the pole).
  static bool isInAntarctica(double lat) {
    return lat < -60.0;
  }

  /// Find which continent a lat/lon belongs to.
  static String? findContinent(
    double lat, double lon, List<ContinentHitZone> zones,
  ) {
    // Special case: Antarctica is defined by latitude threshold
    if (isInAntarctica(lat)) return 'antarctica';

    for (final zone in zones) {
      if (zone.id == 'antarctica') continue;
      if (pointInPolygon(lat, lon, zone.polygon)) {
        return zone.id;
      }
    }
    return null; // Ocean
  }
}

class ContinentHitZone {
  final String id;
  final List<List<double>> polygon;

  const ContinentHitZone({required this.id, required this.polygon});
}
