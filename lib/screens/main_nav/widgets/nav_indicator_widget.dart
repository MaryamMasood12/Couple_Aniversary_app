import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Active tab indicator glow dot
class NavIndicatorWidget extends StatelessWidget {
  final bool isSelected;

  const NavIndicatorWidget({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    if (!isSelected) return const SizedBox(height: 4);
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.only(top: 2),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary,
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}
