import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';

/// Controller handling settings interactions
class SettingsController extends ChangeNotifier {
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> toggleNotifications(bool value) async {
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    await PreferenceService.setOnboardingCompleted(false);
  }
}
