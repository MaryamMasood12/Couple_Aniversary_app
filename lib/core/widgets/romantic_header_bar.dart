import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/romantic_back_button.dart';

/// Reusable Romantic Header Bar with Back Button, Centered Title, and Optional Action
class RomanticHeaderBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailingAction;
  final bool showBackButton;
  final EdgeInsetsGeometry padding;

  const RomanticHeaderBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailingAction,
    this.showBackButton = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    const buttonSize = 42.0;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          // Leading Back Button
          if (showBackButton)
            RomanticBackButton(
              onPressed: onBack,
              size: buttonSize,
            )
          else
            const SizedBox(width: buttonSize),

          // Centered Title & Optional Subtitle
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textColor(context),
                    letterSpacing: -0.3,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textMutedColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Trailing Action or spacer to maintain true center
          if (trailingAction != null)
            SizedBox(
              width: buttonSize,
              height: buttonSize,
              child: Center(child: trailingAction),
            )
          else
            const SizedBox(width: buttonSize),
        ],
      ),
    );
  }
}
