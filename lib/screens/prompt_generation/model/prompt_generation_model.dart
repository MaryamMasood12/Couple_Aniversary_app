/// Prompt generation request and result model
class PromptGenerationModel {
  final String partner1Name;
  final String partner2Name;
  final String anniversaryType;
  final String yearsTogether;
  final String occasionVibe;
  final String generatedPrompt;
  final bool isGenerating;

  const PromptGenerationModel({
    this.partner1Name = '',
    this.partner2Name = '',
    this.anniversaryType = 'Wedding Anniversary',
    this.yearsTogether = '1',
    this.occasionVibe = 'Romantic & Elegant',
    this.generatedPrompt = '',
    this.isGenerating = false,
  });

  PromptGenerationModel copyWith({
    String? partner1Name,
    String? partner2Name,
    String? anniversaryType,
    String? yearsTogether,
    String? occasionVibe,
    String? generatedPrompt,
    bool? isGenerating,
  }) {
    return PromptGenerationModel(
      partner1Name: partner1Name ?? this.partner1Name,
      partner2Name: partner2Name ?? this.partner2Name,
      anniversaryType: anniversaryType ?? this.anniversaryType,
      yearsTogether: yearsTogether ?? this.yearsTogether,
      occasionVibe: occasionVibe ?? this.occasionVibe,
      generatedPrompt: generatedPrompt ?? this.generatedPrompt,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }
}
