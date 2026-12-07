import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';
import 'package:couple_anniversary_app/screens/categories/widgets/category_image_helper.dart';
import 'package:couple_anniversary_app/screens/search/view/search_screen.dart';
import 'package:couple_anniversary_app/screens/view_all/view/prompts_view_all_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onFavorites;

  const CategoriesScreen({
    super.key,
    this.onBack,
    this.onFavorites,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final cachedCats = ApiService.cachedSubcategories;
    if (cachedCats != null && cachedCats.isNotEmpty) {
      _categories = List<CategoryModel>.from(cachedCats);
      _isLoading = false;
    } else {
      _loadCategories();
    }
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    final cats = await ApiService.fetchSubcategories();

    if (mounted) {
      setState(() {
        _categories = cats;
        _isLoading = false;
      });
    }
  }

  void _openCategory(CategoryModel category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PromptsViewAllScreen(initialCategory: category),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Minimal, clean App Bar (no heart icon, no decorative elements)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              child: Row(
                children: [
                  if (widget.onBack != null) ...[
                    GestureDetector(
                      onTap: widget.onBack,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface(context),
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.cardBorder(context)),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 17,
                          color: AppColors.textColor(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      'Categories',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: AppColors.textColor(context),
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SearchScreen(),
                        ),
                      ).then((_) {
                        if (mounted) setState(() {});
                      });
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface(context),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.cardBorder(context)),
                      ),
                      child: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.textColor(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Pinterest-inspired 2-column Category Cards Grid directly below App Bar
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadCategories,
                child: _isLoading
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                        child: _buildShimmerGrid(),
                      )
                    : SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                        child: _buildPinterestGrid(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    final leftColumn = <Widget>[];
    final rightColumn = <Widget>[];

    for (int i = 0; i < 6; i++) {
      final double cardHeight = (i % 3 == 0) ? 236 : 206;
      final item = Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(
              width: double.infinity,
              height: cardHeight,
              borderRadius: 20,
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: ShimmerBox(width: 100, height: 14, borderRadius: 6),
            ),
          ],
        ),
      );
      if (i.isEven) {
        leftColumn.add(item);
      } else {
        rightColumn.add(item);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: leftColumn)),
        const SizedBox(width: 12),
        Expanded(child: Column(children: rightColumn)),
      ],
    );
  }

  Widget _buildPinterestGrid() {
    final leftColumn = <Widget>[];
    final rightColumn = <Widget>[];

    for (int i = 0; i < _categories.length; i++) {
      final category = _categories[i];
      // Subtle Pinterest-style staggered heights
      final double cardHeight = (i % 3 == 0) ? 236 : 206;

      final card = Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: _MinimalCategoryCard(
          category: category,
          height: cardHeight,
          onTap: () => _openCategory(category),
        ),
      );

      if (i.isEven) {
        leftColumn.add(card);
      } else {
        rightColumn.add(card);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: leftColumn)),
        const SizedBox(width: 12),
        Expanded(child: Column(children: rightColumn)),
      ],
    );
  }
}

class _MinimalCategoryCard extends StatelessWidget {
  final CategoryModel category;
  final double height;
  final VoidCallback onTap;

  const _MinimalCategoryCard({
    required this.category,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: height,
            decoration: BoxDecoration(
              color: AppColors.cardSurface(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.cardBorder(context)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.isDark(context)
                      ? Colors.black.withValues(alpha: 0.25)
                      : AppColors.cardShadow,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CategoryImageHelper.buildThumbnail(
                category,
                width: double.infinity,
                height: double.infinity,
                borderRadius: 0,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
