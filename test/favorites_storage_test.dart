import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/favorites_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    // Start every test with empty, in-memory shared_preferences.
    SharedPreferences.setMockInitialValues({});
  });

  final meal = Meal(id: '1', name: 'Soup', thumbnailUrl: 'https://x/soup.jpg');

  test('toggleFavorite adds and then removes a meal', () async {
    final storage = FavoritesStorage();

    expect(await storage.toggleFavorite(meal), isTrue);
    expect(await storage.isFavorite('1'), isTrue);
    expect((await storage.loadFavorites()).single.name, 'Soup');

    expect(await storage.toggleFavorite(meal), isFalse);
    expect(await storage.isFavorite('1'), isFalse);
  });

  test('favorites are read back by a new storage object', () async {
    await FavoritesStorage().toggleFavorite(meal);
    // A new object reads the same saved data, like after an app restart.
    final favorites = await FavoritesStorage().loadFavorites();
    expect(favorites.map((m) => m.id), ['1']);
  });
}
