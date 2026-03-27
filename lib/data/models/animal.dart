import 'package:equatable/equatable.dart';

class Animal extends Equatable {
  final String id;
  final String name;
  final String continentId;
  final String species;
  final List<String> facts;
  final double mapX;
  final double mapY;
  final String? modelAsset;
  final String? thumbnailAsset;
  final String voiceLabel;
  final String? habitatNote;

  const Animal({
    required this.id,
    required this.name,
    required this.continentId,
    required this.species,
    required this.facts,
    required this.mapX,
    required this.mapY,
    this.modelAsset,
    this.thumbnailAsset,
    required this.voiceLabel,
    this.habitatNote,
  });

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: json['id'] as String,
      name: json['name'] as String,
      continentId: json['continentId'] as String,
      species: json['species'] as String,
      facts: (json['facts'] as List).map((f) => f as String).toList(),
      mapX: (json['mapX'] as num).toDouble(),
      mapY: (json['mapY'] as num).toDouble(),
      modelAsset: json['modelAsset'] as String?,
      thumbnailAsset: json['thumbnailAsset'] as String?,
      voiceLabel: json['voiceLabel'] as String,
      habitatNote: json['habitatNote'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'continentId': continentId,
        'species': species,
        'facts': facts,
        'mapX': mapX,
        'mapY': mapY,
        'modelAsset': modelAsset,
        'thumbnailAsset': thumbnailAsset,
        'voiceLabel': voiceLabel,
        'habitatNote': habitatNote,
      };

  @override
  List<Object?> get props => [id];
}
