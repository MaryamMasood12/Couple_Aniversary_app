import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';
import 'package:couple_anniversary_app/main.dart';

/// Provider for managing app theme (System, Light, Dark)
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeController.themeModeNotifier.value;
  bool _isInitialized = false;

  ThemeProvider() {
    init();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isInitialized => _isInitialized;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> init() async {
    _themeMode = await PreferenceService.getThemeMode();
    ThemeController.themeModeNotifier.value = _themeMode;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    ThemeController.themeModeNotifier.value = mode;
    notifyListeners();
    await PreferenceService.setThemeMode(mode);
  }
}
