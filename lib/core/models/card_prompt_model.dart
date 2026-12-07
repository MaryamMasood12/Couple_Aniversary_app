class CardPromptModel {
  final int id;
  final int categoryId;
  final String categoryName;
  final String title;
  final String? aspectRatio;
  final String? rawImageUrl;
  final String promptTemplate;
  final List<String> placeholders;
  final Map<String, String> defaultValues;
  int copyCount;
  int likesCount;
  bool isFavorite;
  bool isLiked;

  CardPromptModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    this.aspectRatio,
    this.rawImageUrl,
    required this.promptTemplate,
    this.placeholders = const [],
    this.defaultValues = const {},
    required this.copyCount,
    required this.likesCount,
    this.isFavorite = false,
    this.isLiked = false,
  });

  String get fullImageUrl {
    if (rawImageUrl == null || rawImageUrl!.isEmpty) {
      return '';
    }
    if (rawImageUrl!.startsWith('http://') || rawImageUrl!.startsWith('https://')) {
      return rawImageUrl!;
    }
    return 'https://megaprompthub.flutterapis.space${rawImageUrl!.startsWith('/') ? '' : '/'}$rawImageUrl';
  }

  factory CardPromptModel.fromJson(Map<String, dynamic> json) {
    final rawPlaceholders = json['placeholders'];
    final List<String> extractedPlaceholders = [];
    if (rawPlaceholders is List) {
      for (final p in rawPlaceholders) {
        if (p != null) extractedPlaceholders.add(p.toString());
      }
    }

    final rawDefaults = json['default_values'];
    final Map<String, String> extractedDefaults = {};
    if (rawDefaults is Map) {
      rawDefaults.forEach((key, value) {
        if (key != null && value != null) {
          extractedDefaults[key.toString()] = value.toString();
        }
      });
    }

    return CardPromptModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      categoryId: int.tryParse(json['category_id']?.toString() ?? '3') ?? 3,
      categoryName: json['category_name']?.toString() ?? 'Anniversary Cards',
      title: json['title']?.toString() ?? 'Romantic Card',
      aspectRatio: json['aspect_ratio']?.toString() ?? '3:4',
      rawImageUrl: json['image_url']?.toString(),
      promptTemplate: json['prompt_template']?.toString() ?? '',
      placeholders: extractedPlaceholders,
      defaultValues: extractedDefaults,
      copyCount: int.tryParse(json['copy_count']?.toString() ?? '0') ?? 0,
      likesCount: int.tryParse(json['likes_count']?.toString() ?? '0') ?? 0,
    );
  }

  /// Builds a customized prompt with user-supplied replacements for placeholders
  String buildCustomizedPrompt(Map<String, String> userValues) {
    String result = promptTemplate;

    // Merge defaultValues with userValues (userValues takes priority if not empty)
    final Map<String, String> merged = {};
    for (final key in defaultValues.keys) {
      if (defaultValues[key] != null && defaultValues[key]!.isNotEmpty) {
        merged[key] = defaultValues[key]!;
      }
    }
    for (final entry in userValues.entries) {
      if (entry.value.trim().isNotEmpty) {
        merged[entry.key] = entry.value.trim();
      }
    }

    // 1. Direct and bracket replacements for all keys in merged and placeholders
    final allKeys = {...placeholders, ...merged.keys};
    for (final key in allKeys) {
      final val = merged[key] ?? defaultValues[key] ?? userValues[key];
      if (val == null || val.isEmpty) continue;

      // Replace [key], {key}, <key>, and case-insensitive [KEY]
      final escapedKey = RegExp.escape(key);
      result = result.replaceAll(RegExp(r'\[' + escapedKey + r'\]', caseSensitive: false), val);
      result = result.replaceAll(RegExp(r'\{' + escapedKey + r'\}', caseSensitive: false), val);
      result = result.replaceAll(RegExp(r'\<' + escapedKey + r'\>', caseSensitive: false), val);
    }

    // 2. Cross-alias replacements:
    final name1 = merged['Name 1'] ?? merged['BRIDE_NAME'] ?? merged['Bride Name'] ?? merged['Bride'] ?? '';
    final name2 = merged['Name 2'] ?? merged['GROOM_NAME'] ?? merged['Groom Name'] ?? merged['Groom'] ?? '';
    final coupleNames = merged['COUPLE_NAMES'] ?? merged['Couple Names'] ?? merged['Couple'] ?? '';

    final combinedNames = (name1.isNotEmpty && name2.isNotEmpty)
        ? '$name1 & $name2'
        : (coupleNames.isNotEmpty ? coupleNames : (name1.isNotEmpty ? name1 : name2));

    if (combinedNames.isNotEmpty) {
      result = result.replaceAll(RegExp(r'\[(COUPLE_NAMES|COUPLE NAMES|COUPLE|NAMES|NAME 1 & NAME 2)\]', caseSensitive: false), combinedNames);
    }
    if (name1.isNotEmpty) {
      result = result.replaceAll(RegExp(r'\[(BRIDE_NAME|BRIDE NAME|BRIDE|NAME 1|NAME1)\]', caseSensitive: false), name1);
    }
    if (name2.isNotEmpty) {
      result = result.replaceAll(RegExp(r'\[(GROOM_NAME|GROOM NAME|GROOM|NAME 2|NAME2)\]', caseSensitive: false), name2);
    }

    final date = merged['DATE'] ?? merged['Date'] ?? merged['Event Date'] ?? '';
    if (date.isNotEmpty) {
      result = result.replaceAll(RegExp(r'\[(DATE|EVENT_DATE|EVENT DATE|DAY)\]', caseSensitive: false), date);
    }

    final venue = merged['VENUE NAME'] ?? merged['VENUE'] ?? merged['Venue'] ?? merged['Location'] ?? '';
    if (venue.isNotEmpty) {
      result = result.replaceAll(RegExp(r'\[(VENUE NAME|VENUE_NAME|VENUE|LOCATION)\]', caseSensitive: false), venue);
    }

    final years = merged['YEARS'] ?? merged['Years'] ?? merged['Milestone'] ?? '';
    if (years.isNotEmpty) {
      result = result.replaceAll(RegExp(r'\[(YEARS|YEAR|MILESTONE)\]', caseSensitive: false), years);
    }

    // 3. Smart Integration: If customized values (Names, Date, Venue, Years) are not found in the result prompt,
    // append them cleanly so they are never lost!
    final List<String> extraDetails = [];
    if (combinedNames.isNotEmpty && !result.toLowerCase().contains(combinedNames.toLowerCase())) {
      extraDetails.add('Celebrating $combinedNames');
    }
    if (date.isNotEmpty && !result.toLowerCase().contains(date.toLowerCase())) {
      extraDetails.add('Date: $date');
    }
    if (venue.isNotEmpty && !result.toLowerCase().contains(venue.toLowerCase())) {
      extraDetails.add('Venue: $venue');
    }
    if (years.isNotEmpty && !result.toLowerCase().contains(years.toLowerCase())) {
      extraDetails.add('Milestone: $years');
    }

    if (extraDetails.isNotEmpty) {
      final joinedExtras = extraDetails.join(', ');
      final trimmed = result.trim();
      if (trimmed.endsWith('.')) {
        result = '$trimmed Card personalized with $joinedExtras.';
      } else {
        result = '$trimmed. Card personalized with $joinedExtras.';
      }
    }

    return result;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'category_name': categoryName,
        'title': title,
        'aspect_ratio': aspectRatio,
        'image_url': rawImageUrl,
        'prompt_template': promptTemplate,
        'placeholders': placeholders,
        'default_values': defaultValues,
        'copy_count': copyCount,
        'likes_count': likesCount,
      };
}
