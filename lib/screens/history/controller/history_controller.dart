import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/screens/history/model/history_model.dart';

/// Controller managing history records
class HistoryController extends ChangeNotifier {
  HistoryModel _state = const HistoryModel();
  HistoryModel get state => _state;

  void addHistoryItem(PromptModel item) {
    final updated = [item, ..._state.historyItems];
    _state = _state.copyWith(historyItems: updated);
    notifyListeners();
  }

  void clearHistory() {
    _state = _state.copyWith(historyItems: const []);
    notifyListeners();
  }
}
