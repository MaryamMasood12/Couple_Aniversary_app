import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';

/// Home screen state model
class HomeModel {
  final List<CategoryModel> categories;
  final List<PromptModel> trendingPrompts;
  final List<CardPromptModel> featuredCards;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;

  const HomeModel({
    this.categories = const [],
    this.trendingPrompts = const [],
    this.featuredCards = const [],
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
  });

  HomeModel copyWith({
    List<CategoryModel>? categories,
    List<PromptModel>? trendingPrompts,
    List<CardPromptModel>? featuredCards,
    bool? isLoading,
    String? errorMessage,
    String? searchQuery,
  }) {
    return HomeModel(
      categories: categories ?? this.categories,
      trendingPrompts: trendingPrompts ?? this.trendingPrompts,
      featuredCards: featuredCards ?? this.featuredCards,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
