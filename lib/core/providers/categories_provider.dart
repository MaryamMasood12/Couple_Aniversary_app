import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';

/// Provider for managing Romantic Categories & Styles state
class CategoriesProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasLoaded = false;

  CategoriesProvider() {
    fetchCategories();
  }

  List<CategoryModel> get allCategories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasLoaded => _hasLoaded;

  /// Top 4 main hero categories matching the reference design
  List<CategoryModel> get mainCategories {
    const mainIds = [85, 82, 83, 84];
    final items = _categories.where((c) => mainIds.contains(c.id)).toList();
    if (items.isEmpty && !_isLoading) {
      // Fallback
      return [
        CategoryModel(id: 85, parentId: 3, name: 'Sunset Date', promptsCount: 15, rawImageUrl: '/uploads/prompts/P-CPL-GL-DATE-U-01.jpg'),
        CategoryModel(id: 82, parentId: 3, name: 'Studio Editorial', promptsCount: 10, rawImageUrl: '/uploads/prompts/P-CPL-GL-STUD-U-01.jpg'),
        CategoryModel(id: 83, parentId: 3, name: 'Cinematic Couple', promptsCount: 10, rawImageUrl: '/uploads/prompts/P-CPL-GL-CINE-U-01.jpg'),
        CategoryModel(id: 84, parentId: 3, name: 'Travel Romance', promptsCount: 10, rawImageUrl: '/uploads/prompts/P-CPL-GL-TRVL-U-01.jpg'),
      ];
    }
    return items;
  }

  /// Horizontal scrolling styles (Pre-Wedding, Beach Couple, etc.)
  List<CategoryModel> get moreStyles {
    const mainIds = [85, 82, 83, 84];
    return _categories.where((c) => !mainIds.contains(c.id)).toList();
  }

  Future<void> fetchCategories({bool force = false}) async {
    if (_hasLoaded && !force) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await ApiService.fetchSubcategories();
      _categories = list;
      _hasLoaded = true;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
