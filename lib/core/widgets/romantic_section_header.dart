import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Reusable Section Header for categorized feeds, settings, and home views
class RomanticSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final bool showAccentBar;
  final EdgeInsetsGeometry padding;

  const RomanticSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionTap,
    this.showAccentBar = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (showAccentBar) ...[
                Container(
                  width: 3.5,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: showAccentBar ? 18 : 14.5,
                    fontWeight: FontWeight.w700,
                    color: showAccentBar ? AppColors.textColor(context) : AppColors.primary,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              if (actionLabel != null && onActionTap != null)
                GestureDetector(
                  onTap: onActionTap,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          actionLabel!,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.primary,
                          size: 13,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Padding(
              padding: EdgeInsets.only(left: showAccentBar ? 11.5 : 0),
              child: Text(
                subtitle!,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppColors.textMutedColor(context),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
