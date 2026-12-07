import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';

/// Provider for managing app general and support settings
class SettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;
  int _userRating = 5;
  bool _isInitialized = false;

  SettingsProvider() {
    init();
  }

  bool get notificationsEnabled => _notificationsEnabled;
  int get userRating => _userRating;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    _notificationsEnabled = await PreferenceService.areNotificationsEnabled();
    _userRating = await PreferenceService.getUserRating();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) return;
    _notificationsEnabled = enabled;
    notifyListeners();
    await PreferenceService.setNotificationsEnabled(enabled);
  }

  Future<void> setUserRating(int rating) async {
    _userRating = rating;
    notifyListeners();
    await PreferenceService.setUserRating(rating);
  }
}
