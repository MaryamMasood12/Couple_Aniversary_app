import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:couple_anniversary_app/core/providers/favorites_provider.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Reusable Heart Favorite Button
/// Connects directly to FavoritesProvider or accepts custom callback
class RomanticFavoriteButton extends StatelessWidget {
  final int? itemId;
  final bool isTemplate;
  final bool? isFavoriteOverride;
  final VoidCallback? onToggle;
  final double size;
  final Color backgroundColor;

  const RomanticFavoriteButton({
    super.key,
    this.itemId,
    this.isTemplate = false,
    this.isFavoriteOverride,
    this.onToggle,
    this.size = 42,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    bool isFav = false;

    if (isFavoriteOverride != null) {
      isFav = isFavoriteOverride!;
    } else if (itemId != null) {
      try {
        final favProvider = context.watch<FavoritesProvider>();
        isFav = favProvider.isFavorite(itemId!, isTemplate: isTemplate);
      } catch (_) {
        // Fallback if provider not in tree
        isFav = false;
      }
    }

    final isDark = AppColors.isDark(context);
    final effectiveBg = backgroundColor == Colors.white
        ? AppColors.cardSurface(context)
        : backgroundColor;
    final effectiveBorder = AppColors.cardBorder(context);

    return GestureDetector(
      onTap: () {
        if (onToggle != null) {
          onToggle!();
        } else if (itemId != null) {
          try {
            context.read<FavoritesProvider>().toggleFavorite(itemId!, isTemplate: isTemplate);
          } catch (_) {}
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: effectiveBg,
          shape: BoxShape.circle,
          border: Border.all(color: effectiveBorder),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x10F43F67),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
            color: AppColors.primary,
            size: size * 0.48,
          ),
        ),
      ),
    );
  }
}
