import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';
import 'package:couple_anniversary_app/screens/onboarding/model/onboarding_model.dart';

/// Controller managing onboarding steps and completion
class OnboardingController extends ChangeNotifier {
  final PageController pageController = PageController();
  OnboardingStateModel _state = const OnboardingStateModel();

  OnboardingStateModel get state => _state;
  int get currentPage => _state.currentPage;

  void onPageChanged(int index) {
    _state = _state.copyWith(
      currentPage: index,
      isLastPage: index == _state.totalPages - 1,
    );
    notifyListeners();
  }

  void nextPage() {
    if (_state.currentPage < _state.totalPages - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> completeOnboarding() async {
    await PreferenceService.setOnboardingCompleted(true);
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
