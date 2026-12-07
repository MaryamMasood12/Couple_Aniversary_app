import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/full_screen_image_viewer.dart';

class HeroBanner extends StatefulWidget {
  final List<PromptModel>? prompts;
  final VoidCallback? onExploreTap;
  final Function(PromptModel)? onPromptTap;
  final VoidCallback? onTemplatesTap;

  const HeroBanner({
    super.key,
    this.prompts,
    this.onExploreTap,
    this.onPromptTap,
    this.onTemplatesTap,
  });

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class BannerSlideOption {
  final String defaultBadge;
  final String title;
  final String buttonText;
  final IconData buttonIcon;
  final List<Color> buttonGradient;
  final bool isCardAction;

  const BannerSlideOption({
    required this.defaultBadge,
    required this.title,
    required this.buttonText,
    required this.buttonIcon,
    this.buttonGradient = const [Color(0xFFF43F67), Color(0xFFE52150)],
    this.isCardAction = false,
  });
}

const List<BannerSlideOption> _bannerOptions = [
  BannerSlideOption(
    defaultBadge: '✨ AI Magic',
    title: 'Turn Your Ideas\nInto Romantic Magic',
    buttonText: 'Generate Prompt',
    buttonIcon: Icons.auto_awesome_rounded,
    buttonGradient: [Color(0xFFF43F67), Color(0xFFE52150)],
  ),
  BannerSlideOption(
    defaultBadge: '💌 Cards Studio',
    title: 'Custom Anniversary\n& Wedding Cards',
    buttonText: 'Customize Card',
    buttonIcon: Icons.style_rounded,
    buttonGradient: [Color(0xFFE11D48), Color(0xFFBE123C)],
    isCardAction: true,
  ),
  BannerSlideOption(
    defaultBadge: '📸 Photoshoot',
    title: 'Photorealistic Couple\nPoses & Themes',
    buttonText: 'Explore Poses',
    buttonIcon: Icons.camera_alt_rounded,
    buttonGradient: [Color(0xFFF43F67), Color(0xFFD81B60)],
  ),
  BannerSlideOption(
    defaultBadge: '🪄 Photo Prompts',
    title: 'Instant Prompts For\nMidjourney & Bing',
    buttonText: 'Copy & Create',
    buttonIcon: Icons.content_copy_rounded,
    buttonGradient: [Color(0xFFE52150), Color(0xFF9F1239)],
  ),
  BannerSlideOption(
    defaultBadge: '❤️ Special Moments',
    title: 'Celebrate Love\nCreate Forever Memories',
    buttonText: 'Discover Styles',
    buttonIcon: Icons.favorite_rounded,
    buttonGradient: [Color(0xFFFB7185), Color(0xFFE11D48)],
  ),
  BannerSlideOption(
    defaultBadge: '🌟 Golden Hour',
    title: 'Cinematic Sunset &\nStudio Editorial',
    buttonText: 'Try This Style',
    buttonIcon: Icons.wb_sunny_rounded,
    buttonGradient: [Color(0xFFF43F67), Color(0xFFC2185B)],
  ),
];

class _HeroBannerState extends State<HeroBanner> {
  int _activePage = 0;
  final PageController _pageController = PageController();
  Timer? _autoPlayTimer;
  List<PromptModel> _localPrompts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.prompts != null && widget.prompts!.isNotEmpty) {
      _localPrompts = widget.prompts!;
    } else {
      _fetchApiPrompts();
    }
    _startAutoPlay();
  }

  @override
  void didUpdateWidget(covariant HeroBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.prompts != null &&
        widget.prompts!.isNotEmpty &&
        widget.prompts != oldWidget.prompts) {
      setState(() {
        _localPrompts = widget.prompts!;
      });
    }
  }

  Future<void> _fetchApiPrompts() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final res = await ApiService.fetchPrompts(
        sort: 'trending',
        page: 1,
        perPage: 10,
      );
      final list = res['prompts'] as List<PromptModel>;
      if (mounted && list.isNotEmpty) {
        setState(() {
          _localPrompts = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted || !_pageController.hasClients) return;
      final total = _getDisplayPrompts().length;
      if (total <= 1) return;
      final nextPage = (_activePage + 1) % total;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<PromptModel> _getDisplayPrompts() {
    final list = _localPrompts.where((p) => p.fullImageUrl.isNotEmpty).toList();
    if (list.isNotEmpty) {
      return list.take(6).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final displayPrompts = _getDisplayPrompts();

    if (displayPrompts.isEmpty && _isLoading) {
      return Padding(
        padding: const EdgeInsets.only(left: 18.0, right: 18.0, top: 4.0, bottom: 6.0),
        child: Container(
          height: 185,
          decoration: BoxDecoration(
            color: const Color(0xFF261017),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
      );
    }

    if (displayPrompts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(left: 18.0, right: 18.0, top: 4.0, bottom: 6.0),
      child: Container(
        height: 185,
        decoration: BoxDecoration(
          color: const Color(0xFF240F16),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: displayPrompts.length,
                onPageChanged: (index) {
                  setState(() {
                    _activePage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final prompt = displayPrompts[index];
                  final option = _bannerOptions[index % _bannerOptions.length];
                  final badgeText = prompt.categories.isNotEmpty ? prompt.categories.first : option.defaultBadge;

                  void handleTap() {
                    if (option.isCardAction && widget.onTemplatesTap != null) {
                      widget.onTemplatesTap!();
                    } else if (widget.onPromptTap != null) {
                      widget.onPromptTap!(prompt);
                    } else if (widget.onExploreTap != null) {
                      widget.onExploreTap!();
                    }
                  }

                  return GestureDetector(
                    onTap: handleTap,
                    behavior: HitTestBehavior.opaque,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Right Side: API Image completely visible without heavy dark overlay
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          width: screenWidth * 0.52,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(22),
                                  bottomRight: Radius.circular(22),
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: prompt.fullImageUrl,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                  placeholder: (context, url) => Container(
                                    color: const Color(0xFF33161F),
                                    child: const Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                        ),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    color: const Color(0xFF33161F),
                                    child: const Icon(
                                      Icons.favorite_rounded,
                                      color: AppColors.secondary,
                                      size: 36,
                                    ),
                                  ),
                                ),
                              ),
                              // Very soft seam fade on left edge ONLY (width: 24), leaving 90% of image 100% visible
                              Positioned(
                                left: 0,
                                top: 0,
                                bottom: 0,
                                width: 28,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFF240F16),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Full Screen Button
                              Positioned(
                                top: 8,
                                right: 8,
                                child: FullScreenBadge(
                                  compact: true,
                                  onTap: () {
                                    FullScreenImageViewer.open(
                                      context,
                                      imageUrl: prompt.fullImageUrl,
                                      title: prompt.label,
                                      subtitle: prompt.categories.isNotEmpty ? prompt.categories.first : null,
                                      shareText: '✨ AI Romantic Prompt:\n\n${prompt.promptText}\n\nCreated with Anniversary Prompt App ❤️',
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Left Side Content: Minimal Title & Action Button
                        Positioned(
                          left: 18,
                          top: 14,
                          bottom: 14,
                          right: screenWidth * 0.52 + 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Simple, clean title
                              Text(
                                option.title,
                                style: GoogleFonts.playfairDisplay(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Clean Action Pill Button
                              GestureDetector(
                                onTap: handleTap,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: option.buttonGradient,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: option.buttonGradient.first.withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          option.buttonText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 12),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Carousel Page Indicators (bottom left)
              Positioned(
                bottom: 8,
                left: 18,
                child: Row(
                  children: List.generate(displayPrompts.length, (index) {
                    final isActive = index == _activePage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(right: 4),
                      width: isActive ? 16 : 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFFF43F67)
                            : Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
