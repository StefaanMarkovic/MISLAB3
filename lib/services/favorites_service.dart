import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();
  static const String _key = 'favorite_meals';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  final Map<String, MealSummary> _favorites = {};

  List<MealSummary> get meals => List.unmodifiable(_favorites.values);

  bool isFavorite(String mealId) => _favorites.containsKey(mealId);

  Future<void> load() async {
    final stored = await _preferences.getString(_key);
    if (stored == null) return;

    final decoded = jsonDecode(stored);
    if (decoded is! List) return;

    _favorites.clear();
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final meal = MealSummary.fromJson(item);
        if (meal.id.isNotEmpty) {
          _favorites[meal.id] = meal;
        }
      }
    }
    notifyListeners();
  }

  Future<void> toggle(MealSummary meal) async {
    final updated = Map<String, MealSummary>.of(_favorites);

    if (updated.containsKey(meal.id)) {
      updated.remove(meal.id);
    } else {
      updated[meal.id] = meal;
    }

    final data = updated.values.map((item) => {
      'idMeal': item.id,
      'strMeal': item.name,
      'strMealThumb': item.imageUrl,
      'strCategory': item.category,
    }).toList();

    await _preferences.setString(_key, jsonEncode(data));

    _favorites
      ..clear()
      ..addAll(updated);
    notifyListeners();
  }
}