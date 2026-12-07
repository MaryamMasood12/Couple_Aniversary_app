import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class AnniversaryCardWidget extends StatelessWidget {
  final double width;
  final double height;

  const AnniversaryCardWidget({
    super.key,
    this.width = 188,
    this.height = 252,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(3, 8),
          ),
          BoxShadow(
            color: const Color(0xFFF43F67).withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(-2, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Image.asset(
          'assets/images/card_anniversary.webp',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFFFBF4E8),
            child: const Center(
              child: Icon(
                Icons.favorite_rounded,
                color: AppColors.primary,
                size: 40,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
