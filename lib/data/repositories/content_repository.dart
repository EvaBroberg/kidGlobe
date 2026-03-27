import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/continent.dart';
import '../models/animal.dart';
import '../../core/logging/app_logger.dart';

class ContentRepository {
  static const String _tag = 'ContentRepo';

  List<Continent>? _continents;
  List<Animal>? _animals;

  Future<List<Continent>> loadContinents() async {
    if (_continents != null) return _continents!;
    AppLogger.info(_tag, 'Loading continents from assets');
    final jsonStr = await rootBundle.loadString('assets/data/continents.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    _continents = jsonList.map((j) => Continent.fromJson(j)).toList();
    AppLogger.info(_tag, 'Loaded ${_continents!.length} continents');
    return _continents!;
  }

  Future<List<Animal>> loadAnimals() async {
    if (_animals != null) return _animals!;
    AppLogger.info(_tag, 'Loading animals from assets');
    final jsonStr = await rootBundle.loadString('assets/data/animals.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    _animals = jsonList.map((j) => Animal.fromJson(j)).toList();
    AppLogger.info(_tag, 'Loaded ${_animals!.length} animals');
    return _animals!;
  }

  Future<List<Animal>> getAnimalsForContinent(String continentId) async {
    final animals = await loadAnimals();
    return animals.where((a) => a.continentId == continentId).toList();
  }

  Future<Continent?> getContinentById(String id) async {
    final continents = await loadContinents();
    try {
      return continents.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository();
});

final continentsProvider = FutureProvider<List<Continent>>((ref) {
  return ref.watch(contentRepositoryProvider).loadContinents();
});

final animalsForContinentProvider =
    FutureProvider.family<List<Animal>, String>((ref, continentId) {
  return ref.watch(contentRepositoryProvider).getAnimalsForContinent(continentId);
});

final continentProvider =
    FutureProvider.family<Continent?, String>((ref, id) {
  return ref.watch(contentRepositoryProvider).getContinentById(id);
});
