import 'package:flutter_test/flutter_test.dart';
import 'package:kid_globe/core/utils/geo_utils.dart';

void main() {
  group('GeoUtils', () {
    group('latLonToSphere', () {
      test('converts equator/prime meridian to (1,0,0)', () {
        final result = GeoUtils.latLonToSphere(0, 0);
        expect(result[0], closeTo(1.0, 0.001));
        expect(result[1], closeTo(0.0, 0.001));
        expect(result[2], closeTo(0.0, 0.001));
      });

      test('converts north pole to (0,0,1)', () {
        final result = GeoUtils.latLonToSphere(90, 0);
        expect(result[0], closeTo(0.0, 0.001));
        expect(result[1], closeTo(0.0, 0.001));
        expect(result[2], closeTo(1.0, 0.001));
      });

      test('converts south pole to (0,0,-1)', () {
        final result = GeoUtils.latLonToSphere(-90, 0);
        expect(result[0], closeTo(0.0, 0.001));
        expect(result[1], closeTo(0.0, 0.001));
        expect(result[2], closeTo(-1.0, 0.001));
      });
    });

    group('pointInPolygon', () {
      test('detects point inside simple polygon', () {
        final polygon = [
          [0.0, 0.0],
          [0.0, 10.0],
          [10.0, 10.0],
          [10.0, 0.0],
        ];
        expect(GeoUtils.pointInPolygon(5, 5, polygon), true);
      });

      test('detects point outside simple polygon', () {
        final polygon = [
          [0.0, 0.0],
          [0.0, 10.0],
          [10.0, 10.0],
          [10.0, 0.0],
        ];
        expect(GeoUtils.pointInPolygon(15, 5, polygon), false);
      });

      test('detects point outside on other side', () {
        final polygon = [
          [0.0, 0.0],
          [0.0, 10.0],
          [10.0, 10.0],
          [10.0, 0.0],
        ];
        expect(GeoUtils.pointInPolygon(5, -5, polygon), false);
      });
    });

    group('isInAntarctica', () {
      test('returns true for south polar region', () {
        expect(GeoUtils.isInAntarctica(-75), true);
        expect(GeoUtils.isInAntarctica(-90), true);
      });

      test('returns false for equator', () {
        expect(GeoUtils.isInAntarctica(0), false);
      });

      test('returns false for just above threshold', () {
        expect(GeoUtils.isInAntarctica(-55), false);
      });
    });

    group('findContinent', () {
      final zones = [
        ContinentHitZone(
          id: 'test_continent',
          polygon: [
            [0.0, 0.0],
            [0.0, 30.0],
            [30.0, 30.0],
            [30.0, 0.0],
          ],
        ),
        const ContinentHitZone(id: 'antarctica', polygon: []),
      ];

      test('finds continent for point inside polygon', () {
        final result = GeoUtils.findContinent(15, 15, zones);
        expect(result, 'test_continent');
      });

      test('returns null for ocean (no match)', () {
        final result = GeoUtils.findContinent(50, 50, zones);
        expect(result, null);
      });

      test('returns antarctica for very southern latitudes', () {
        final result = GeoUtils.findContinent(-80, 0, zones);
        expect(result, 'antarctica');
      });
    });

    group('screenToLatLon', () {
      test('returns null for tap outside globe', () {
        final result = GeoUtils.screenToLatLon(
          0, 0, // tap at top-left
          200, 200, 150, // center and radius
          0, 0, // no rotation
        );
        expect(result, null);
      });

      test('returns valid coordinates for center tap with no rotation', () {
        final result = GeoUtils.screenToLatLon(
          200, 200, // center tap
          200, 200, 150, // center and radius
          0, 0, // no rotation
        );
        expect(result, isNotNull);
        expect(result![0], closeTo(0.0, 1.0)); // near equator
        expect(result[1], closeTo(0.0, 1.0)); // near prime meridian
      });
    });

    group('projectOrthographic', () {
      test('projects front-facing point', () {
        final result = GeoUtils.projectOrthographic(
          1, 0, 0, // front of sphere
          0, 0, // no rotation
          200, 200, 150, // center and radius
        );
        expect(result, isNotNull);
        expect(result![0], closeTo(200, 0.1)); // center X
        expect(result[1], closeTo(200, 0.1)); // center Y
      });

      test('returns null for back-facing point', () {
        final result = GeoUtils.projectOrthographic(
          -1, 0, 0, // back of sphere
          0, 0,
          200, 200, 150,
        );
        expect(result, null);
      });
    });
  });
}
