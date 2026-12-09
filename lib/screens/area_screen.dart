import 'package:material_ui/material_ui.dart';

import '../services/meal_api.dart';
import '../widgets/status_views.dart';
import 'meal_list_screen.dart';

/// Bonus: a list of all areas (countries). Tapping one shows its meals.
class AreaScreen extends StatefulWidget {
  final MealApi api;

  AreaScreen({super.key, MealApi? api}) : api = api ?? MealApi();

  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  List<String> _areas = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    await _fetchAreas();
  }

  Future<void> _fetchAreas() async {
    try {
      final areas = await widget.api.fetchAreas();
      if (!mounted) return;
      setState(() {
        _areas = areas;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Browse by country')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadAreas);
    }
    if (_areas.isEmpty) {
      return const EmptyView(icon: Icons.public, message: 'No areas found.');
    }

    return RefreshIndicator(
      onRefresh: _fetchAreas,
      child: ListView.separated(
        itemCount: _areas.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final area = _areas[index];
          return ListTile(
            leading: const Icon(Icons.flag),
            title: Text(area),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MealListScreen(area: area, api: widget.api),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
