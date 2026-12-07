import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';

class ApiService {
  static const String baseUrl = 'https://megaprompthub.flutterapis.space/api';
  static const String imageBaseUrl = 'https://megaprompthub.flutterapis.space';

  /// Image URL Resolution Helper
  static String formatImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$imageBaseUrl${path.startsWith('/') ? '' : '/'}$path';
  }

  // Shared in-memory state for favorites & history across app tabs (persisted locally)
  static final Set<int> favoritePromptIds = <int>{};
  static final Set<int> favoriteCardIds = <int>{};
  static final List<PromptModel> favoritePrompts = <PromptModel>[];
  static final List<CardPromptModel> favoriteCards = <CardPromptModel>[];
  static final List<PromptModel> promptHistory = <PromptModel>[];
  static final Map<int, DateTime> promptHistoryTimestamps = <int, DateTime>{};
  static final ValueNotifier<int> historyVersion = ValueNotifier<int>(0);
  static final List<CardPromptModel> cardHistory = <CardPromptModel>[];

  static const String _keyFavPromptIds = 'local_fav_prompt_ids';
  static const String _keyFavCardIds = 'local_fav_card_ids';
  static const String _keyFavPromptsData = 'local_fav_prompts_data';
  static const String _keyFavCardsData = 'local_fav_cards_data';
  static const String _keyPromptHistoryData = 'local_prompt_history_data';
  static const String _keyCardHistoryData = 'local_card_history_data';

  /// Load saved favorites and history from local storage on app startup
  static Future<void> loadLocalUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final pIds = prefs.getStringList(_keyFavPromptIds) ?? [];
      favoritePromptIds
        ..clear()
        ..addAll(pIds.map(int.tryParse).whereType<int>());

      final cIds = prefs.getStringList(_keyFavCardIds) ?? [];
      favoriteCardIds
        ..clear()
        ..addAll(cIds.map(int.tryParse).whereType<int>());

      final pData = prefs.getStringList(_keyFavPromptsData) ?? [];
      favoritePrompts.clear();
      for (final raw in pData) {
        try {
          final p = PromptModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
          p.isFavorite = true;
          favoritePrompts.add(p);
          favoritePromptIds.add(p.id);
        } catch (_) {}
      }

      final cData = prefs.getStringList(_keyFavCardsData) ?? [];
      favoriteCards.clear();
      for (final raw in cData) {
        try {
          final c =
              CardPromptModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
          c.isFavorite = true;
          favoriteCards.add(c);
          favoriteCardIds.add(c.id);
        } catch (_) {}
      }

      final hPrompts = prefs.getStringList(_keyPromptHistoryData) ?? [];
      promptHistory.clear();
      promptHistoryTimestamps.clear();
      for (final raw in hPrompts) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          final p = PromptModel.fromJson(map);
          p.isFavorite = favoritePromptIds.contains(p.id);
          promptHistory.add(p);
          final tsStr = map['history_ts']?.toString();
          if (tsStr != null) {
            final dt = DateTime.tryParse(tsStr);
            if (dt != null) promptHistoryTimestamps[p.id] = dt;
          }
        } catch (_) {}
      }

      final hCards = prefs.getStringList(_keyCardHistoryData) ?? [];
      cardHistory.clear();
      for (final raw in hCards) {
        try {
          final c =
              CardPromptModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
          c.isFavorite = favoriteCardIds.contains(c.id);
          cardHistory.add(c);
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('Error loading local user data: $e');
    }
  }

  static Future<void> _saveFavoritesToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _keyFavPromptIds,
        favoritePromptIds.map((e) => e.toString()).toList(),
      );
      await prefs.setStringList(
        _keyFavCardIds,
        favoriteCardIds.map((e) => e.toString()).toList(),
      );
      await prefs.setStringList(
        _keyFavPromptsData,
        favoritePrompts.map((p) => jsonEncode(p.toJson())).toList(),
      );
      await prefs.setStringList(
        _keyFavCardsData,
        favoriteCards.map((c) => jsonEncode(c.toJson())).toList(),
      );
    } catch (e) {
      debugPrint('Error saving favorites locally: $e');
    }
  }

  static Future<void> _saveHistoryToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedPrompts = promptHistory.map((p) {
        final jsonMap = p.toJson();
        final ts = promptHistoryTimestamps[p.id];
        if (ts != null) {
          jsonMap['history_ts'] = ts.toIso8601String();
        }
        return jsonEncode(jsonMap);
      }).toList();
      await prefs.setStringList(_keyPromptHistoryData, encodedPrompts);
      await prefs.setStringList(
        _keyCardHistoryData,
        cardHistory.map((c) => jsonEncode(c.toJson())).toList(),
      );
    } catch (e) {
      debugPrint('Error saving history locally: $e');
    }
  }

  static List<CategoryModel>? _cachedSubcategories;
  static List<PromptModel>? _cachedAllPrompts;
  static final Map<int, List<PromptModel>> _cachedSubcategoryPrompts = {};

  static List<CategoryModel>? get cachedSubcategories => _cachedSubcategories;
  static List<PromptModel>? get cachedAllPrompts => _cachedAllPrompts;
  static List<PromptModel>? getCachedSubcategoryPrompts(int? subcategoryId) {
    if (subcategoryId == null || subcategoryId <= 0) return _cachedAllPrompts;
    return _cachedSubcategoryPrompts[subcategoryId];
  }
  static List<CardPromptModel>? getCachedCards(int categoryId) {
    if (_cachedAllCards == null || _cachedAllCards!.isEmpty) return null;
    final list = _cachedAllCards!.where((c) => c.categoryId == categoryId).toList();
    return list.isEmpty ? null : list;
  }

  /// Fetch couple subcategories (cached in memory after first load)
  static Future<List<CategoryModel>> fetchSubcategories({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedSubcategories != null && _cachedSubcategories!.isNotEmpty) {
      return _cachedSubcategories!;
    }
    try {
      final uri = Uri.parse('$baseUrl/categories?parent_id=3');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final dynamic rawList = body['data']?['all'] ?? body['data']?['subcategories'] ?? body['data'];
        
        List<CategoryModel> categories = [];
        if (rawList is List) {
          final seenNames = <String>{};
          const redundantLabels = {'sunset studio', 'date cinematic', 'date'};
          categories = rawList
              .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
              .where((cat) {
                if (cat.parentId != 3 || cat.promptsCount <= 0) return false;
                final normalized = cat.name.trim().toLowerCase();
                if (redundantLabels.contains(normalized)) return false;
                return seenNames.add(normalized);
              })
              .toList();
        }

        if (categories.isNotEmpty) {
          final preferredIds = [85, 82, 83, 84];
          categories.sort((a, b) {
            final indexA = preferredIds.indexOf(a.id);
            final indexB = preferredIds.indexOf(b.id);
            if (indexA != -1 && indexB != -1) return indexA.compareTo(indexB);
            if (indexA != -1) return -1;
            if (indexB != -1) return 1;
            return a.name.compareTo(b.name);
          });
          _cachedSubcategories = categories;
          return categories;
        }
      }
    } catch (e) {
      debugPrint('Error fetching subcategories: $e');
    }

    // Comprehensive Fallback Categories: Only active styles with prompts and images
    return getAllFallbackCategories();
  }

  static List<CategoryModel> getAllFallbackCategories() {
    return [
      CategoryModel(
        id: 85,
        parentId: 3,
        name: 'Sunset Date',
        promptsCount: 15,
        rawImageUrl: 'assets/images/sunset_vibes.webp',
        description: 'Golden hour romance, warm sunlight reflections, and intimate beach vibes.',
      ),
      CategoryModel(
        id: 82,
        parentId: 3,
        name: 'Studio Editorial',
        promptsCount: 10,
        rawImageUrl: 'assets/images/studio_couple.webp',
        description: 'High-fashion editorial lighting, clean backdrops, and modern glamorous elegance.',
      ),
      CategoryModel(
        id: 83,
        parentId: 3,
        name: 'Cinematic Couple',
        promptsCount: 10,
        rawImageUrl: 'assets/images/lake_sunset.webp',
        description: 'Moody cinematic stills, 35mm movie aesthetic, and dramatic storytelling lighting.',
      ),
      CategoryModel(
        id: 84,
        parentId: 3,
        name: 'Travel Romance',
        promptsCount: 10,
        rawImageUrl: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?q=80&w=400',
        description: 'Iconic world landmarks, European romantic getaways, and wandering hand-in-hand.',
      ),
    ];
  }

  /// Preload all couple prompts into memory (called from SplashScreen)
  static Future<List<PromptModel>> preloadAllPrompts({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedAllPrompts != null && _cachedAllPrompts!.isNotEmpty) {
      return _cachedAllPrompts!;
    }
    try {
      final res = await _fetchPromptsFromNetwork(page: 1, perPage: 100);
      final list = (res['prompts'] as List<PromptModel>?) ?? [];
      if (list.isNotEmpty) {
        _cachedAllPrompts = list;
      }
      return list;
    } catch (e) {
      debugPrint('Error preloading all prompts: $e');
      return _cachedAllPrompts ?? [];
    }
  }

  /// Fetch Couple Prompts (uses preloaded cache when available for instant UI)
  static Future<Map<String, dynamic>> fetchPrompts({
    int? subcategoryId,
    String? search,
    int page = 1,
    int perPage = 20,
    String sort = 'trending',
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _cachedAllPrompts != null &&
        _cachedAllPrompts!.isNotEmpty &&
        (subcategoryId == null || subcategoryId <= 0)) {
      var list = List<PromptModel>.from(_cachedAllPrompts!);

      if (search != null && search.trim().isNotEmpty) {
        final q = search.trim().toLowerCase();
        list = list.where((p) {
          return p.label.toLowerCase().contains(q) ||
              p.promptText.toLowerCase().contains(q) ||
              p.tags.any((t) => t.toLowerCase().contains(q)) ||
              p.categories.any((c) => c.toLowerCase().contains(q));
        }).toList();
      }

      if (sort == 'likes') {
        list.sort((a, b) => b.likes.compareTo(a.likes));
      } else if (sort == 'copies') {
        list.sort((a, b) => b.copyCount.compareTo(a.copyCount));
      } else if (sort == 'latest') {
        list.sort((a, b) => b.id.compareTo(a.id));
      } else {
        list.sort((a, b) => (b.likes + b.copyCount).compareTo(a.likes + a.copyCount));
      }

      for (final p in list) {
        p.isFavorite = favoritePromptIds.contains(p.id);
      }

      final total = list.length;
      final start = (page - 1) * perPage;
      final end = (start + perPage < total) ? start + perPage : total;
      final paged = (start < total) ? list.sublist(start, end) : <PromptModel>[];

      return {
        'prompts': paged,
        'total': total,
        'currentPage': page,
        'lastPage': (total / perPage).ceil().clamp(1, 999),
        'hasMore': end < total,
      };
    }

    if (!forceRefresh &&
        _cachedSubcategoryPrompts.containsKey(subcategoryId) &&
        (search == null || search.trim().isEmpty)) {
      final cached = List<PromptModel>.from(_cachedSubcategoryPrompts[subcategoryId]!);
      for (final p in cached) {
        p.isFavorite = favoritePromptIds.contains(p.id);
      }
      return {
        'prompts': cached,
        'total': cached.length,
        'currentPage': 1,
        'lastPage': 1,
        'hasMore': false,
      };
    }

    final networkRes = await _fetchPromptsFromNetwork(
      subcategoryId: subcategoryId,
      search: search,
      page: page,
      perPage: perPage,
      sort: sort,
    );

    if (subcategoryId != null &&
        subcategoryId > 0 &&
        (search == null || search.trim().isEmpty)) {
      final list = (networkRes['prompts'] as List<PromptModel>?) ?? [];
      if (list.isNotEmpty) {
        _cachedSubcategoryPrompts[subcategoryId] = list;
      }
    }

    return networkRes;
  }

  static Future<Map<String, dynamic>> _fetchPromptsFromNetwork({
    int? subcategoryId,
    String? search,
    int page = 1,
    int perPage = 20,
    String sort = 'trending',
  }) async {
    try {
      final queryParams = <String, String>{
        'category_id': '3',
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort': sort,
      };

      if (subcategoryId != null && subcategoryId > 0) {
        queryParams['subcategory_id'] = subcategoryId.toString();
      }

      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final uri = Uri.parse('$baseUrl/prompts').replace(queryParameters: queryParams);
      final response = await http.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final dynamic pData = body['data'];
        
        List<PromptModel> list = [];
        int total = 0;
        int currentPage = page;
        int lastPage = 1;

        if (pData is Map) {
          final items = pData['data'];
          currentPage = int.tryParse(pData['current_page']?.toString() ?? '1') ?? page;
          lastPage = int.tryParse(pData['last_page']?.toString() ?? '1') ?? 1;
          total = int.tryParse(pData['total']?.toString() ?? '0') ?? 0;

          if (items is List) {
            list = items.map((i) {
              final p = PromptModel.fromJson(i as Map<String, dynamic>);
              p.isFavorite = favoritePromptIds.contains(p.id);
              return p;
            }).toList();
          }
        } else if (pData is List) {
          list = pData.map((i) {
            final p = PromptModel.fromJson(i as Map<String, dynamic>);
            p.isFavorite = favoritePromptIds.contains(p.id);
            return p;
          }).toList();
        }

        if (list.isNotEmpty) {
          return {
            'prompts': list,
            'total': total,
            'currentPage': currentPage,
            'lastPage': lastPage,
            'hasMore': currentPage < lastPage,
          };
        }
      }
    } catch (e) {
      debugPrint('API prompts offline/error, falling back to curated prompts: $e');
    }

    // Curated rich prompts with real prompt texts and images for every category
    return getCuratedPrompts(
      subcategoryId: subcategoryId,
      search: search,
      sort: sort,
      page: page,
      perPage: perPage,
    );
  }

  /// Curated dataset of prompts for all categories
  static Map<String, dynamic> getCuratedPrompts({
    int? subcategoryId,
    String? search,
    String sort = 'trending',
    int page = 1,
    int perPage = 20,
  }) {
    List<PromptModel> all = _buildAllCuratedPrompts();

    // Filter by subcategory
    if (subcategoryId != null && subcategoryId > 0) {
      all = all.where((p) => p.tags.contains(subcategoryId.toString()) || _matchesSubcategoryName(p, subcategoryId)).toList();
    }

    // Filter by search keyword
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      all = all.where((p) {
        return p.label.toLowerCase().contains(q) ||
            p.promptText.toLowerCase().contains(q) ||
            p.tags.any((t) => t.toLowerCase().contains(q)) ||
            p.categories.any((c) => c.toLowerCase().contains(q));
      }).toList();
    }

    // Sort
    if (sort == 'likes') {
      all.sort((a, b) => b.likes.compareTo(a.likes));
    } else if (sort == 'copies') {
      all.sort((a, b) => b.copyCount.compareTo(a.copyCount));
    } else if (sort == 'latest') {
      all.sort((a, b) => b.id.compareTo(a.id));
    } else {
      // trending
      all.sort((a, b) => (b.likes + b.copyCount).compareTo(a.likes + a.copyCount));
    }

    final total = all.length;
    final startIndex = (page - 1) * perPage;
    final endIndex = (startIndex + perPage < total) ? startIndex + perPage : total;
    final pagedList = (startIndex < total) ? all.sublist(startIndex, endIndex) : <PromptModel>[];

    return {
      'prompts': pagedList,
      'total': total,
      'currentPage': page,
      'lastPage': (total / perPage).ceil(),
      'hasMore': endIndex < total,
    };
  }

  static bool _matchesSubcategoryName(PromptModel prompt, int subcategoryId) {
    final catName = _getCategoryNameById(subcategoryId).toLowerCase();
    if (catName.isEmpty) return false;
    return prompt.categories.any((c) => c.toLowerCase().contains(catName)) ||
        prompt.tags.any((t) => t.toLowerCase().contains(catName));
  }

  static String _getCategoryNameById(int id) {
    switch (id) {
      case 78: return 'Beach Couple';
      case 79: return 'Latin Couple';
      case 80: return 'Arabic Couple';
      case 81: return 'Nile Romance';
      case 82: return 'Studio Editorial';
      case 83: return 'Cinematic Couple';
      case 84: return 'Travel Romance';
      case 85: return 'Sunset Date';
      case 86: return 'Haveli Romance';
      case 87: return 'Monsoon Rain';
      case 88: return 'Pre-Wedding';
      case 89: return 'Romantic Date';
      case 90: return 'Cafe Date';
      case 91: return 'Persian Couple';
      case 92: return 'Afro Couple';
      case 93: return 'Traditional Couple';
      case 94: return 'Desi Couple';
      case 95: return 'Nikkah Couple';
      case 96: return 'Rooftop Date';
      case 97: return 'Urban Couple';
      default: return '';
    }
  }

  static List<PromptModel> _buildAllCuratedPrompts() {
    final List<PromptModel> list = [
      // 1. Sunset Date (85)
      PromptModel(
        id: 101,
        label: 'Golden Hour Beach Kiss',
        promptText: 'Ultra-realistic 8k photo of a romantic couple on the beach during golden hour sunset, man holding woman close from behind, glowing orange and magenta sky reflected on wet sand, soft lens flare, cinematic lighting, photorealistic.',
        rawImageUrl: 'https://images.unsplash.com/photo-1518199266791-5375a83190b7?q=80&w=800',
        likes: 195,
        copyCount: 84,
        tags: ['85', 'Sunset Date', 'Golden Hour', 'Beach'],
        categories: ['Sunset Date'],
      ),
      PromptModel(
        id: 102,
        label: 'Lake Pier Sunset Embrace',
        promptText: 'Intimate cinematic portrait of a young couple on a wooden lake dock at sunset, warm golden backlight shining through woman\'s hair, silhouettes of pine trees, warm color grading, 8k, bokeh.',
        rawImageUrl: 'https://images.unsplash.com/photo-1529333166437-7750a6dd5a70?q=80&w=800',
        likes: 143,
        copyCount: 71,
        tags: ['85', 'Sunset Date', 'Lake', 'Pier'],
        categories: ['Sunset Date'],
      ),
      PromptModel(
        id: 103,
        label: 'Lavender Meadow Golden Walk',
        promptText: 'A loving couple walking hand-in-hand through a sunlit lavender meadow at sunset, warm golden beams, bride in flowing white dress, groom in linen shirt, joyful laughter, photorealistic 8k.',
        rawImageUrl: 'https://images.unsplash.com/photo-1515934751635-c81c6bc9a2d8?q=80&w=800',
        likes: 178,
        copyCount: 92,
        tags: ['85', 'Sunset Date', 'Meadow', 'Golden Walk'],
        categories: ['Sunset Date'],
      ),
      PromptModel(
        id: 104,
        label: 'Coastal Cliff Sunset Glow',
        promptText: 'Romantic couple embracing on a rocky cliff overlooking the ocean at sunset, dramatic golden hour clouds, wind in hair, cinematic composition, award-winning photography.',
        rawImageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=800',
        likes: 215,
        copyCount: 110,
        tags: ['85', 'Sunset Date', 'Cliff', 'Ocean'],
        categories: ['Sunset Date'],
      ),

      // 2. Studio Editorial (82)
      PromptModel(
        id: 201,
        label: 'Vogue Red Carpet Glamour',
        promptText: 'Vogue style editorial studio portrait of a glamorous couple, dark dramatic backdrop, warm rim lighting, man in tailored black tuxedo, woman in elegant crimson gown, confident romantic poses, 85mm lens, 8k.',
        rawImageUrl: 'https://images.unsplash.com/photo-1583939003579-730e3918a45a?q=80&w=800',
        likes: 245,
        copyCount: 130,
        tags: ['82', 'Studio Editorial', 'Vogue', 'Glamour'],
        categories: ['Studio Editorial'],
      ),
      PromptModel(
        id: 202,
        label: 'Modern Minimalist Studio',
        promptText: 'Contemporary minimalist studio photography of a stylish couple in neutral beige outfits, soft diffused daylight, artistic natural posing, close-up tender smile, editorial aesthetic.',
        rawImageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=800',
        likes: 167,
        copyCount: 88,
        tags: ['82', 'Studio Editorial', 'Minimalist', 'Chic'],
        categories: ['Studio Editorial'],
      ),
      PromptModel(
        id: 203,
        label: 'Classic Black & White Studio',
        promptText: 'High-contrast black and white editorial portrait of an elegant couple, timeless Hollywood glamour, classic tux and vintage gown, emotional gaze, sharp focus, 8k resolution.',
        rawImageUrl: 'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=800',
        likes: 189,
        copyCount: 95,
        tags: ['82', 'Studio Editorial', 'Black and White', 'Classic'],
        categories: ['Studio Editorial'],
      ),

      // 3. Cinematic Couple (83)
      PromptModel(
        id: 301,
        label: 'Rain Kiss Under Umbrella',
        promptText: 'Moody cinematic still of a couple sharing an intimate moment under a clear umbrella at night in the rain, glowing streetlamps with wet asphalt reflections, bokeh raindrops, film grain, 35mm movie scene.',
        rawImageUrl: 'https://images.unsplash.com/photo-1522673607200-164d1b6ce486?q=80&w=800',
        likes: 310,
        copyCount: 164,
        tags: ['83', 'Cinematic Couple', 'Rain', 'Night'],
        categories: ['Cinematic Couple'],
      ),
      PromptModel(
        id: 302,
        label: 'Neon City Lights Romance',
        promptText: 'Cyberpunk-inspired cinematic portrait of a stylish young couple on a rooftop overlooking Tokyo neon skyline at twilight, anamorphic lens flare, blue and magenta neon glow, filmic atmosphere.',
        rawImageUrl: 'https://images.unsplash.com/photo-1533105079780-92b9be482077?q=80&w=800',
        likes: 275,
        copyCount: 142,
        tags: ['83', 'Cinematic Couple', 'Neon', 'City'],
        categories: ['Cinematic Couple'],
      ),
      PromptModel(
        id: 303,
        label: 'Cobblestone Street Lanterns',
        promptText: 'Romantic couple walking down a cobblestone alley in old European town illuminated by glowing warm lanterns, misty atmosphere, cinematic depth of field, warm vintage color tone.',
        rawImageUrl: 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?q=80&w=800',
        likes: 220,
        copyCount: 115,
        tags: ['83', 'Cinematic Couple', 'Lanterns', 'Vintage'],
        categories: ['Cinematic Couple'],
      ),

      // 4. Travel Romance (84)
      PromptModel(
        id: 401,
        label: 'Paris Eiffel Tower Sunrise',
        promptText: 'Breathtaking romantic photo of a couple standing on Trocadero steps with the Eiffel Tower in background at pastel sunrise, woman in flowing blush dress, tender kiss, dreamy morning light, 8k.',
        rawImageUrl: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?q=80&w=800',
        likes: 380,
        copyCount: 210,
        tags: ['84', 'Travel Romance', 'Paris', 'Eiffel'],
        categories: ['Travel Romance'],
      ),
      PromptModel(
        id: 402,
        label: 'Santorini Blue Dome Kiss',
        promptText: 'Stunning travel photography of a couple on a white dome rooftop in Oia Santorini, deep blue Aegean sea and caldera in background, vibrant pink bougainvillea flowers, bright sun.',
        rawImageUrl: 'https://images.unsplash.com/photo-1515934751635-c81c6bc9a2d8?q=80&w=800',
        likes: 298,
        copyCount: 155,
        tags: ['84', 'Travel Romance', 'Santorini', 'Greece'],
        categories: ['Travel Romance'],
      ),
      PromptModel(
        id: 403,
        label: 'Venice Canal Gondola',
        promptText: 'Intimate portrait of a couple on a traditional gondola gliding through historic Venice canals, ancient stone bridges, warm afternoon Italian sunshine, cinematic travel romance.',
        rawImageUrl: 'https://images.unsplash.com/photo-1529333166437-7750a6dd5a70?q=80&w=800',
        likes: 240,
        copyCount: 118,
        tags: ['84', 'Travel Romance', 'Venice', 'Italy'],
        categories: ['Travel Romance'],
      ),

      // 5. Pre-Wedding (88)
      PromptModel(
        id: 501,
        label: 'Enchanted Forest Fairy Lights',
        promptText: 'Fairy-tale pre-wedding photoshoot in an enchanted pine forest with sunbeams piercing through tall trees, fairy lights on branches, bride in lace bridal gown, romantic embrace.',
        rawImageUrl: 'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=800',
        likes: 315,
        copyCount: 170,
        tags: ['88', 'Pre-Wedding', 'Forest', 'Fairy Lights'],
        categories: ['Pre-Wedding'],
      ),
      PromptModel(
        id: 502,
        label: 'Royal Palace Architecture',
        promptText: 'Grand pre-wedding portrait in front of historical marble palace architecture, majestic columns, flowing bridal veil catching the wind, elegant timeless royalty aesthetic.',
        rawImageUrl: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?q=80&w=800',
        likes: 260,
        copyCount: 135,
        tags: ['88', 'Pre-Wedding', 'Palace', 'Royalty'],
        categories: ['Pre-Wedding'],
      ),

      // 6. Romantic Date (89)
      PromptModel(
        id: 601,
        label: 'Candlelight Balcony Dinner',
        promptText: 'Warm intimate candlelight dinner scene for two on a private rustic balcony, glowing candles, wine glasses clinking, couple gazing lovingly at each other, romantic dinner date.',
        rawImageUrl: 'https://images.unsplash.com/photo-1518199266791-5375a83190b7?q=80&w=800',
        likes: 290,
        copyCount: 145,
        tags: ['89', 'Romantic Date', 'Candlelight', 'Dinner'],
        categories: ['Romantic Date'],
      ),
      PromptModel(
        id: 602,
        label: 'Campfire Stargazing Date',
        promptText: 'Cozy couple sitting by a gentle campfire under a starry night sky with Milky Way visible, acoustic guitar, warm fire glow illuminating their happy faces, cozy knitted sweaters.',
        rawImageUrl: 'https://images.unsplash.com/photo-1522673607200-164d1b6ce486?q=80&w=800',
        likes: 210,
        copyCount: 98,
        tags: ['89', 'Romantic Date', 'Campfire', 'Stars'],
        categories: ['Romantic Date'],
      ),

      // 7. Beach Couple (78)
      PromptModel(
        id: 701,
        label: 'Tropical Shoreline Run',
        promptText: 'Carefree romantic couple running barefoot through shallow turquoise ocean waves, warm tropical beach, splashing water droplets in sunlight, pure joy and happiness, 8k.',
        rawImageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=800',
        likes: 270,
        copyCount: 134,
        tags: ['78', 'Beach Couple', 'Ocean', 'Tropical'],
        categories: ['Beach Couple'],
      ),

      // 8. Cafe Date (90)
      PromptModel(
        id: 801,
        label: 'Parisian Sidewalk Bistro',
        promptText: 'Charming sidewalk bistro in Paris, couple sitting at a small round marble table sipping cappuccino, fresh croissants, cobblestone street, warm vintage European cafe vibe.',
        rawImageUrl: 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?q=80&w=800',
        likes: 235,
        copyCount: 112,
        tags: ['90', 'Cafe Date', 'Bistro', 'Coffee'],
        categories: ['Cafe Date'],
      ),

      // 9. Rooftop Date (96)
      PromptModel(
        id: 901,
        label: 'Manhattan Skyline Twilight',
        promptText: 'Glamorous couple holding champagne flutes on a luxury rooftop terrace overlooking glowing Manhattan skyline at twilight, fairy string lights above, modern romance.',
        rawImageUrl: 'https://images.unsplash.com/photo-1533105079780-92b9be482077?q=80&w=800',
        likes: 310,
        copyCount: 160,
        tags: ['96', 'Rooftop Date', 'Skyline', 'City'],
        categories: ['Rooftop Date'],
      ),

      // 10. Desi Couple (94)
      PromptModel(
        id: 1001,
        label: 'Royal Rajputana Lehenga',
        promptText: 'Breathtaking portrait of a regal Indian couple in traditional royal attire, groom in embroidered sherwani with turban, bride in heavily embellished crimson lehenga with antique gold jewelry, Udaipur palace backdrop.',
        rawImageUrl: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?q=80&w=800',
        likes: 395,
        copyCount: 225,
        tags: ['94', 'Desi Couple', 'Royal', 'Lehenga', 'Sherwani'],
        categories: ['Desi Couple'],
      ),
      PromptModel(
        id: 1002,
        label: 'Diya Lighting Celebration',
        promptText: 'Romantic couple lighting clay diyas together during festive celebration, glowing warm oil lamps, colorful marigold garlands, festive traditional smiles, photorealistic.',
        rawImageUrl: 'https://images.unsplash.com/photo-1583939003579-730e3918a45a?q=80&w=800',
        likes: 320,
        copyCount: 180,
        tags: ['94', 'Desi Couple', 'Diya', 'Festive'],
        categories: ['Desi Couple'],
      ),

      // 11. Nikkah Couple (95)
      PromptModel(
        id: 1101,
        label: 'Marble Mosque Nikkah Grace',
        promptText: 'Serene and graceful portrait of an Islamic couple after their Nikkah ceremony, bride in pastel ivory and rose gold abaya with delicate embroidery, groom in crisp white thobe and waistcoat, white marble arches.',
        rawImageUrl: 'https://images.unsplash.com/photo-1583939003579-730e3918a45a?q=80&w=800',
        likes: 410,
        copyCount: 240,
        tags: ['95', 'Nikkah Couple', 'Mosque', 'Nikkah', 'Abaya'],
        categories: ['Nikkah Couple'],
      ),
      PromptModel(
        id: 1102,
        label: 'Golden Minaret Sunset Dua',
        promptText: 'Majestic silhouette of a newly married Nikkah couple standing on a terrace overlooking historic mosque domes at golden sunset, warm golden peaceful glow, serene spiritual love.',
        rawImageUrl: 'https://images.unsplash.com/photo-1529333166437-7750a6dd5a70?q=80&w=800',
        likes: 345,
        copyCount: 195,
        tags: ['95', 'Nikkah Couple', 'Sunset', 'Dua'],
        categories: ['Nikkah Couple'],
      ),

      // 12. Latin Couple (79)
      PromptModel(
        id: 1201,
        label: 'Old Havana Salsa Romance',
        promptText: 'Vibrant and passionate Latin couple in front of colorful pastel colonial walls in Old Havana, vintage classic car in background, lively tropical flowers, warm Caribbean sun.',
        rawImageUrl: 'https://images.unsplash.com/photo-1522673607200-164d1b6ce486?q=80&w=800',
        likes: 250,
        copyCount: 120,
        tags: ['79', 'Latin Couple', 'Havana', 'Salsa'],
        categories: ['Latin Couple'],
      ),

      // 13. Arabic Couple (80)
      PromptModel(
        id: 1301,
        label: 'Dubai Desert Sunset Dunes',
        promptText: 'Cinematic portrait of a majestic Arabic couple standing atop sweeping golden sand dunes in Dubai desert, wind flowing through bride\'s emerald green satin gown, golden sunset horizon.',
        rawImageUrl: 'https://images.unsplash.com/photo-1609234656388-0ff363383899?q=80&w=800',
        likes: 330,
        copyCount: 175,
        tags: ['80', 'Arabic Couple', 'Dubai', 'Desert'],
        categories: ['Arabic Couple'],
      ),

      // 14. Persian Couple (91)
      PromptModel(
        id: 1401,
        label: 'Sofreh Aghd Royal Mirror',
        promptText: 'Exquisite Persian wedding ceremony (Sofreh Aghd), couple sitting before a traditional ornate mirror, crystal candelabras, decorated sugar cones, elegant royal Persian attire.',
        rawImageUrl: 'https://images.unsplash.com/photo-1529333166437-7750a6dd5a70?q=80&w=800',
        likes: 275,
        copyCount: 140,
        tags: ['91', 'Persian Couple', 'Sofreh Aghd', 'Ceremony'],
        categories: ['Persian Couple'],
      ),

      // 15. Afro Couple (92)
      PromptModel(
        id: 1501,
        label: 'Vibrant Ankara Royalty',
        promptText: 'Stunning African couple in coordinated rich Ankara and Kente print regal garments, proud graceful poses, golden hour glow, authentic cultural elegance, 8k.',
        rawImageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=800',
        likes: 320,
        copyCount: 165,
        tags: ['92', 'Afro Couple', 'Ankara', 'Royalty'],
        categories: ['Afro Couple'],
      ),

      // 16. Urban Couple (97)
      PromptModel(
        id: 1601,
        label: 'Brooklyn Bridge Dusk Walk',
        promptText: 'Cool contemporary couple walking hand in hand along Brooklyn Bridge promenade at dusk, New York skyline twinkling, trendy leather jackets, street style romance.',
        rawImageUrl: 'https://images.unsplash.com/photo-1515934751635-c81c6bc9a2d8?q=80&w=800',
        likes: 285,
        copyCount: 150,
        tags: ['97', 'Urban Couple', 'Brooklyn', 'New York'],
        categories: ['Urban Couple'],
      ),
    ];

    for (final p in list) {
      p.isFavorite = favoritePromptIds.contains(p.id);
    }

    return list;
  }

  static List<CardPromptModel>? _cachedAllCards;

  /// Fetch all card prompts across pages and cache in memory
  static Future<List<CardPromptModel>> _fetchAllCardPromptsFromApi() async {
    if (_cachedAllCards != null && _cachedAllCards!.isNotEmpty) {
      return _cachedAllCards!;
    }

    final firstUri = Uri.parse('$baseUrl/card-prompts?page=1&limit=100');
    final firstResp = await http.get(firstUri).timeout(const Duration(seconds: 10));
    if (firstResp.statusCode != 200) return [];

    final Map<String, dynamic> firstBody = jsonDecode(firstResp.body);
    final dynamic firstData = firstBody['data'];

    final List<CardPromptModel> all = [];
    int lastPage = 1;

    void addRawCards(dynamic raw) {
      if (raw is List) {
        for (final c in raw) {
          final card = CardPromptModel.fromJson(c as Map<String, dynamic>);
          card.isFavorite = favoriteCardIds.contains(card.id);
          all.add(card);
        }
      }
    }

    if (firstData is Map) {
      addRawCards(firstData['cards']);
      lastPage = int.tryParse(firstData['last_page']?.toString() ?? '1') ?? 1;
    } else if (firstData is List) {
      addRawCards(firstData);
    }

    if (lastPage > 1) {
      final futures = <Future<http.Response>>[];
      for (int p = 2; p <= lastPage; p++) {
        final uri = Uri.parse('$baseUrl/card-prompts?page=$p&limit=100');
        futures.add(http.get(uri).timeout(const Duration(seconds: 10)));
      }
      final responses = await Future.wait(futures);
      for (final resp in responses) {
        if (resp.statusCode == 200) {
          final Map<String, dynamic> body = jsonDecode(resp.body);
          final dynamic data = body['data'];
          if (data is Map) {
            addRawCards(data['cards']);
          } else if (data is List) {
            addRawCards(data);
          }
        }
      }
    }

    // Deduplicate by card id while preserving order
    final seen = <int>{};
    final unique = <CardPromptModel>[];
    for (final c in all) {
      if (seen.add(c.id)) unique.add(c);
    }

    if (unique.isNotEmpty) {
      _cachedAllCards = unique;
    }
    return unique;
  }

  /// Fetch Anniversary (categoryId: 3) or Wedding (categoryId: 1) Card Prompts
  static Future<List<CardPromptModel>> fetchCardPrompts({
    int categoryId = 3,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final allCards = await _fetchAllCardPromptsFromApi();
      final filtered = allCards
          .where((c) => c.categoryId == categoryId)
          .map((c) {
            c.isFavorite = favoriteCardIds.contains(c.id);
            return c;
          })
          .toList();

      if (filtered.isNotEmpty) {
        final start = (page - 1) * limit;
        if (start >= filtered.length) return [];
        final end = (start + limit) > filtered.length ? filtered.length : (start + limit);
        return filtered.sublist(start, end);
      }
    } catch (e) {
      debugPrint('Error fetching card prompts: $e');
    }

    return getCuratedCardPrompts(categoryId: categoryId);
  }

  /// Curated fallback card prompts
  static List<CardPromptModel> getCuratedCardPrompts({int categoryId = 3}) {
    if (categoryId == 1) {
      // Wedding cards
      return [
        CardPromptModel(
          id: 201,
          categoryId: 1,
          categoryName: 'Wedding Cards',
          title: 'Happy Wedding Floral Gold',
          rawImageUrl: 'assets/images/card_wedding.webp',
          promptTemplate: 'Elegant Happy Wedding invitation card with blooming pink roses, gold leaf borders, soft watercolor background, cursive calligraphy for [BRIDE_NAME] and [GROOM_NAME], Venue: [VENUE], Date: [DATE].',
          placeholders: ['BRIDE_NAME', 'GROOM_NAME', 'VENUE', 'DATE'],
          defaultValues: {
            'BRIDE_NAME': 'Sarah',
            'GROOM_NAME': 'David',
            'VENUE': 'The Grand Palace',
            'DATE': 'October 25, 2026',
          },
          copyCount: 142,
          likesCount: 280,
          isFavorite: favoriteCardIds.contains(201),
        ),
        CardPromptModel(
          id: 202,
          categoryId: 1,
          categoryName: 'Wedding Cards',
          title: 'Together Forever Sacred Knot',
          rawImageUrl: 'assets/images/card_anniversary.webp',
          promptTemplate: 'Romantic Together Forever wedding card with double intertwined gold wedding rings, soft cream silk texture, luxury serif text celebrating [BRIDE_NAME] & [GROOM_NAME], [VENUE], [DATE].',
          placeholders: ['BRIDE_NAME', 'GROOM_NAME', 'VENUE', 'DATE'],
          defaultValues: {
            'BRIDE_NAME': 'Ayesha',
            'GROOM_NAME': 'Hamza',
            'VENUE': 'Royal Palm Golf Club',
            'DATE': 'December 12, 2026',
          },
          copyCount: 118,
          likesCount: 235,
          isFavorite: favoriteCardIds.contains(202),
        ),
      ];
    }

    // Anniversary cards
    return [
      CardPromptModel(
        id: 101,
        categoryId: 3,
        categoryName: 'Anniversary Cards',
        title: 'Happy Anniversary Red Roses',
        rawImageUrl: 'assets/images/card_anniversary.webp',
        promptTemplate: 'Luxury Happy Anniversary card with rich red velvet roses in corners, golden filigree borders, delicate heart flourish, celebrating [YEARS] years of true love for [COUPLE_NAMES], Date: [DATE], Venue: [VENUE].',
        placeholders: ['YEARS', 'COUPLE_NAMES', 'DATE', 'VENUE'],
        defaultValues: {
          'YEARS': '5th',
          'COUPLE_NAMES': 'Ayesha & Hamza',
          'DATE': 'November 24, 2026',
          'VENUE': 'Pearl Continental Hotel',
        },
        copyCount: 195,
        likesCount: 340,
        isFavorite: favoriteCardIds.contains(101),
      ),
      CardPromptModel(
        id: 102,
        categoryId: 3,
        categoryName: 'Anniversary Cards',
        title: 'Golden Bokeh Anniversary Wishes',
        rawImageUrl: 'assets/images/card_wedding.webp',
        promptTemplate: 'Dark luxury Happy Anniversary card with sparkling golden fairy bokeh lights, glowing golden heart ribbon, gold foil typography for [COUPLE_NAMES], celebrating [YEARS] of togetherness, [DATE].',
        placeholders: ['YEARS', 'COUPLE_NAMES', 'DATE'],
        defaultValues: {
          'YEARS': '1st',
          'COUPLE_NAMES': 'Emma & Liam',
          'DATE': 'December 05, 2026',
        },
        copyCount: 165,
        likesCount: 295,
        isFavorite: favoriteCardIds.contains(102),
      ),
    ];
  }

  /// Fetch combined Anniversary & Wedding cards for the home section
  static Future<List<CardPromptModel>> fetchHomeCards() async {
    try {
      final results = await Future.wait([
        fetchCardPrompts(categoryId: 3, page: 1, limit: 10),
        fetchCardPrompts(categoryId: 1, page: 1, limit: 10),
      ]);
      final List<CardPromptModel> combined = [];
      final anniv = results[0];
      final wedding = results[1];
      final maxLen = anniv.length > wedding.length ? anniv.length : wedding.length;
      for (int i = 0; i < maxLen; i++) {
        if (i < anniv.length) combined.add(anniv[i]);
        if (i < wedding.length) combined.add(wedding[i]);
      }
      if (combined.isNotEmpty) return combined;
    } catch (e) {
      debugPrint('Error fetching combined home cards: $e');
    }

    final annivFallback = getCuratedCardPrompts(categoryId: 3);
    final weddingFallback = getCuratedCardPrompts(categoryId: 1);
    return [...annivFallback, ...weddingFallback];
  }

  /// Record Copy or Like interaction
  static Future<bool> postPromptStats({
    required int promptId,
    required String action,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/prompts/stats');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'prompt_id': promptId,
          'action': action,
        }),
      ).timeout(const Duration(seconds: 6));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  /// Single Prompt Details
  static Future<PromptModel?> fetchPromptDetails(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/prompts/$id');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final dynamic data = body['data'] ?? body;
        if (data is Map<String, dynamic>) {
          final prompt = PromptModel.fromJson(data);
          prompt.isFavorite = favoritePromptIds.contains(prompt.id);
          return prompt;
        }
      }
    } catch (_) {}

    final all = _buildAllCuratedPrompts();
    final found = all.where((p) => p.id == id).toList();
    if (found.isNotEmpty) return found.first;
    return null;
  }

  /// Record Card Copy Event
  static Future<bool> postCardCopy(int cardId) async {
    try {
      final uri = Uri.parse('$baseUrl/card-prompts/$cardId/copy');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 6));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  /// Toggle prompt favorite (persisted locally)
  static bool toggleFavoritePrompt(PromptModel prompt) {
    if (favoritePromptIds.contains(prompt.id)) {
      favoritePromptIds.remove(prompt.id);
      favoritePrompts.removeWhere((p) => p.id == prompt.id);
      prompt.isFavorite = false;
      _saveFavoritesToLocal();
      return false;
    } else {
      favoritePromptIds.add(prompt.id);
      favoritePrompts.removeWhere((p) => p.id == prompt.id);
      favoritePrompts.insert(0, prompt);
      prompt.isFavorite = true;
      _saveFavoritesToLocal();
      return true;
    }
  }

  /// Toggle card favorite (persisted locally)
  static bool toggleFavoriteCard(CardPromptModel card) {
    if (favoriteCardIds.contains(card.id)) {
      favoriteCardIds.remove(card.id);
      favoriteCards.removeWhere((c) => c.id == card.id);
      card.isFavorite = false;
      _saveFavoritesToLocal();
      return false;
    } else {
      favoriteCardIds.add(card.id);
      favoriteCards.removeWhere((c) => c.id == card.id);
      favoriteCards.insert(0, card);
      card.isFavorite = true;
      _saveFavoritesToLocal();
      return true;
    }
  }

  /// Add prompt to history (persisted locally)
  static void addPromptToHistory(PromptModel prompt) {
    promptHistory.removeWhere((p) => p.id == prompt.id);
    promptHistory.insert(0, prompt);
    promptHistoryTimestamps[prompt.id] = DateTime.now();
    if (promptHistory.length > 50) {
      final removed = promptHistory.removeLast();
      promptHistoryTimestamps.remove(removed.id);
    }
    _saveHistoryToLocal();
    historyVersion.value++;
  }

  /// Add card to history (persisted locally)
  static void addCardToHistory(CardPromptModel card) {
    cardHistory.removeWhere((c) => c.id == card.id);
    cardHistory.insert(0, card);
    if (cardHistory.length > 50) {
      cardHistory.removeLast();
    }
    _saveHistoryToLocal();
    historyVersion.value++;
  }

  /// Clear prompt history (persisted locally)
  static void clearPromptHistory() {
    promptHistory.clear();
    promptHistoryTimestamps.clear();
    _saveHistoryToLocal();
    historyVersion.value++;
  }
}
