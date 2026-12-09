import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_views.dart';
import 'meal_detail_screen.dart';

/// Shows a list of meals, either from one category (required feature)
/// or from one area / country (bonus feature).
/// Give exactly one of [category] or [area].
class MealListScreen extends StatefulWidget {
  final String? category;
  final String? area;
  final MealApi api;

  MealListScreen({super.key, this.category, this.area, MealApi? api})
      : api = api ?? MealApi();

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;

  /// The title of the app bar: the category or area name.
  String get _title => widget.category ?? widget.area ?? 'Meals';

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    await _fetchMeals();
  }

  /// Used by pull-to-refresh: the RefreshIndicator shows its own spinner,
  /// so we do not switch to the full-screen loading view.
  Future<void> _fetchMeals() async {
    try {
      final List<Meal> meals;
      if (widget.category != null) {
        meals = await widget.api.fetchMealsByCategory(widget.category!);
      } else {
        meals = await widget.api.fetchMealsByArea(widget.area!);
      }
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(
          mealId: meal.id,
          mealName: meal.name,
          api: widget.api,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadMeals);
    }
    if (_meals.isEmpty) {
      return const EmptyView(
        icon: Icons.no_meals,
        message: 'No meals found here.',
      );
    }

    // Bonus: pull down to refresh the list.
    return RefreshIndicator(
      onRefresh: _fetchMeals,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: _meals.length,
        itemBuilder: (context, index) {
          final meal = _meals[index];
          return MealCard(meal: meal, onTap: () => _openMeal(meal));
        },
      ),
    );
  }
}
