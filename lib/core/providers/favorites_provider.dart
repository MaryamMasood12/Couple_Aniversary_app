import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider for managing favorite prompts and card templates
class FavoritesProvider extends ChangeNotifier {
  static const String _favPromptsKey = 'favorite_prompts';
  static const String _favTemplatesKey = 'favorite_templates';

  Set<int> _favoritePromptIds = {};
  Set<int> _favoriteTemplateIds = {};
  bool _isInitialized = false;

  FavoritesProvider() {
    init();
  }

  Set<int> get favoritePromptIds => _favoritePromptIds;
  Set<int> get favoriteTemplateIds => _favoriteTemplateIds;
  int get totalFavorites => _favoritePromptIds.length + _favoriteTemplateIds.length;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final promptList = prefs.getStringList(_favPromptsKey) ?? [];
    final templateList = prefs.getStringList(_favTemplatesKey) ?? [];

    _favoritePromptIds = promptList.map((e) => int.tryParse(e) ?? 0).where((e) => e != 0).toSet();
    _favoriteTemplateIds = templateList.map((e) => int.tryParse(e) ?? 0).where((e) => e != 0).toSet();
    _isInitialized = true;
    notifyListeners();
  }

  bool isFavorite(int id, {bool isTemplate = false}) {
    return isTemplate
        ? _favoriteTemplateIds.contains(id)
        : _favoritePromptIds.contains(id);
  }

  Future<void> toggleFavorite(int id, {bool isTemplate = false}) async {
    final targetSet = isTemplate ? _favoriteTemplateIds : _favoritePromptIds;
    final key = isTemplate ? _favTemplatesKey : _favPromptsKey;

    if (targetSet.contains(id)) {
      targetSet.remove(id);
    } else {
      targetSet.add(id);
    }

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, targetSet.map((e) => e.toString()).toList());
  }
}
