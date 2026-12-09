import 'package:shared_preferences/shared_preferences.dart';

/// Bonus: remembers whether the user turned on dark mode.
class SettingsStorage {
  static const String _darkModeKey = 'dark_mode';

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }
}
