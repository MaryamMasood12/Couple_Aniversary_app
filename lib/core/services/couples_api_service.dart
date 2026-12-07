import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:couple_anniversary_app/core/models/couples_models.dart';

class CouplesApiService {
  static const String _baseUrl = 'https://megaprompthub.flutterapis.space/api';
  static const String imageBaseUrl = 'https://megaprompthub.flutterapis.space';
  final http.Client _client = http.Client();

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  /// Image URL Resolution Helper
  static String formatImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$imageBaseUrl${path.startsWith('/') ? '' : '/'}$path';
  }

  /// 1. Get Couples Styles / Subcategories
  /// GET /api/categories?parent_id=3
  Future<List<CoupleSubcategory>> getSubcategories() async {
    final uri = Uri.parse('$_baseUrl/categories?parent_id=3');
    final response = await _client.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final list = (json['data']?['all'] ??
          json['data']?['categories'] ??
          json['data']?['subcategories'] ??
          []) as List;
      return list.map((e) => CoupleSubcategory.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load couples subcategories: ${response.statusCode}');
  }

  /// 2. Get Couples Prompts with 20-by-20 Pagination
  /// GET /api/prompts?category_id=3&page=1&per_page=20&sort=trending
  Future<List<CouplePrompt>> getPrompts({
    int page = 1,
    int perPage = 20,
    int? subcategoryId,
    String sort = 'trending',
    String? search,
  }) async {
    final params = <String, String>{
      'category_id': '3',
      'page': page.toString(),
      'per_page': perPage.toString(),
      'sort': sort,
    };

    if (subcategoryId != null && subcategoryId > 0) {
      params['subcategory_id'] = subcategoryId.toString();
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    final uri = Uri.parse('$_baseUrl/prompts').replace(queryParameters: params);
    final response = await _client.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final dynamic raw = json['data'];
      final List list;
      if (raw is Map) {
        list = (raw['data'] ?? raw['prompts'] ?? []) as List;
      } else if (raw is List) {
        list = raw;
      } else {
        list = [];
      }
      return list.map((e) => CouplePrompt.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load couple prompts: ${response.statusCode}');
  }

  /// 3. Single Prompt Details
  /// GET /api/prompts/{id}
  Future<CouplePrompt?> getPromptDetails(int id) async {
    try {
      final uri = Uri.parse('$_baseUrl/prompts/$id');
      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final data = json['data'] ?? json;
        if (data is Map<String, dynamic>) {
          return CouplePrompt.fromJson(data);
        }
      }
    } catch (_) {}
    return null;
  }

  /// 4. Record Prompt Copy Event
  /// POST /api/prompts/stats (Body: {"prompt_id": ID, "action": "copy"})
  Future<void> recordPromptCopy(int promptId) async {
    try {
      final uri = Uri.parse('$_baseUrl/prompts/stats');
      await _client.post(
        uri,
        headers: _headers,
        body: jsonEncode({'prompt_id': promptId, 'action': 'copy'}),
      );
    } catch (_) {}
  }

  /// 5. Record Prompt Like Event
  /// POST /api/prompts/stats (Body: {"prompt_id": ID, "action": "like"})
  Future<void> recordPromptLike(int promptId) async {
    try {
      final uri = Uri.parse('$_baseUrl/prompts/stats');
      await _client.post(
        uri,
        headers: _headers,
        body: jsonEncode({'prompt_id': promptId, 'action': 'like'}),
      );
    } catch (_) {}
  }

  /// 6. Couple & Wedding Cards Studio (Templates)
  /// GET /api/card-prompts?category_id=1&page=1&limit=20 (1 = Wedding, 3 = Anniversary)
  Future<List<CoupleCardPrompt>> getCardPrompts({
    int categoryId = 1,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/card-prompts?category_id=$categoryId&page=$page&limit=$limit');
      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final dynamic rawCards = json['data']?['cards'] ?? json['data'];
        if (rawCards is List) {
          return rawCards
              .map((e) => CoupleCardPrompt.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }

  /// 7. Record Card Copy Event
  /// POST /api/card-prompts/{id}/copy
  Future<void> recordCardCopy(int cardId) async {
    try {
      final uri = Uri.parse('$_baseUrl/card-prompts/$cardId/copy');
      await _client.post(uri, headers: _headers);
    } catch (_) {}
  }
}
