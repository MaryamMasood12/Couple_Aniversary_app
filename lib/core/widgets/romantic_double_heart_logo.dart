import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Premium Double Heart Logo with delicate ribbon glow
/// Used in Splash, Onboarding 1, 2, 3, and About Dialog
class RomanticDoubleHeartLogo extends StatelessWidget {
  final double size;
  final Color primaryColor;
  final Color secondaryColor;
  final bool showGlow;

  const RomanticDoubleHeartLogo({
    super.key,
    this.size = 80,
    this.primaryColor = AppColors.primary,
    this.secondaryColor = const Color(0xFFFF527B),
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.75,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left Primary Heart (slightly angled)
          Positioned(
            left: size * 0.12,
            top: size * 0.05,
            child: Transform.rotate(
              angle: -0.22,
              child: Icon(
                Icons.favorite_rounded,
                size: size * 0.58,
                color: primaryColor,
                shadows: showGlow
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
            ),
          ),

          // Right Intertwined Heart
          Positioned(
            right: size * 0.12,
            top: 0,
            child: Transform.rotate(
              angle: 0.22,
              child: Icon(
                Icons.favorite_rounded,
                size: size * 0.52,
                color: secondaryColor,
                shadows: showGlow
                    ? [
                        BoxShadow(
                          color: secondaryColor.withValues(alpha: 0.3),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
            ),
          ),

          // Central Sparkling Highlight
          Positioned(
            top: size * 0.08,
            child: Icon(
              Icons.auto_awesome,
              size: size * 0.24,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
