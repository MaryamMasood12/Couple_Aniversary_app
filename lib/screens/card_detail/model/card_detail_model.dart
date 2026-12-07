import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';

/// Card detail view state model
class CardDetailModel {
  final CardPromptModel card;
  final bool isFavorite;
  final bool isGenerating;

  const CardDetailModel({
    required this.card,
    this.isFavorite = false,
    this.isGenerating = false,
  });

  CardDetailModel copyWith({
    CardPromptModel? card,
    bool? isFavorite,
    bool? isGenerating,
  }) {
    return CardDetailModel(
      card: card ?? this.card,
      isFavorite: isFavorite ?? this.isFavorite,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }
}
