import 'package:material_ui/material_ui.dart';

import 'app_info.dart';
import 'screens/about_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'services/meal_api.dart';
import 'services/settings_storage.dart';

void main() {
  runApp(RecipeApp());
}

/// The root of the app. It is a StatefulWidget because it remembers
/// whether dark mode is on (bonus feature).
class RecipeApp extends StatefulWidget {
  /// One MealApi for the whole app. Tests can pass a fake one.
  final MealApi api;

  RecipeApp({super.key, MealApi? api}) : api = api ?? MealApi();

  @override
  State<RecipeApp> createState() => _RecipeAppState();
}

class _RecipeAppState extends State<RecipeApp> {
  final SettingsStorage _settings = SettingsStorage();
  bool _isDarkMode = false;

  /// The main color of the app. Every other color is made from it.
  static const Color _seedColor = Color(0xFFE65100); // deep orange

  @override
  void initState() {
    super.initState();
    _loadDarkMode();
  }

  Future<void> _loadDarkMode() async {
    final isDark = await _settings.loadDarkMode();
    if (!mounted) return;
    setState(() {
      _isDarkMode = isDark;
    });
  }

  void _setDarkMode(bool isDark) {
    setState(() {
      _isDarkMode = isDark;
    });
    _settings.saveDarkMode(isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
        appBarTheme: const AppBarTheme(
          backgroundColor: _seedColor,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainShell(
        api: widget.api,
        isDarkMode: _isDarkMode,
        onDarkModeChanged: _setDarkMode,
      ),
    );
  }
}

/// The screen with the app bar and the bottom navigation bar.
/// It shows one of the three tabs: Home, Search or Favorites.
class MainShell extends StatefulWidget {
  final MealApi api;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  const MainShell({
    super.key,
    required this.api,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// 0 = Home, 1 = Search, 2 = Favorites
  int _selectedIndex = 0;

  Widget _buildTab() {
    switch (_selectedIndex) {
      case 1:
        return SearchScreen(api: widget.api);
      case 2:
        // Built again every time the tab is opened, so the list is fresh.
        return FavoritesScreen(api: widget.api);
      default:
        return HomeScreen(api: widget.api);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppInfo.appName),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.onDarkModeChanged(!widget.isDarkMode),
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: _buildTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
