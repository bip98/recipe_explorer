/// One meal (recipe) from TheMealDB.
///
/// Some endpoints return only a short version of a meal:
/// filter.php gives just idMeal, strMeal and strMealThumb.
/// lookup.php, search.php and random.php give the full recipe.
/// That is why category, area, instructions and youtubeUrl can be null,
/// and ingredients can be empty.
class Meal {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String? category;
  final String? area;
  final String? instructions;
  final String? youtubeUrl;

  /// Each item is "measure ingredient", for example "3/4 cup soy sauce".
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category,
    this.area,
    this.instructions,
    this.youtubeUrl,
    this.ingredients = const [],
  });

  /// Turns one JSON object from the API into a Meal object.
  factory Meal.fromJson(Map<String, dynamic> json) {
    // The API does not send a list of ingredients. It sends 20 separate
    // fields: strIngredient1..strIngredient20 and strMeasure1..strMeasure20.
    // Unused fields are empty strings or null, so we keep only real ones.
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        ingredients.add('${measure ?? ''} $name'.trim());
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumbnailUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'],
      area: json['strArea'],
      instructions: json['strInstructions'],
      youtubeUrl: json['strYoutube'],
      ingredients: ingredients,
    );
  }

  /// Turns the meal into JSON so we can save it in shared_preferences.
  /// For favorites we only need the short version (id, name, picture),
  /// because the detail screen loads the full recipe again with lookup.php.
  /// The keys are the same as the API keys, so Meal.fromJson can read it back.
  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnailUrl,
    };
  }
}
