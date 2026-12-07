class CoupleSubcategory {
  final int id;
  final String name;

  CoupleSubcategory({required this.id, required this.name});

  factory CoupleSubcategory.fromJson(Map<String, dynamic> json) {
    return CoupleSubcategory(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      name: json['name'] as String? ?? '',
    );
  }
}

class CouplePrompt {
  final int id;
  final String label;
  final String promptText;
  final String imageUrl;
  final String aspectRatio;
  final int copyCount;
  final int likesCount;

  CouplePrompt({
    required this.id,
    required this.label,
    required this.promptText,
    required this.imageUrl,
    required this.aspectRatio,
    required this.copyCount,
    required this.likesCount,
  });

  factory CouplePrompt.fromJson(Map<String, dynamic> json) {
    final rawImg = json['image_url'] as String? ?? '';
    final fullImg = rawImg.isEmpty
        ? ''
        : (rawImg.startsWith('http')
            ? rawImg
            : 'https://megaprompthub.flutterapis.space${rawImg.startsWith('/') ? '' : '/'}$rawImg');

    return CouplePrompt(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      label: json['label'] as String? ?? json['title'] as String? ?? 'Romantic Couple Prompt',
      promptText: json['prompt_text'] as String? ?? '',
      imageUrl: fullImg,
      aspectRatio: json['aspect_ratio'] as String? ?? '9:16',
      copyCount: int.tryParse(json['copy_count']?.toString() ?? '0') ?? 0,
      likesCount: int.tryParse(json['likes_count']?.toString() ?? json['likes']?.toString() ?? '0') ?? 0,
    );
  }
}

class CoupleCardPrompt {
  final int id;
  final int categoryId;
  final String title;
  final String aspectRatio;
  final String imageUrl;
  final String promptTemplate;
  final List<String> placeholders;
  final Map<String, String> defaultValues;

  CoupleCardPrompt({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.aspectRatio,
    required this.imageUrl,
    required this.promptTemplate,
    required this.placeholders,
    required this.defaultValues,
  });

  factory CoupleCardPrompt.fromJson(Map<String, dynamic> json) {
    final rawImg = json['image_url'] as String? ?? '';
    final fullImg = rawImg.isEmpty
        ? ''
        : (rawImg.startsWith('http')
            ? rawImg
            : 'https://megaprompthub.flutterapis.space${rawImg.startsWith('/') ? '' : '/'}$rawImg');

    final rawPlaceholders = json['placeholders'];
    final List<String> placeholders = [];
    if (rawPlaceholders is List) {
      for (final p in rawPlaceholders) {
        if (p != null) placeholders.add(p.toString());
      }
    }

    final rawDefaults = json['default_values'];
    final Map<String, String> defaultValues = {};
    if (rawDefaults is Map) {
      rawDefaults.forEach((key, value) {
        if (key != null && value != null) {
          defaultValues[key.toString()] = value.toString();
        }
      });
    }

    return CoupleCardPrompt(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      categoryId: int.tryParse(json['category_id']?.toString() ?? '1') ?? 1,
      title: json['title'] as String? ?? 'Wedding & Marriage Design',
      aspectRatio: json['aspect_ratio'] as String? ?? '2:3',
      imageUrl: fullImg,
      promptTemplate: json['prompt_template'] as String? ?? '',
      placeholders: placeholders,
      defaultValues: defaultValues,
    );
  }
}
