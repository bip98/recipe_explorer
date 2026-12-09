import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_views.dart';
import 'meal_detail_screen.dart';

/// Favorites tab: all meals the user saved with the heart button.
/// The list is read from shared_preferences, so it survives an app restart.
class FavoritesScreen extends StatefulWidget {
  final MealApi api;

  FavoritesScreen({super.key, MealApi? api}) : api = api ?? MealApi();

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _storage = FavoritesStorage();

  List<Meal> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await _storage.loadFavorites();
    if (!mounted) return;
    setState(() {
      _favorites = favorites;
      _isLoading = false;
    });
  }

  Future<void> _openMeal(Meal meal) async {
    // Wait until the user comes back from the detail screen,
    // because they may have removed the meal from favorites there.
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(
          mealId: meal.id,
          mealName: meal.name,
          api: widget.api,
        ),
      ),
    );
    _loadFavorites();
  }

  Future<void> _removeMeal(Meal meal) async {
    await _storage.removeFavorite(meal.id);
    await _loadFavorites();
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${meal.name} removed from favorites')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_favorites.isEmpty) {
      return const EmptyView(
        icon: Icons.favorite_border,
        message: 'No favorites yet.\nTap the heart on a recipe to save it.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: _favorites.length,
      itemBuilder: (context, index) {
        final meal = _favorites[index];
        return MealCard(
          meal: meal,
          onTap: () => _openMeal(meal),
          trailing: IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () => _removeMeal(meal),
          ),
        );
      },
    );
  }
}
