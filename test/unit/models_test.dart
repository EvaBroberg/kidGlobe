import 'package:flutter_test/flutter_test.dart';
import 'package:kid_globe/data/models/continent.dart';
import 'package:kid_globe/data/models/animal.dart';

void main() {
  group('Continent model', () {
    test('parses from JSON correctly', () {
      final json = {
        'id': 'africa',
        'name': 'Africa',
        'description': 'Test description',
        'centerLat': 0.0,
        'centerLon': 20.0,
        'boundaryPolygon': [
          [10.0, 20.0],
          [30.0, 40.0],
        ],
      };

      final continent = Continent.fromJson(json);
      expect(continent.id, 'africa');
      expect(continent.name, 'Africa');
      expect(continent.centerLat, 0.0);
      expect(continent.centerLon, 20.0);
      expect(continent.boundaryPolygon.length, 2);
    });

    test('roundtrips through JSON', () {
      final continent = const Continent(
        id: 'asia',
        name: 'Asia',
        description: 'Largest continent',
        centerLat: 35.0,
        centerLon: 90.0,
        boundaryPolygon: [
          [10.0, 45.0],
          [70.0, 180.0],
        ],
      );

      final json = continent.toJson();
      final restored = Continent.fromJson(json);
      expect(restored, continent);
    });

    test('equality based on id', () {
      const c1 = Continent(
        id: 'europe',
        name: 'Europe',
        description: 'D1',
        centerLat: 50,
        centerLon: 15,
        boundaryPolygon: [],
      );
      const c2 = Continent(
        id: 'europe',
        name: 'Europe Modified',
        description: 'D2',
        centerLat: 50,
        centerLon: 15,
        boundaryPolygon: [],
      );
      expect(c1, c2);
    });
  });

  group('Animal model', () {
    test('parses from JSON correctly', () {
      final json = {
        'id': 'african_lion',
        'name': 'Lion',
        'continentId': 'africa',
        'species': 'Panthera leo',
        'facts': ['Fact 1', 'Fact 2'],
        'mapX': 0.5,
        'mapY': 0.4,
        'modelAsset': null,
        'thumbnailAsset': null,
        'voiceLabel': 'Lion',
        'habitatNote': 'African savannas',
      };

      final animal = Animal.fromJson(json);
      expect(animal.id, 'african_lion');
      expect(animal.name, 'Lion');
      expect(animal.continentId, 'africa');
      expect(animal.facts.length, 2);
      expect(animal.mapX, 0.5);
      expect(animal.voiceLabel, 'Lion');
    });

    test('roundtrips through JSON', () {
      const animal = Animal(
        id: 'tiger',
        name: 'Tiger',
        continentId: 'asia',
        species: 'Panthera tigris',
        facts: ['Big cat', 'Loves water'],
        mapX: 0.6,
        mapY: 0.5,
        voiceLabel: 'Tiger',
        habitatNote: 'Asian forests',
      );

      final json = animal.toJson();
      final restored = Animal.fromJson(json);
      expect(restored, animal);
    });
  });
}
