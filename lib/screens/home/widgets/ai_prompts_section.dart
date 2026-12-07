import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/full_screen_image_viewer.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';

class AiPromptsSection extends StatelessWidget {
  final List<PromptModel> prompts;
  final bool isLoading;
  final VoidCallback? onViewAll;
  final ValueChanged<PromptModel> onPromptTap;
  final ValueChanged<PromptModel> onFavoriteToggle;
  final ValueChanged<PromptModel>? onCopyTap;
  final int savedCount;

  const AiPromptsSection({
    super.key,
    required this.prompts,
    required this.isLoading,
    required this.onViewAll,
    required this.onPromptTap,
    required this.onFavoriteToggle,
    this.onCopyTap,
    this.savedCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vertical Pink Indicator Bar
              Container(
                width: 3.5,
                height: 38,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),

              // Title and Dynamic Count Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'All Prompts',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.textColor(context),
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Explore romantic couple photo prompts',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMutedColor(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),

              // View All Button
              GestureDetector(
                onTap: onViewAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.subtleContainer(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Vertical Prompts Grid
        isLoading
            ? _buildLoadingList()
            : prompts.isEmpty
                ? _buildEmptyState()
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: prompts.length,
                    itemBuilder: (context, index) {
                      final prompt = prompts[index];
                      return _buildPromptCard(context, prompt);
                    },
                  ),
      ],
    );
  }

  Widget _buildPromptCard(BuildContext context, PromptModel prompt) {
    return GestureDetector(
      onTap: () => onPromptTap(prompt),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              prompt.fullImageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: prompt.fullImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const ShimmerBox(
                        borderRadius: 18,
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: const Color(0xFF4A2B33),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.secondary,
                          size: 32,
                        ),
                      ),
                    )
                  : Container(
                      color: const Color(0xFF4A2B33),
                      child: const Icon(
                        Icons.image_outlined,
                        color: AppColors.secondary,
                        size: 32,
                      ),
                    ),

              // Bottom Dark Gradient Overlay for text readability
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 60,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.8),
                        Colors.black.withValues(alpha: 0.35),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Full Screen Button (Top Left)
              Positioned(
                top: 8,
                left: 8,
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

              // Favorite Heart Icon Button (Top Right)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => onFavoriteToggle(prompt),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      prompt.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: prompt.isFavorite ? AppColors.primary : Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),

              // Bottom Stats: Likes count and Copy count
              Positioned(
                bottom: 8,
                left: 10,
                right: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Likes / Views count
                    Row(
                      children: [
                        const Icon(
                          Icons.crop_original_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${prompt.likes}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    // Copy action button on opposite side
                    GestureDetector(
                      onTap: () => onCopyTap?.call(prompt),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.copy_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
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

  Widget _buildLoadingList() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return const ShimmerBox(
          borderRadius: 18,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 140,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF2E4E8)),
      ),
      child: const Text(
        'No prompts found for this style.\nTry selecting another style.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
      ),
    );
  }
}
