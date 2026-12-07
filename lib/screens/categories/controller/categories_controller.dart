import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/screens/categories/model/categories_model.dart';

/// Controller managing categories listing and filtering
class CategoriesController extends ChangeNotifier {
  CategoriesScreenModel _state = const CategoriesScreenModel();
  CategoriesScreenModel get state => _state;

  Future<void> loadCategories() async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final categories = await ApiService.fetchSubcategories();
      _state = _state.copyWith(
        categories: categories,
        isLoading: false,
      );
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
    notifyListeners();
  }

  void selectCategory(String categoryId) {
    _state = _state.copyWith(selectedCategoryId: categoryId);
    notifyListeners();
  }
}
