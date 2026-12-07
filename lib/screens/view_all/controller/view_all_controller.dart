import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/screens/view_all/model/view_all_model.dart';

/// Controller coordinating View All screens
class ViewAllController extends ChangeNotifier {
  ViewAllModel _state = const ViewAllModel();
  ViewAllModel get state => _state;

  void setCategory(CategoryModel? category) {
    _state = _state.copyWith(category: category);
    loadItems();
  }

  Future<void> loadItems() async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final res = await ApiService.fetchPrompts(
        subcategoryId: _state.category?.id,
      );
      final rawList = res['prompts'];
      final List<PromptModel> items = rawList is List<PromptModel>
          ? rawList
          : <PromptModel>[];
      _state = _state.copyWith(items: items, isLoading: false);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }
}
