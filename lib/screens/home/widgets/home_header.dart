import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class HomeHeader extends StatelessWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onFavoritesTap;

  const HomeHeader({
    super.key,
    this.onSearchTap,
    this.onFavoritesTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      width: double.infinity,
      color: AppColors.scaffoldBackground(context),
      padding: const EdgeInsets.only(left: 18.0, right: 18.0, top: 12.0, bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Romantic Couple Badge from attached image
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFF43F67),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/home_appbar_user.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Clean, simple single-line header title
          Expanded(
            child: Text(
              'Anniversary Prompts',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textColor(context),
                fontWeight: FontWeight.w800,
                fontSize: 19,
                letterSpacing: -0.3,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Search Icon Button (opens dedicated SearchScreen)
          GestureDetector(
            onTap: onSearchTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C1620) : AppColors.cardSurface(context),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.cardBorder(context),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.25)
                        : Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.search_rounded,
                  color: AppColors.textColor(context),
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),

          // Favorites (Fav) Button
          GestureDetector(
            onTap: onFavoritesTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF33161F) : const Color(0xFFFFF0F3),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF4A1F2D) : const Color(0xFFFDDCE4),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.favorite_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Royal Crown Vector matching the reference screenshot exactly
class RoyalCrownIcon extends StatelessWidget {
  final double size;
  final Color color;

  const RoyalCrownIcon({
    super.key,
    this.size = 20,
    this.color = const Color(0xFFE5A824),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.75),
      painter: _CrownPainter(color: color),
    );
  }
}

class _CrownPainter extends CustomPainter {
  final Color color;
  const _CrownPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    // Crown base
    path.moveTo(size.width * 0.12, size.height * 0.82);
    path.lineTo(size.width * 0.88, size.height * 0.82);
    // Right side up to right peak
    path.lineTo(size.width * 0.94, size.height * 0.28);
    // Dip to right inner valley
    path.lineTo(size.width * 0.68, size.height * 0.58);
    // Center tall peak
    path.lineTo(size.width * 0.50, size.height * 0.15);
    // Dip to left inner valley
    path.lineTo(size.width * 0.32, size.height * 0.58);
    // Left peak
    path.lineTo(size.width * 0.06, size.height * 0.28);
    path.close();

    canvas.drawPath(path, paint);

    // Jewels on 3 peaks
    final dotPaint = Paint()..color = color;
    canvas.drawCircle(Offset(size.width * 0.06, size.height * 0.24), size.width * 0.055, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.50, size.height * 0.10), size.width * 0.065, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.94, size.height * 0.24), size.width * 0.055, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
