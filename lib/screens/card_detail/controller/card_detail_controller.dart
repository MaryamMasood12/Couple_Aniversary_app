import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';
import 'package:couple_anniversary_app/screens/card_detail/model/card_detail_model.dart';

/// Controller coordinating card detail operations
class CardDetailController extends ChangeNotifier {
  late CardDetailModel _state;
  CardDetailModel get state => _state;

  void init(CardPromptModel card, bool isFavorite) {
    _state = CardDetailModel(card: card, isFavorite: isFavorite);
  }

  void toggleFavorite() {
    _state = _state.copyWith(isFavorite: !_state.isFavorite);
    notifyListeners();
  }
}
