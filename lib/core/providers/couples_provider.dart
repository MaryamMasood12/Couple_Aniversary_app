import 'package:flutter/foundation.dart';
import 'package:couple_anniversary_app/core/models/couples_models.dart';
import 'package:couple_anniversary_app/core/services/couples_api_service.dart';

class CouplesProvider extends ChangeNotifier {
  final CouplesApiService _api = CouplesApiService();

  List<CoupleSubcategory> _subcategories = [];
  int? _selectedSubcategoryId;

  List<CouplePrompt> _prompts = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _error;
  String _currentSort = 'trending';
  String _searchQuery = '';

  List<CoupleCardPrompt> _weddingCards = [];
  List<CoupleCardPrompt> _anniversaryCards = [];
  bool _isLoadingCards = false;

  List<CoupleSubcategory> get subcategories => _subcategories;
  int? get selectedSubcategoryId => _selectedSubcategoryId;
  List<CouplePrompt> get prompts => _prompts;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String get currentSort => _currentSort;
  String get searchQuery => _searchQuery;

  List<CoupleCardPrompt> get weddingCards => _weddingCards;
  List<CoupleCardPrompt> get anniversaryCards => _anniversaryCards;
  bool get isLoadingCards => _isLoadingCards;

  Future<void> init() async {
    await Future.wait([
      fetchSubcategories(),
      fetchPrompts(refresh: true),
      fetchCards(),
    ]);
  }

  Future<void> fetchSubcategories() async {
    try {
      _subcategories = await _api.getSubcategories();
      notifyListeners();
    } catch (_) {}
  }

  void selectSubcategory(int? subcategoryId) {
    if (_selectedSubcategoryId == subcategoryId) return;
    _selectedSubcategoryId = subcategoryId;
    fetchPrompts(refresh: true);
  }

  void setSort(String sort) {
    if (_currentSort == sort) return;
    _currentSort = sort;
    fetchPrompts(refresh: true);
  }

  void search(String query) {
    _searchQuery = query.trim();
    fetchPrompts(refresh: true);
  }

  Future<void> fetchPrompts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.getPrompts(
        page: 1,
        perPage: 20,
        subcategoryId: _selectedSubcategoryId,
        sort: _currentSort,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );

      _prompts = res;
      _hasMore = res.length >= 20;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMorePrompts() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final newItems = await _api.getPrompts(
        page: nextPage,
        perPage: 20,
        subcategoryId: _selectedSubcategoryId,
        sort: _currentSort,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );

      _currentPage = nextPage;
      if (newItems.isEmpty || newItems.length < 20) {
        _hasMore = false;
      }

      final existingIds = _prompts.map((p) => p.id).toSet();
      _prompts.addAll(newItems.where((p) => !existingIds.contains(p.id)));
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchCards() async {
    _isLoadingCards = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _api.getCardPrompts(categoryId: 1, page: 1, limit: 20), // Wedding
        _api.getCardPrompts(categoryId: 3, page: 1, limit: 20), // Anniversary
      ]);

      _weddingCards = results[0];
      _anniversaryCards = results[1];
    } catch (_) {
    } finally {
      _isLoadingCards = false;
      notifyListeners();
    }
  }

  void onCopyPrompt(CouplePrompt prompt) {
    _api.recordPromptCopy(prompt.id);
  }

  void onLikePrompt(CouplePrompt prompt) {
    _api.recordPromptLike(prompt.id);
  }

  void onCopyCard(CoupleCardPrompt card) {
    _api.recordCardCopy(card.id);
  }
}
