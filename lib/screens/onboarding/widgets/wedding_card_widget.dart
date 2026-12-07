import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class WeddingCardWidget extends StatelessWidget {
  final double width;
  final double height;

  const WeddingCardWidget({
    super.key,
    this.width = 160,
    this.height = 222,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 3.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(2, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Image.asset(
          'assets/images/card_wedding.webp',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFFFFF9F5),
            child: const Center(
              child: Icon(
                Icons.favorite_rounded,
                color: AppColors.primary,
                size: 36,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
