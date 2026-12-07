import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/screens/templates/model/templates_model.dart';

/// Controller coordinating templates discovery and filtering
class TemplatesController extends ChangeNotifier {
  TemplatesModel _state = const TemplatesModel();
  TemplatesModel get state => _state;

  Future<void> loadTemplates() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final templates = await ApiService.fetchCardPrompts();
      _state = _state.copyWith(
        allTemplates: templates,
        filteredTemplates: templates,
        isLoading: false,
      );
    } catch (_) {
      _state = _state.copyWith(isLoading: false);
    }
    notifyListeners();
  }

  void setTab(int index) {
    _state = _state.copyWith(selectedTabIndex: index);
    _applyFilters();
  }

  void setFilter(String filter) {
    _state = _state.copyWith(activeFilter: filter);
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _state = _state.copyWith(searchQuery: query);
    _applyFilters();
  }

  void _applyFilters() {
    var list = _state.allTemplates;
    if (_state.searchQuery.isNotEmpty) {
      final q = _state.searchQuery.toLowerCase();
      list = list.where((item) => item.title.toLowerCase().contains(q)).toList();
    }
    _state = _state.copyWith(filteredTemplates: list);
    notifyListeners();
  }
}
