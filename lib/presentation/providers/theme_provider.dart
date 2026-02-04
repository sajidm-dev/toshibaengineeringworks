import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tew/core/theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  AppThemeMode _mode = AppThemeMode.classicDark;

  AppThemeMode get mode => _mode;

  static const String _prefKey = 'app_theme_mode';

  ThemeProvider() {
    _loadFromPrefs();
  }

  void setTheme(AppThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString(_prefKey);
    if (savedMode != null) {
      _mode = AppThemeMode.values.firstWhere(
        (e) => e.name == savedMode,
        orElse: () => AppThemeMode.classicDark,
      );
      debugPrint('Loaded theme mode: ${_mode.name}');
      notifyListeners();
    }
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _mode.name);
  }
}
