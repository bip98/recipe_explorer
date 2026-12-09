import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_views.dart';
import 'meal_detail_screen.dart';

/// Search tab: the user types a meal name and sees the matching meals.
class SearchScreen extends StatefulWidget {
  final MealApi api;

  SearchScreen({super.key, MealApi? api}) : api = api ?? MealApi();

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  List<Meal> _results = [];
  bool _isLoading = false;
  String? _errorMessage;

  /// The text of the last search, or null if the user has not searched yet.
  String? _lastQuery;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type a meal name first.')),
      );
      return;
    }

    FocusScope.of(context).unfocus(); // hide the keyboard
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _lastQuery = query;
    });

    try {
      final results = await widget.api.searchMeals(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _results = [];
      _errorMessage = null;
      _lastQuery = null;
    });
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Search meals, e.g. chicken',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.clear),
                onPressed: _clear,
              ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _search);
    }
    if (_lastQuery == null) {
      return const EmptyView(
        icon: Icons.manage_search,
        message: 'Type a meal name and press search.',
      );
    }
    if (_results.isEmpty) {
      return EmptyView(
        icon: Icons.search_off,
        message: 'No meals found for "$_lastQuery".\nTry another name.',
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final meal = _results[index];
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }
}
