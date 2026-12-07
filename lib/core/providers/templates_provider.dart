import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';

/// Provider for managing Anniversary & Wedding Card Templates
class TemplatesProvider extends ChangeNotifier {
  List<CardPromptModel> _anniversaryCards = [];
  List<CardPromptModel> _weddingCards = [];
  int _selectedTab = 0; // 0 = Anniversary (categoryId: 3), 1 = Wedding (categoryId: 1)
  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  TemplatesProvider() {
    loadCards();
  }

  int get selectedTab => _selectedTab;
  String get selectedFilter => _selectedFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<CardPromptModel> get currentCards =>
      _selectedTab == 0 ? _anniversaryCards : _weddingCards;

  List<CardPromptModel> get filteredCards {
    List<CardPromptModel> list = currentCards;

    // Filter by category tag
    if (_selectedFilter != 'All') {
      list = list.where((card) {
        final title = card.title.toLowerCase();
        final prompt = card.promptTemplate.toLowerCase();
        final tag = _selectedFilter.toLowerCase();
        return title.contains(tag) || prompt.contains(tag);
      }).toList();
    }

    // Filter by search query
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((card) {
        return card.title.toLowerCase().contains(q) ||
            card.promptTemplate.toLowerCase().contains(q);
      }).toList();
    }

    return list;
  }

  int get totalCount => filteredCards.length;

  void setSelectedTab(int tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
    if (currentCards.isEmpty) {
      loadCards();
    }
  }

  void setSelectedFilter(String filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadCards({bool force = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final categoryId = _selectedTab == 0 ? 3 : 1;
      final cards = await ApiService.fetchCardPrompts(
        categoryId: categoryId,
        page: 1,
        limit: 20,
      );

      if (_selectedTab == 0) {
        _anniversaryCards = cards;
      } else {
        _weddingCards = cards;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
