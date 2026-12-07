import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/screens/home/widgets/home_header.dart';
import 'package:couple_anniversary_app/screens/home/widgets/hero_banner.dart';
import 'package:couple_anniversary_app/screens/home/widgets/ai_prompts_section.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/view/category_prompt_generate_screen.dart';
import 'package:couple_anniversary_app/screens/view_all/view/prompts_view_all_screen.dart';
import 'package:couple_anniversary_app/screens/favorites/view/favorites_screen.dart';
import 'package:couple_anniversary_app/screens/templates/view/anniversary_templates_screen.dart';
import 'package:couple_anniversary_app/screens/categories/view/categories_screen.dart';
import 'package:couple_anniversary_app/screens/search/view/search_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToCategories;

  const HomeScreen({
    super.key,
    this.onNavigateToCategories,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  List<PromptModel> _prompts = [];
  bool _isLoadingPrompts = true;

  @override
  void initState() {
    super.initState();
    final cached = ApiService.cachedAllPrompts;
    if (cached != null && cached.isNotEmpty) {
      _prompts = List<PromptModel>.from(cached);
      _isLoadingPrompts = false;
    } else {
      _loadAllData();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    await _loadPrompts();
  }

  Future<void> _loadPrompts() async {
    setState(() {
      _isLoadingPrompts = true;
    });

    final res = await ApiService.fetchPrompts(
      sort: 'trending',
      page: 1,
      perPage: 100,
    );

    final List<PromptModel> list = res['prompts'] as List<PromptModel>;

    if (mounted) {
      setState(() {
        _prompts = list;
        _isLoadingPrompts = false;
      });
    }
  }

  void _copyPrompt(PromptModel prompt) {
    Clipboard.setData(ClipboardData(text: prompt.promptText));
    ApiService.addPromptToHistory(prompt);
    ApiService.postPromptStats(promptId: prompt.id, action: 'copy');

    setState(() {
      prompt.copyCount++;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 19),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Prompt copied to clipboard!',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openTemplatesScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AnniversaryTemplatesScreen(),
      ),
    );
  }

  void _openCategories() {
    if (widget.onNavigateToCategories != null) {
      widget.onNavigateToCategories!();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CategoriesScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground(context),
        body: SafeArea(
          top: true,
          bottom: false,
          child: Column(
            children: [
              // Simplified Top Header with Search & Favorites icons
              HomeHeader(
                onSearchTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SearchScreen(),
                    ),
                  ).then((_) => setState(() {}));
                },
                onFavoritesTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FavoritesScreen(),
                    ),
                  ).then((_) => setState(() {}));
                },
              ),

              // Scrollable Content
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadAllData,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Minimal Hero Banner
                        HeroBanner(
                          prompts: _prompts,
                          onTemplatesTap: _openTemplatesScreen,
                          onExploreTap: () {
                            _scrollController.animateTo(
                              360,
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          },
                          onPromptTap: (prompt) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryPromptGenerateScreen(
                                    prompt: prompt),
                              ),
                            ).then((_) => setState(() {}));
                          },
                        ),
                        const SizedBox(height: 16),

                        // Categories & Templates Cards below Hero Card
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: [
                              Expanded(
                                child: _VisualFeatureCard(
                                  title: 'Categories',
                                  subtitle: '',
                                  icon: Icons.grid_view_rounded,
                                  imageAsset:
                                      'assets/images/dreamy_romance_hearts.webp',
                                  isTiltedCard: false,
                                  onTap: _openCategories,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _VisualFeatureCard(
                                  title: 'Templates',
                                  subtitle: '',
                                  icon: Icons.photo_library_outlined,
                                  imageAsset: 'assets/onboard2.webp',
                                  isTiltedCard: true,
                                  onTap: _openTemplatesScreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // All Prompts Section below Categories & Templates
                        AiPromptsSection(
                          prompts: _prompts,
                          isLoading: _isLoadingPrompts,
                          savedCount: ApiService.favoritePromptIds.length,
                          onViewAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PromptsViewAllScreen(),
                              ),
                            ).then((_) => setState(() {}));
                          },
                          onPromptTap: (prompt) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryPromptGenerateScreen(
                                    prompt: prompt),
                              ),
                            ).then((_) => setState(() {}));
                          },
                          onFavoriteToggle: (prompt) {
                            setState(() {
                              ApiService.toggleFavoritePrompt(prompt);
                            });
                          },
                          onCopyTap: _copyPrompt,
                        ),
                        const SizedBox(height: 80),
                      ],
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

class _VisualFeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String imageAsset;
  final bool isTiltedCard;
  final VoidCallback onTap;

  const _VisualFeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.imageAsset,
    required this.isTiltedCard,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 158,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.30),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.28)
                  : AppColors.cardShadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Full-bleed background image for both Categories & Templates
              Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                alignment:
                    isTiltedCard ? Alignment.center : Alignment.centerRight,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.80),
                      Colors.black.withValues(alpha: 0.45),
                      Colors.black.withValues(alpha: 0.10),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),

              // Left-side Icon, Title, Subtitle & Arrow Button
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
