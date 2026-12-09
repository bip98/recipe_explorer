import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/status_views.dart';

/// Shows the full recipe of one meal.
///
/// It receives only the meal id (and the name for the app bar) from the
/// previous screen, then loads the full recipe with lookup.php, because
/// filter.php does not send the ingredients and instructions.
class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final String mealName;
  final MealApi api;

  MealDetailScreen({
    super.key,
    required this.mealId,
    required this.mealName,
    MealApi? api,
  }) : api = api ?? MealApi();

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final FavoritesStorage _favoritesStorage = FavoritesStorage();

  Meal? _meal;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadMeal();
    _loadFavoriteState();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final meal = await widget.api.fetchMealDetail(widget.mealId);
      if (!mounted) return; // the user left the screen while loading
      setState(() {
        _meal = meal;
        _isLoading = false;
        if (meal == null) {
          _errorMessage = 'This recipe could not be found.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFavoriteState() async {
    final isFavorite = await _favoritesStorage.isFavorite(widget.mealId);
    if (!mounted) return;
    setState(() {
      _isFavorite = isFavorite;
    });
  }

  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null) return;

    final isFavorite = await _favoritesStorage.toggleFavorite(meal);
    if (!mounted) return;
    setState(() {
      _isFavorite = isFavorite;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorite
              ? '${meal.name} added to favorites'
              : '${meal.name} removed from favorites',
        ),
      ),
    );
  }

  /// Bonus: opens the recipe video in the YouTube app or the browser.
  Future<void> _openVideo(String url) async {
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealName),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
            // Disabled (null) until the recipe has loaded.
            onPressed: _meal == null ? null : _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadMeal);
    }

    final meal = _meal!;
    final textTheme = Theme.of(context).textTheme;
    final youtubeUrl = meal.youtubeUrl;

    return ListView(
      children: [
        // Meal picture
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Image.network(
            meal.thumbnailUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.restaurant, size: 80)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal.name, style: textTheme.headlineSmall),
              const SizedBox(height: 8),

              // Category and area (country)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.category, size: 18),
                    label: Text('Category: ${meal.category ?? 'Unknown'}'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.public, size: 18),
                    label: Text('Area: ${meal.area ?? 'Unknown'}'),
                  ),
                ],
              ),

              // Bonus: YouTube button, only if the meal has a video
              if (youtubeUrl != null && youtubeUrl.isNotEmpty) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openVideo(youtubeUrl),
                  icon: const Icon(Icons.play_circle),
                  label: const Text('Watch on YouTube'),
                ),
              ],

              const SizedBox(height: 24),
              Text('Ingredients', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              if (meal.ingredients.isEmpty)
                const Text('No ingredients listed.')
              else
                for (final ingredient in meal.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(ingredient)),
                      ],
                    ),
                  ),

              const SizedBox(height: 24),
              Text('Instructions', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                meal.instructions ?? 'No instructions available.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}
