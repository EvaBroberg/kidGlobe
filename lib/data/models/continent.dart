import 'package:equatable/equatable.dart';

class Continent extends Equatable {
  final String id;
  final String name;
  final String description;
  final double centerLat;
  final double centerLon;
  final List<List<double>> boundaryPolygon;

  const Continent({
    required this.id,
    required this.name,
    required this.description,
    required this.centerLat,
    required this.centerLon,
    required this.boundaryPolygon,
  });

  factory Continent.fromJson(Map<String, dynamic> json) {
    return Continent(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      centerLat: (json['centerLat'] as num).toDouble(),
      centerLon: (json['centerLon'] as num).toDouble(),
      boundaryPolygon: (json['boundaryPolygon'] as List)
          .map((p) => (p as List).map((v) => (v as num).toDouble()).toList())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'centerLat': centerLat,
        'centerLon': centerLon,
        'boundaryPolygon': boundaryPolygon,
      };

  @override
  List<Object?> get props => [id];
}
