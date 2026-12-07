import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/screens/prompt_detail/model/prompt_detail_model.dart';

/// Controller coordinating prompt copying, sharing, and favorites
class PromptDetailController extends ChangeNotifier {
  late PromptDetailModel _state;
  PromptDetailModel get state => _state;

  void init(PromptModel prompt, bool isFavorite) {
    _state = PromptDetailModel(prompt: prompt, isFavorite: isFavorite);
  }

  Future<void> copyPrompt(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _state.prompt.promptText));
    _state = _state.copyWith(isCopied: true);
    notifyListeners();
  }

  Future<void> sharePrompt() async {
    await Share.share(_state.prompt.promptText);
  }

  void toggleFavorite() {
    _state = _state.copyWith(isFavorite: !_state.isFavorite);
    notifyListeners();
  }
}
