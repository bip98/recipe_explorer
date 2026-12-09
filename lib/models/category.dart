/// One meal category from TheMealDB, for example "Seafood" or "Dessert".
///
/// The data comes from the endpoint /categories.php.
class Category {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String description;

  Category({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.description,
  });

  /// Turns one JSON object from the API into a Category object.
  /// We use `?? ''` so that a missing field never crashes the app.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory'] ?? '',
      name: json['strCategory'] ?? '',
      thumbnailUrl: json['strCategoryThumb'] ?? '',
      description: json['strCategoryDescription'] ?? '',
    );
  }
}
