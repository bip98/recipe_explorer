import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// Thrown when a request fails. [message] is short and readable,
/// so the screens can show it to the user directly.
class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

/// All calls to TheMealDB live in this one class.
/// The widgets never call http themselves: they ask MealApi for data.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// The http client that sends the requests.
  /// The app uses a normal client. Tests can pass a fake (mock) client.
  final http.Client _client;

  MealApi({http.Client? client}) : _client = client ?? http.Client();

  /// Sends a GET request to baseUrl + [path] and returns the decoded JSON.
  /// Every public method below uses this helper, so error handling is
  /// written only once.
  Future<Map<String, dynamic>> _getJson(String path) async {
    final http.Response response;
    try {
      response = await _client
          .get(Uri.parse('$baseUrl$path'))
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      // No internet, DNS error, timeout, ...
      throw ApiException(
        'Could not connect to the recipe server. '
        'Please check your internet connection.',
      );
    }

    if (response.statusCode != 200) {
      throw ApiException(
        'The server returned an error (code ${response.statusCode}).',
      );
    }

    try {
      // Decode the bytes as UTF-8 so letters like "é" in recipe names
      // are shown correctly.
      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } catch (e) {
      throw ApiException('The server sent data we could not read.');
    }
  }

  /// Reads the "meals" list from a response.
  /// When nothing is found the API sends {"meals": null}, not an empty list,
  /// so we check for null and return an empty list instead.
  List<Meal> _parseMeals(Map<String, dynamic> data) {
    final List? list = data['meals'];
    if (list == null) {
      return [];
    }
    return list.map((json) => Meal.fromJson(json)).toList();
  }

  /// Home screen: all categories. Endpoint: /categories.php
  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('/categories.php');
    final List? list = data['categories'];
    if (list == null) {
      return [];
    }
    return list.map((json) => Category.fromJson(json)).toList();
  }

  /// Meal list screen: meals in one category. Endpoint: /filter.php?c=Seafood
  /// These meals only have id, name and thumbnail.
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _getJson(
      '/filter.php?c=${Uri.encodeQueryComponent(category)}',
    );
    return _parseMeals(data);
  }

  /// Detail screen: the full recipe. Endpoint: /lookup.php?i=52772
  /// Returns null when no meal has this id.
  Future<Meal?> fetchMealDetail(String id) async {
    final data = await _getJson(
      '/lookup.php?i=${Uri.encodeQueryComponent(id)}',
    );
    final meals = _parseMeals(data);
    return meals.isEmpty ? null : meals.first;
  }

  /// Search screen: meals whose name contains [name].
  /// Endpoint: /search.php?s=chicken
  Future<List<Meal>> searchMeals(String name) async {
    final data = await _getJson(
      '/search.php?s=${Uri.encodeQueryComponent(name)}',
    );
    return _parseMeals(data);
  }

  /// Bonus: one random meal with the full recipe. Endpoint: /random.php
  Future<Meal?> fetchRandomMeal() async {
    final data = await _getJson('/random.php');
    final meals = _parseMeals(data);
    return meals.isEmpty ? null : meals.first;
  }

  /// Bonus: names of all areas (countries). Endpoint: /list.php?a=list
  /// The response looks like {"meals": [{"strArea": "American"}, ...]}.
  Future<List<String>> fetchAreas() async {
    final data = await _getJson('/list.php?a=list');
    final List? list = data['meals'];
    if (list == null) {
      return [];
    }
    return list
        .map((json) => (json['strArea'] ?? '').toString())
        .where((area) => area.isNotEmpty)
        .toList();
  }

  /// Bonus: meals from one area. Endpoint: /filter.php?a=Italian
  Future<List<Meal>> fetchMealsByArea(String area) async {
    final data = await _getJson(
      '/filter.php?a=${Uri.encodeQueryComponent(area)}',
    );
    return _parseMeals(data);
  }
}
