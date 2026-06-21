import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/preferences_storage.dart';

/// Manages application theme — light/dark — persisted in secure storage.
class ThemeProvider extends ChangeNotifier {
  final PreferencesStorage _prefs;

  ThemeProvider(this._prefs) {
    _loadTheme();
  }

  // ── State ──────────────────────────────────────────────────────────────────

  ThemeMode _themeMode = ThemeMode.system;

  // ── Getters ────────────────────────────────────────────────────────────────

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;
  bool get isLight => _themeMode == ThemeMode.light;
  bool get isSystem => _themeMode == ThemeMode.system;

  // ── Actions ────────────────────────────────────────────────────────────────

  /// Toggles between light and dark (ignores system preference).
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    _persist();
    notifyListeners();
  }

  /// Explicitly sets the [ThemeMode].
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _persist();
    notifyListeners();
  }

  // ── Private ────────────────────────────────────────────────────────────────

  Future<void> _loadTheme() async {
    final saved = await _prefs.getString(AppConstants.themeKey);
    switch (saved) {
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      default:
        _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  void _persist() {
    final value = switch (_themeMode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    _prefs.setString(AppConstants.themeKey, value);
  }
}
