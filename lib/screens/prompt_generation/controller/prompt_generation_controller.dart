import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/model/prompt_generation_model.dart';

/// Controller handling dynamic prompt generation form
class PromptGenerationController extends ChangeNotifier {
  PromptGenerationModel _state = const PromptGenerationModel();
  PromptGenerationModel get state => _state;

  void updateNames(String p1, String p2) {
    _state = _state.copyWith(partner1Name: p1, partner2Name: p2);
    notifyListeners();
  }

  void updateType(String type) {
    _state = _state.copyWith(anniversaryType: type);
    notifyListeners();
  }

  void updateYears(String years) {
    _state = _state.copyWith(yearsTogether: years);
    notifyListeners();
  }

  void updateVibe(String vibe) {
    _state = _state.copyWith(occasionVibe: vibe);
    notifyListeners();
  }

  void generate() {
    _state = _state.copyWith(isGenerating: true);
    notifyListeners();

    final result =
        "Ultra-realistic cinematic 8k photo of ${_state.partner1Name} and ${_state.partner2Name} celebrating their ${_state.yearsTogether} years ${_state.anniversaryType}. Mood: ${_state.occasionVibe}. Warm bokeh lights, emotional embrace, masterpiece.";

    _state = _state.copyWith(
      generatedPrompt: result,
      isGenerating: false,
    );
    notifyListeners();
  }
}
