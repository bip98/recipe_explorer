import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

import 'fake_api.dart';

void main() {
  test('Category.fromJson reads all fields', () {
    final category = Category.fromJson(fakeCategories['categories'][0]);
    expect(category.id, '1');
    expect(category.name, 'Beef');
    expect(category.thumbnailUrl, 'https://example.com/beef.png');
  });

  test('Meal.fromJson keeps only the non-empty ingredients', () {
    final meal = Meal.fromJson(fakeTeriyaki);
    expect(meal.name, 'Teriyaki Chicken Casserole');
    expect(meal.category, 'Chicken');
    expect(meal.area, 'Japanese');
    expect(meal.ingredients, ['3/4 cup soy sauce', '1/2 cup water']);
  });

  test('Meal.fromJson works with the short filter.php data', () {
    final meal = Meal.fromJson({
      'idMeal': '1',
      'strMeal': 'Soup',
      'strMealThumb': 'https://example.com/soup.jpg',
    });
    expect(meal.category, isNull);
    expect(meal.ingredients, isEmpty);
  });

  test('Meal.toJson can be read back with Meal.fromJson', () {
    final meal = Meal.fromJson(fakeTeriyaki);
    final copy = Meal.fromJson(meal.toJson());
    expect(copy.id, meal.id);
    expect(copy.name, meal.name);
    expect(copy.thumbnailUrl, meal.thumbnailUrl);
  });
}
