import 'package:couple_anniversary_app/core/models/prompt_model.dart';

/// Prompt detail state model
class PromptDetailModel {
  final PromptModel prompt;
  final bool isFavorite;
  final bool isCopied;

  const PromptDetailModel({
    required this.prompt,
    this.isFavorite = false,
    this.isCopied = false,
  });

  PromptDetailModel copyWith({
    PromptModel? prompt,
    bool? isFavorite,
    bool? isCopied,
  }) {
    return PromptDetailModel(
      prompt: prompt ?? this.prompt,
      isFavorite: isFavorite ?? this.isFavorite,
      isCopied: isCopied ?? this.isCopied,
    );
  }
}
