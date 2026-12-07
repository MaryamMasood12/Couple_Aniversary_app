import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';

/// Templates screen state and filter model
class TemplatesModel {
  final List<CardPromptModel> allTemplates;
  final List<CardPromptModel> filteredTemplates;
  final int selectedTabIndex;
  final String activeFilter;
  final String searchQuery;
  final bool isLoading;

  const TemplatesModel({
    this.allTemplates = const [],
    this.filteredTemplates = const [],
    this.selectedTabIndex = 0,
    this.activeFilter = 'All',
    this.searchQuery = '',
    this.isLoading = false,
  });

  TemplatesModel copyWith({
    List<CardPromptModel>? allTemplates,
    List<CardPromptModel>? filteredTemplates,
    int? selectedTabIndex,
    String? activeFilter,
    String? searchQuery,
    bool? isLoading,
  }) {
    return TemplatesModel(
      allTemplates: allTemplates ?? this.allTemplates,
      filteredTemplates: filteredTemplates ?? this.filteredTemplates,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
