import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/view/category_prompt_generate_screen.dart';
import 'package:couple_anniversary_app/screens/settings/view/settings_screen.dart';

class SearchScreen extends StatefulWidget {
  final CategoryModel? initialCategory;

  const SearchScreen({
    super.key,
    this.initialCategory,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<PromptModel> _prompts = [];
  bool _isLoadingPrompts = true;

  @override
  void initState() {
    super.initState();
    final cached =
        ApiService.getCachedSubcategoryPrompts(widget.initialCategory?.id);
    if (cached != null && cached.isNotEmpty) {
      _prompts = List<PromptModel>.from(cached);
      _isLoadingPrompts = false;
    } else {
      _loadAllPrompts();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadAllPrompts() async {
    setState(() => _isLoadingPrompts = true);

    final query = _searchController.text.trim();
    final List<PromptModel> allCollected = [];
    int page = 1;
    bool hasMore = true;

    while (hasMore) {
      final res = await ApiService.fetchPrompts(
        subcategoryId: widget.initialCategory?.id,
        search: query,
        sort: 'trending',
        page: page,
        perPage: 100,
      );

      final batch = (res['prompts'] as List<PromptModel>?) ?? [];
      allCollected.addAll(batch);
      hasMore = (res['hasMore'] as bool?) ?? false;
      page++;
      if (batch.isEmpty) break;
    }

    if (mounted) {
      setState(() {
        _prompts = allCollected;
        _isLoadingPrompts = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      body: SafeArea(
        child: Column(
          children: [
            // Clean Top Bar: Back, Title, Filter icon, Settings icon
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Row(
                children: [
                  _CircleActionBtn(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Search Prompts',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textColor(context),
                      ),
                    ),
                  ),
                  _CircleActionBtn(
                    icon: Icons.settings_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SettingsScreen(
                            onBack: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Search Input Field
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.inputBackground(context),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.cardBorder(context)),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.25)
                          : AppColors.cardShadow,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  focusNode: _focusNode,
                  autofocus: true,
                  onChanged: (_) => _loadAllPrompts(),
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textColor(context),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search all prompts...',
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textMutedColor(context),
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                      size: 21,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textMutedColor(context),
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _loadAllPrompts();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ),

            // Minimal Prompts Grid (no horizontal category filters)
            Expanded(
              child: _isLoadingPrompts
                  ? GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.78,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: 6,
                      itemBuilder: (_, _) => const ShimmerBox(borderRadius: 18),
                    )
                  : _prompts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 46,
                                color: AppColors.textMutedColor(context),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No prompts found',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textColor(context),
                                ),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.78,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _prompts.length,
                          itemBuilder: (context, index) {
                            final prompt = _prompts[index];
                            return _MinimalSearchPromptCard(
                              prompt: prompt,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CategoryPromptGenerateScreen(
                                            prompt: prompt),
                                  ),
                                ).then((_) => setState(() {}));
                              },
                              onFavoriteToggle: () {
                                setState(() {
                                  ApiService.toggleFavoritePrompt(prompt);
                                });
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleActionBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;

  const _CircleActionBtn({
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : AppColors.cardSurface(context),
          shape: BoxShape.circle,
          border: Border.all(
            color:
                isPrimary ? AppColors.primary : AppColors.cardBorder(context),
          ),
        ),
        child: Icon(
          icon,
          size: 19,
          color: isPrimary ? Colors.white : AppColors.textColor(context),
        ),
      ),
    );
  }
}

class _MinimalSearchPromptCard extends StatelessWidget {
  final PromptModel prompt;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const _MinimalSearchPromptCard({
    required this.prompt,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface(context),
          borderRadius: BorderRadius.circular(18),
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
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              prompt.fullImageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: prompt.fullImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const ShimmerBox(borderRadius: 18),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.subtleContainer(context),
                        child: const Icon(Icons.favorite_rounded,
                            color: AppColors.primary),
                      ),
                    )
                  : Container(
                      color: AppColors.subtleContainer(context),
                      child: const Icon(Icons.favorite_rounded,
                          color: AppColors.primary),
                    ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onFavoriteToggle,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      prompt.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: prompt.isFavorite
                          ? AppColors.primary
                          : Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
