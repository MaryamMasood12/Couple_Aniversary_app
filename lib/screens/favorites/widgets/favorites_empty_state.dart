import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Reusable empty state view for Favorites screen
class FavoritesEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const FavoritesEmptyState({
    super.key,
    this.title = 'No Favorites Yet',
    this.message = 'Heart the prompts and cards you love to easily find them here anytime.',
    this.icon = Icons.favorite_border_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
              child: Icon(icon, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
