import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipe_explorer/services/meal_api.dart';

/// Small fake responses that look like TheMealDB's real JSON.
const Map<String, dynamic> fakeCategories = {
  'categories': [
    {
      'idCategory': '1',
      'strCategory': 'Beef',
      'strCategoryThumb': 'https://example.com/beef.png',
      'strCategoryDescription': 'Beef dishes',
    },
    {
      'idCategory': '2',
      'strCategory': 'Seafood',
      'strCategoryThumb': 'https://example.com/seafood.png',
      'strCategoryDescription': 'Fish and more',
    },
  ],
};

const Map<String, dynamic> fakeTeriyaki = {
  'idMeal': '52772',
  'strMeal': 'Teriyaki Chicken Casserole',
  'strCategory': 'Chicken',
  'strArea': 'Japanese',
  'strInstructions': 'Preheat oven to 350° F.',
  'strMealThumb': 'https://example.com/teriyaki.jpg',
  'strYoutube': 'https://www.youtube.com/watch?v=4aZr5hZXP_s',
  'strIngredient1': 'soy sauce',
  'strMeasure1': '3/4 cup',
  'strIngredient2': 'water',
  'strMeasure2': '1/2 cup',
  'strIngredient3': '',
  'strMeasure3': ' ',
  'strIngredient4': null,
  'strMeasure4': null,
};

/// A MealApi whose http client never touches the internet.
/// If [failing] is true, every request fails like when there is no internet.
MealApi createFakeApi({bool failing = false}) {
  final client = MockClient((http.Request request) async {
    if (failing) {
      throw http.ClientException('No internet');
    }
    final path = request.url.path;
    final query = request.url.queryParameters;

    if (path.endsWith('/categories.php')) {
      return _json(fakeCategories);
    }
    if (path.endsWith('/search.php')) {
      if (query['s'] == 'teriyaki') {
        return _json({
          'meals': [fakeTeriyaki],
        });
      }
      return _json({'meals': null});
    }
    if (path.endsWith('/lookup.php') || path.endsWith('/random.php')) {
      return _json({
        'meals': [fakeTeriyaki],
      });
    }
    if (path.endsWith('/filter.php')) {
      return _json({
        'meals': [
          {
            'idMeal': '52772',
            'strMeal': 'Teriyaki Chicken Casserole',
            'strMealThumb': 'https://example.com/teriyaki.jpg',
          },
        ],
      });
    }
    if (path.endsWith('/list.php')) {
      return _json({
        'meals': [
          {'strArea': 'Italian'},
          {'strArea': 'Japanese'},
        ],
      });
    }
    return http.Response('Not found', 404);
  });
  return MealApi(client: client);
}

/// Builds a 200 OK response with a UTF-8 JSON body, like the real server.
http.Response _json(Object data) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(data)),
    200,
    headers: {'content-type': 'application/json'},
  );
}
