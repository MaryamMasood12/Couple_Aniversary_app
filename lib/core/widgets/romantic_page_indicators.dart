import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Reusable Onboarding / Carousel Page Indicators
class RomanticPageIndicators extends StatelessWidget {
  final int currentIndex;
  final int count;
  final Color activeColor;
  final Color inactiveColor;
  final double height;
  final double activeWidth;
  final double inactiveWidth;

  const RomanticPageIndicators({
    super.key,
    required this.currentIndex,
    this.count = 3,
    this.activeColor = AppColors.primary,
    this.inactiveColor = const Color(0xFFFCE4EA),
    this.height = 8,
    this.activeWidth = 22,
    this.inactiveWidth = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? activeWidth : inactiveWidth,
          height: height,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}
