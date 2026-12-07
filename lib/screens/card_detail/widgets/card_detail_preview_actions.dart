import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Card action button row
class CardDetailPreviewActions extends StatelessWidget {
  final VoidCallback onGenerate;
  final VoidCallback onFavorite;
  final bool isFavorite;

  const CardDetailPreviewActions({
    super.key,
    required this.onGenerate,
    required this.onFavorite,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onFavorite,
          icon: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isFavorite ? AppColors.primary : Colors.white70,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: onGenerate,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Use Template'),
          ),
        ),
      ],
    );
  }
}
