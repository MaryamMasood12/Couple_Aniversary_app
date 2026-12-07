import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/common_widgets.dart';

class TemplatesHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onFavorites;

  const TemplatesHeader({
    super.key,
    this.onBack,
    this.onFavorites,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Left: Back Icon
          GestureDetector(
            onTap: () {
              if (onBack != null) {
                onBack!();
              } else {
                Navigator.maybePop(context);
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.cardSurface(context),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder(context)),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x10F43F67),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ),

          // Mid: Centered Text
          Expanded(
            child: Text(
              'Anniversary Templates',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor(context),
                letterSpacing: -0.2,
              ),
            ),
          ),

          // Right: Balanced spacer or Favorite Button
          if (onFavorites != null)
            RomanticFavoriteButton(
              onToggle: onFavorites,
            )
          else
            const SizedBox(width: 40),
        ],
      ),
    );
  }
}
