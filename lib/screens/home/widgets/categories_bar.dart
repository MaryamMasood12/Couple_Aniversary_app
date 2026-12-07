import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:couple_anniversary_app/core/models/category_model.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class CategoriesBar extends StatelessWidget {
  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onCategorySelected;

  const CategoriesBar({
    super.key,
    required this.categories,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    // Show only active styles with prompts and images (promptsCount > 0)
    final displayCategories = categories.where((c) => c.promptsCount > 0).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 68,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: displayCategories.length,
            itemBuilder: (context, index) {
              final category = displayCategories[index];
              return _buildCategoryCard(context, category);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    CategoryModel category,
  ) {
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: () => onCategorySelected(category),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardSurface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.cardBorder(context),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x0CF43F67),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Thumbnail image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 48,
                height: 48,
                color: isDark ? const Color(0xFF331B24) : const Color(0xFFF6E8EC),
                child: category.fullImageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: category.fullImageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: isDark ? const Color(0xFF331B24) : const Color(0xFFF9EEF1),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      )
                    : const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
              ),
            ),
            const SizedBox(width: 8),

            // Category Name & Prompts Count
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textColor(context),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${category.promptsCount} Prompts',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMutedColor(context),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
