import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/screens/home/model/home_model.dart';

/// Controller coordinating Home screen data and search operations
class HomeController extends ChangeNotifier {
  HomeModel _state = const HomeModel();
  HomeModel get state => _state;

  Future<void> loadInitialData() async {
    _state = _state.copyWith(isLoading: true, errorMessage: null);
    notifyListeners();

    try {
      final categories = await ApiService.fetchSubcategories();
      final cards = await ApiService.fetchHomeCards();

      _state = _state.copyWith(
        categories: categories,
        featuredCards: cards,
        isLoading: false,
      );
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _state = _state.copyWith(searchQuery: query);
    notifyListeners();
  }
}
