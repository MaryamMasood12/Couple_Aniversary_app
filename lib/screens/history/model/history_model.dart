import 'package:couple_anniversary_app/core/models/prompt_model.dart';

/// State and log model for generation history
class HistoryModel {
  final List<PromptModel> historyItems;
  final bool isLoading;

  const HistoryModel({
    this.historyItems = const [],
    this.isLoading = false,
  });

  HistoryModel copyWith({
    List<PromptModel>? historyItems,
    bool? isLoading,
  }) {
    return HistoryModel(
      historyItems: historyItems ?? this.historyItems,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
