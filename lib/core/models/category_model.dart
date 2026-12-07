class CategoryModel {
  final int id;
  final int? parentId;
  final String name;
  final String? description;
  final int promptsCount;
  final String? rawImageUrl;

  CategoryModel({
    required this.id,
    this.parentId,
    required this.name,
    this.description,
    required this.promptsCount,
    this.rawImageUrl,
  });

  String get fullImageUrl {
    if (rawImageUrl == null || rawImageUrl!.isEmpty) {
      return '';
    }
    if (rawImageUrl!.startsWith('http://') || rawImageUrl!.startsWith('https://')) {
      return rawImageUrl!;
    }
    final cleanPath = rawImageUrl!.startsWith('/') ? rawImageUrl! : '/$rawImageUrl';
    return 'https://megaprompthub.flutterapis.space$cleanPath';
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    int count = 0;
    if (json['prompts_count'] != null) {
      count = int.tryParse(json['prompts_count'].toString()) ?? 0;
    } else if (json['prompt_count_display'] != null) {
      count = int.tryParse(json['prompt_count_display'].toString()) ?? 0;
    }

    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      parentId: json['parent_id'] != null ? int.tryParse(json['parent_id'].toString()) : null,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      promptsCount: count,
      rawImageUrl: json['image_url']?.toString(),
    );
  }
}
