import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';

/// Favorites screen state and filter model
class FavoritesModel {
  final List<PromptModel> favoritePrompts;
  final List<CardPromptModel> favoriteCards;
  final int selectedTabIndex;

  const FavoritesModel({
    this.favoritePrompts = const [],
    this.favoriteCards = const [],
    this.selectedTabIndex = 0,
  });

  FavoritesModel copyWith({
    List<PromptModel>? favoritePrompts,
    List<CardPromptModel>? favoriteCards,
    int? selectedTabIndex,
  }) {
    return FavoritesModel(
      favoritePrompts: favoritePrompts ?? this.favoritePrompts,
      favoriteCards: favoriteCards ?? this.favoriteCards,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
    );
  }
}
