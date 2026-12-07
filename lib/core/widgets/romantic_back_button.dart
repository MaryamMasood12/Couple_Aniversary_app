import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Premium Circular Romantic Back Button
/// Reusable across Categories, Templates, Settings, Card Detail, and Category Prompts
class RomanticBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final IconData icon;

  const RomanticBackButton({
    super.key,
    this.onPressed,
    this.size = 42,
    this.backgroundColor = Colors.white,
    this.iconColor = AppColors.primary,
    this.icon = CupertinoIcons.arrow_left,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final effectiveBg = backgroundColor == Colors.white
        ? AppColors.cardSurface(context)
        : backgroundColor;
    final effectiveBorder = AppColors.cardBorder(context);

    return GestureDetector(
      onTap: () {
        if (onPressed != null) {
          onPressed!();
        } else if (Navigator.canPop(context)) {
          Navigator.pop(context);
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
        child: Icon(
          icon,
          color: iconColor,
          size: size * 0.48,
        ),
      ),
    );
  }
}
