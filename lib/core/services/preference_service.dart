import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferenceService {
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyNotifications = 'notifications_enabled';
  static const String _keyUserRating = 'user_rating';

  // --- Onboarding ---
  static Future<bool> isOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyOnboardingCompleted) ?? false;
    } catch (e) {
      debugPrint('Error reading onboarding preference: $e');
      return false;
    }
  }

  static Future<void> setOnboardingCompleted(bool completed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyOnboardingCompleted, completed);
    } catch (e) {
      debugPrint('Error saving onboarding preference: $e');
    }
  }

  // --- Theme Mode ---
  static Future<ThemeMode> getThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeStr = prefs.getString(_keyThemeMode);
      if (modeStr == 'light') return ThemeMode.light;
      if (modeStr == 'dark') return ThemeMode.dark;
      return ThemeMode.system;
    } catch (e) {
      debugPrint('Error reading theme mode preference: $e');
      return ThemeMode.system;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String modeStr = 'system';
      if (mode == ThemeMode.light) modeStr = 'light';
      if (mode == ThemeMode.dark) modeStr = 'dark';
      await prefs.setString(_keyThemeMode, modeStr);
    } catch (e) {
      debugPrint('Error saving theme mode preference: $e');
    }
  }

  // --- Notifications ---
  static Future<bool> areNotificationsEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyNotifications) ?? true;
    } catch (e) {
      debugPrint('Error reading notifications preference: $e');
      return true;
    }
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyNotifications, enabled);
    } catch (e) {
      debugPrint('Error saving notifications preference: $e');
    }
  }

  // --- User Rating ---
  static Future<int> getUserRating() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_keyUserRating) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  static Future<void> setUserRating(int rating) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyUserRating, rating);
    } catch (e) {
      debugPrint('Error saving user rating: $e');
    }
  }
}
