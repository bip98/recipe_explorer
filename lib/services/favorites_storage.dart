import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Saves favorite meals on the device with shared_preferences,
/// so they are still there after the app is closed and opened again.
///
/// shared_preferences can only store simple types, so each meal is turned
/// into a JSON string and we store a `List<String>`.
class FavoritesStorage {
  static const String _key = 'favorite_meals';

  /// Reads all saved favorites. Returns an empty list if there are none.
  Future<List<Meal>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> saved = prefs.getStringList(_key) ?? [];

    final meals = <Meal>[];
    for (final text in saved) {
      try {
        meals.add(Meal.fromJson(jsonDecode(text)));
      } catch (e) {
        // Skip a broken entry instead of crashing the app.
      }
    }
    return meals;
  }

  /// Writes the whole list of favorites, replacing the old one.
  Future<void> _saveFavorites(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> texts = meals
        .map((meal) => jsonEncode(meal.toJson()))
        .toList();
    await prefs.setStringList(_key, texts);
  }

  /// True if a meal with this id is saved.
  Future<bool> isFavorite(String mealId) async {
    final meals = await loadFavorites();
    return meals.any((meal) => meal.id == mealId);
  }

  /// Adds the meal if it is not saved yet, otherwise removes it.
  /// Returns true if the meal is a favorite after the call.
  Future<bool> toggleFavorite(Meal meal) async {
    final meals = await loadFavorites();
    final bool alreadySaved = meals.any((m) => m.id == meal.id);

    if (alreadySaved) {
      meals.removeWhere((m) => m.id == meal.id);
    } else {
      meals.add(meal);
    }
    await _saveFavorites(meals);
    return !alreadySaved;
  }

  /// Removes one meal from favorites (used by the Favorites screen).
  Future<void> removeFavorite(String mealId) async {
    final meals = await loadFavorites();
    meals.removeWhere((m) => m.id == mealId);
    await _saveFavorites(meals);
  }
}
