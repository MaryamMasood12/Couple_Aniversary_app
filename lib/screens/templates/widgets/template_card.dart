import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/full_screen_image_viewer.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';

class TemplateCard extends StatelessWidget {
  final CardPromptModel card;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const TemplateCard({
    super.key,
    required this.card,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.25)
                  : const Color(0x14F43F67),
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
              // Full-bleed Template Image (no white box below)
              card.fullImageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: card.fullImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const ShimmerBox(borderRadius: 18),
                      errorWidget: (_, _, _) => _buildFallbackImage(),
                    )
                  : _buildFallbackImage(),

              // Top-right Expand icon
              Positioned(
                top: 8,
                right: 8,
                child: FullScreenBadge(
                  compact: true,
                  onTap: () {
                    final imgUrl = card.fullImageUrl.isNotEmpty
                        ? card.fullImageUrl
                        : (card.categoryId == 1
                            ? 'assets/images/card_wedding.webp'
                            : 'assets/images/card_anniversary.webp');
                    FullScreenImageViewer.open(
                      context,
                      imageUrl: imgUrl,
                      title: card.title,
                      subtitle: card.categoryName.isNotEmpty
                          ? card.categoryName
                          : 'Card Template',
                      shareText:
                          '💌 Anniversary Card:\n\n${card.title}\n\nCreated with Anniversary Prompt App ❤️',
                    );
                  },
                ),
              ),

              // Bottom-right Heart icon
              Positioned(
                bottom: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onFavoriteToggle,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      card.isFavorite
                          ? CupertinoIcons.heart_fill
                          : CupertinoIcons.heart,
                      size: 17,
                      color: card.isFavorite ? AppColors.primary : Colors.white,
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

  Widget _buildFallbackImage() {
    final assetPath = card.categoryId == 1
        ? 'assets/images/card_wedding.webp'
        : 'assets/images/card_anniversary.webp';

    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFFFDE8EE),
        child: const Center(
          child: Icon(
            CupertinoIcons.heart_fill,
            color: AppColors.primary,
            size: 24,
          ),
        ),
      ),
    );
  }
}
