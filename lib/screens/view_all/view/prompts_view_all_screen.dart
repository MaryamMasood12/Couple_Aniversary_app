import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/view/category_prompt_generate_screen.dart';
import 'package:couple_anniversary_app/screens/view_all/view/simple_image_view_screen.dart';

class PromptsViewAllScreen extends StatefulWidget {
  final CategoryModel? initialCategory;

  const PromptsViewAllScreen({
    super.key,
    this.initialCategory,
  });

  @override
  State<PromptsViewAllScreen> createState() => _PromptsViewAllScreenState();
}

class _PromptsViewAllScreenState extends State<PromptsViewAllScreen> {
  final List<PromptModel> _prompts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final cached =
        ApiService.getCachedSubcategoryPrompts(widget.initialCategory?.id);
    if (cached != null && cached.isNotEmpty) {
      _prompts.addAll(cached);
      _isLoading = false;
    } else {
      _fetchPrompts();
    }
  }

  Future<void> _fetchPrompts() async {
    setState(() {
      _isLoading = true;
      _prompts.clear();
    });

    int page = 1;
    bool hasMore = true;
    final List<PromptModel> collected = [];

    while (hasMore) {
      final res = await ApiService.fetchPrompts(
        subcategoryId: widget.initialCategory?.id,
        page: page,
        perPage: 100,
      );

      final list = (res['prompts'] as List<PromptModel>?) ?? [];
      collected.addAll(list);
      hasMore = (res['hasMore'] as bool?) ?? false;
      page++;
      if (list.isEmpty) break;
    }

    if (mounted) {
      setState(() {
        _prompts.addAll(collected);
        _isLoading = false;
      });
    }
  }

  void _openViewImage(PromptModel prompt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimpleImageViewScreen(
          imageUrl: prompt.fullImageUrl,
        ),
      ),
    );
  }

  void _openGeneratePrompt(PromptModel prompt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPromptGenerateScreen(prompt: prompt),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _toggleFavorite(PromptModel prompt) {
    setState(() {
      ApiService.toggleFavoritePrompt(prompt);
    });
  }

  void _copyPrompt(PromptModel prompt) {
    Clipboard.setData(ClipboardData(text: prompt.promptText));
    ApiService.addPromptToHistory(prompt);
    ApiService.postPromptStats(promptId: prompt.id, action: 'copy');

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

  @override
  Widget build(BuildContext context) {
    final title = widget.initialCategory?.name ?? 'All AI Couple Prompts';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textColor(context),
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: AppColors.textColor(context),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _fetchPrompts,
          child: _isLoading
              ? SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 32),
                  child: LayoutBuilder(
                    builder: (context, constraints) =>
                        _buildBentoShimmer(constraints.maxWidth),
                  ),
                )
              : _prompts.isEmpty
                  ? Center(
                      child: Text(
                        'No prompts available.',
                        style: TextStyle(
                          color: AppColors.textMutedColor(context),
                          fontSize: 14,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 32),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return _buildBentoMosaic(constraints.maxWidth);
                        },
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildBentoShimmer(double maxWidth) {
    const double gap = 8.0;
    final double unit = (maxWidth - gap * 2) / 3;
    final double unitHeight = unit * 1.32;
    final double largeWidth = unit * 2 + gap;
    final double largeHeight = unitHeight * 2 + gap;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: largeWidth, height: largeHeight, borderRadius: 14),
            const SizedBox(width: gap),
            Column(
              children: [
                ShimmerBox(width: unit, height: unitHeight, borderRadius: 14),
                const SizedBox(height: gap),
                ShimmerBox(width: unit, height: unitHeight, borderRadius: 14),
              ],
            ),
          ],
        ),
        const SizedBox(height: gap),
        Row(
          children: [
            ShimmerBox(width: unit, height: unitHeight, borderRadius: 14),
            const SizedBox(width: gap),
            ShimmerBox(width: unit, height: unitHeight, borderRadius: 14),
            const SizedBox(width: gap),
            ShimmerBox(width: unit, height: unitHeight, borderRadius: 14),
          ],
        ),
      ],
    );
  }

  Widget _buildBentoMosaic(double maxWidth) {
    const double gap = 8.0;
    final double unit = (maxWidth - gap * 2) / 3;
    final double unitHeight = unit * 1.32;
    final double largeWidth = unit * 2 + gap;
    final double largeHeight = unitHeight * 2 + gap;

    final List<Widget> rows = [];
    int i = 0;
    int blockIndex = 0;

    while (i < _prompts.length) {
      final int pattern = blockIndex % 4;

      if ((pattern == 0 || pattern == 2) && i + 2 < _prompts.length) {
        final p0 = _prompts[i];
        final p1 = _prompts[i + 1];
        final p2 = _prompts[i + 2];

        final largeTile = _MosaicPromptTile(
          prompt: p0,
          width: largeWidth,
          height: largeHeight,
          isLarge: true,
          onView: () => _openViewImage(p0),
          onCopy: () => _copyPrompt(p0),
          onFavorite: () => _toggleFavorite(p0),
          onGeneratePrompt: () => _openGeneratePrompt(p0),
        );

        final stackedColumn = Column(
          children: [
            _MosaicPromptTile(
              prompt: p1,
              width: unit,
              height: unitHeight,
              isLarge: false,
              onView: () => _openViewImage(p1),
              onCopy: () => _copyPrompt(p1),
              onFavorite: () => _toggleFavorite(p1),
              onGeneratePrompt: () => _openGeneratePrompt(p1),
            ),
            const SizedBox(height: gap),
            _MosaicPromptTile(
              prompt: p2,
              width: unit,
              height: unitHeight,
              isLarge: false,
              onView: () => _openViewImage(p2),
              onCopy: () => _copyPrompt(p2),
              onFavorite: () => _toggleFavorite(p2),
              onGeneratePrompt: () => _openGeneratePrompt(p2),
            ),
          ],
        );

        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: pattern == 0
                ? [
                    largeTile,
                    const SizedBox(width: gap),
                    stackedColumn,
                  ]
                : [
                    stackedColumn,
                    const SizedBox(width: gap),
                    largeTile,
                  ],
          ),
        );
        i += 3;
      } else {
        // 3-column row (or remaining 1-2 items)
        final int count = (_prompts.length - i) >= 3 ? 3 : (_prompts.length - i);
        final List<Widget> rowChildren = [];
        for (int c = 0; c < count; c++) {
          final p = _prompts[i + c];
          rowChildren.add(
            _MosaicPromptTile(
              prompt: p,
              width: unit,
              height: unitHeight,
              isLarge: false,
              onView: () => _openViewImage(p),
              onCopy: () => _copyPrompt(p),
              onFavorite: () => _toggleFavorite(p),
              onGeneratePrompt: () => _openGeneratePrompt(p),
            ),
          );
          if (c < count - 1) {
            rowChildren.add(const SizedBox(width: gap));
          }
        }
        rows.add(Row(children: rowChildren));
        i += count;
      }

      if (i < _prompts.length) {
        rows.add(const SizedBox(height: gap));
      }
      blockIndex++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }
}

class _MosaicPromptTile extends StatelessWidget {
  final PromptModel prompt;
  final double width;
  final double height;
  final bool isLarge;
  final VoidCallback onView;
  final VoidCallback onCopy;
  final VoidCallback onFavorite;
  final VoidCallback onGeneratePrompt;

  const _MosaicPromptTile({
    required this.prompt,
    required this.width,
    required this.height,
    required this.isLarge,
    required this.onView,
    required this.onCopy,
    required this.onFavorite,
    required this.onGeneratePrompt,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFavorite = ApiService.favoritePromptIds.contains(prompt.id);
    final double iconBtnSize = isLarge ? 34 : 28;
    final double iconSize = isLarge ? 18 : 14;
    final double inset = isLarge ? 10 : 6;

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed image (tapping image opens Generate Prompt flow)
            GestureDetector(
              onTap: onGeneratePrompt,
              child: prompt.fullImageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: prompt.fullImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const ShimmerBox(borderRadius: 14),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.subtleContainer(context),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.subtleContainer(context),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
            ),

            // Subtle bottom gradient for button contrast
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.50),
                    ],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
            ),

            // Top-right Favorite Heart icon
            Positioned(
              top: inset,
              right: inset,
              child: GestureDetector(
                onTap: onFavorite,
                child: Container(
                  width: iconBtnSize,
                  height: iconBtnSize,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isFavorite ? AppColors.primary : Colors.white,
                    size: iconSize,
                  ),
                ),
              ),
            ),

            // Bottom-left View icon & Bottom-right Copy icon
            Positioned(
              left: inset,
              right: inset,
              bottom: inset,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: onView,
                    child: Container(
                      width: iconBtnSize,
                      height: iconBtnSize,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.visibility_outlined,
                        color: Colors.white,
                        size: iconSize,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onCopy,
                    child: Container(
                      width: iconBtnSize,
                      height: iconBtnSize,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.copy_rounded,
                        color: Colors.white,
                        size: iconSize,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
