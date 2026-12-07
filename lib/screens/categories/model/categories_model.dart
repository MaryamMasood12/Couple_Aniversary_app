import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';

/// State model for Categories screen
class CategoriesScreenModel {
  final List<CategoryModel> categories;
  final String? selectedCategoryId;
  final List<PromptModel> categoryPrompts;
  final bool isLoading;
  final String? error;

  const CategoriesScreenModel({
    this.categories = const [],
    this.selectedCategoryId,
    this.categoryPrompts = const [],
    this.isLoading = false,
    this.error,
  });

  CategoriesScreenModel copyWith({
    List<CategoryModel>? categories,
    String? selectedCategoryId,
    List<PromptModel>? categoryPrompts,
    bool? isLoading,
    String? error,
  }) {
    return CategoriesScreenModel(
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      categoryPrompts: categoryPrompts ?? this.categoryPrompts,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}
