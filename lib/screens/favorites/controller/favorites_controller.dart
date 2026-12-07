import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/providers/favorites_provider.dart';
import 'package:couple_anniversary_app/screens/favorites/model/favorites_model.dart';

/// Controller coordinating favorites screen UI interactions
class FavoritesController extends ChangeNotifier {
  FavoritesModel _state = const FavoritesModel();
  FavoritesModel get state => _state;

  void setTab(int index) {
    _state = _state.copyWith(selectedTabIndex: index);
    notifyListeners();
  }

  void refreshFavorites(FavoritesProvider provider) {
    final favPrompts = ApiService.promptHistory
        .where((p) => provider.isFavorite(p.id))
        .toList();
    final favCards = ApiService.cardHistory
        .where((c) => provider.isFavorite(c.id, isTemplate: true))
        .toList();

    _state = _state.copyWith(
      favoritePrompts: favPrompts,
      favoriteCards: favCards,
    );
    notifyListeners();
  }
}
