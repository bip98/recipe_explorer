import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/services/meal_api.dart';

import 'fake_api.dart';

void main() {
  test('fetchCategories returns Category objects', () async {
    final categories = await createFakeApi().fetchCategories();
    expect(categories.length, 2);
    expect(categories.first.name, 'Beef');
  });

  test('searchMeals returns an empty list when the API sends null', () async {
    final meals = await createFakeApi().searchMeals('nothing-like-this');
    expect(meals, isEmpty);
  });

  test('fetchMealDetail returns the full recipe', () async {
    final meal = await createFakeApi().fetchMealDetail('52772');
    expect(meal, isNotNull);
    expect(meal!.instructions, 'Preheat oven to 350° F.');
  });

  test('fetchAreas returns area names', () async {
    expect(await createFakeApi().fetchAreas(), ['Italian', 'Japanese']);
  });

  test('a network failure becomes a readable ApiException', () async {
    expect(
      () => createFakeApi(failing: true).fetchCategories(),
      throwsA(isA<ApiException>()),
    );
  });
}
