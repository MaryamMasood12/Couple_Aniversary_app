import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';

/// State model for View All screens
class ViewAllModel {
  final CategoryModel? category;
  final List<PromptModel> items;
  final bool isLoading;
  final String? error;

  const ViewAllModel({
    this.category,
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  ViewAllModel copyWith({
    CategoryModel? category,
    List<PromptModel>? items,
    bool? isLoading,
    String? error,
  }) {
    return ViewAllModel(
      category: category ?? this.category,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}
