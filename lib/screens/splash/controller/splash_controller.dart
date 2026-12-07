import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';
import 'package:couple_anniversary_app/screens/splash/model/splash_model.dart';

/// Controller handling splash screen initialization and timing
class SplashController extends ChangeNotifier {
  SplashModel _state = const SplashModel();
  SplashModel get state => _state;

  /// Check whether to navigate to onboarding or main navigation screen
  Future<bool> checkOnboardingStatus() async {
    return await PreferenceService.isOnboardingCompleted();
  }

  /// Warm up caches & preload initial data
  Future<void> preloadData() async {
    try {
      await ApiService.fetchSubcategories();
      await ApiService.fetchCardPrompts();
    } catch (_) {}
  }

  void updateProgress(double value) {
    _state = _state.copyWith(progress: value);
    notifyListeners();
  }
}
