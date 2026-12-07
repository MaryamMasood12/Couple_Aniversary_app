class PromptModel {
  final int id;
  final String label;
  final String promptText;
  final String? rawImageUrl;
  final String? aspectRatio;
  int likes;
  int copyCount;
  final int views;
  final bool isPremium;
  final List<String> tags;
  final List<String> categories;
  bool isFavorite;
  bool isLiked;

  PromptModel({
    required this.id,
    required this.label,
    required this.promptText,
    this.rawImageUrl,
    this.aspectRatio,
    required this.likes,
    required this.copyCount,
    this.views = 0,
    this.isPremium = false,
    this.tags = const [],
    this.categories = const [],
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

  factory PromptModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final List<String> extractedTags = [];
    if (rawTags is List) {
      for (final t in rawTags) {
        if (t is Map && t['name'] != null) {
          extractedTags.add(t['name'].toString());
        } else if (t is String) {
          extractedTags.add(t);
        }
      }
    }

    final rawCats = json['categories'];
    final List<String> extractedCats = [];
    if (rawCats is List) {
      for (final c in rawCats) {
        if (c is Map && c['name'] != null) {
          extractedCats.add(c['name'].toString());
        } else if (c is String) {
          extractedCats.add(c);
        }
      }
    }

    return PromptModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      label: json['label']?.toString() ?? json['title']?.toString() ?? 'Romantic Moment',
      promptText: json['prompt_text']?.toString() ?? '',
      rawImageUrl: json['image_url']?.toString(),
      aspectRatio: json['aspect_ratio']?.toString() ?? '3:4',
      likes: int.tryParse(json['likes_count']?.toString() ?? json['likes']?.toString() ?? '0') ?? 0,
      copyCount: int.tryParse(json['copy_count']?.toString() ?? '0') ?? 0,
      views: int.tryParse(json['views']?.toString() ?? '0') ?? 0,
      isPremium: json['is_premium'] == true || json['is_premium'] == 1,
      tags: extractedTags,
      categories: extractedCats,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'prompt_text': promptText,
        'image_url': rawImageUrl,
        'aspect_ratio': aspectRatio,
        'likes_count': likes,
        'copy_count': copyCount,
        'views': views,
        'is_premium': isPremium,
        'tags': tags,
        'categories': categories,
      };

  PromptModel copyWith({
    int? likes,
    int? copyCount,
    bool? isFavorite,
    bool? isLiked,
  }) {
    return PromptModel(
      id: id,
      label: label,
      promptText: promptText,
      rawImageUrl: rawImageUrl,
      aspectRatio: aspectRatio,
      likes: likes ?? this.likes,
      copyCount: copyCount ?? this.copyCount,
      views: views,
      isPremium: isPremium,
      tags: tags,
      categories: categories,
      isFavorite: isFavorite ?? this.isFavorite,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
