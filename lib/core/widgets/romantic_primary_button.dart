import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Premium Romantic Primary Button
/// Reusable across Onboarding, Card Detail, Dialogs, and Modals
class RomanticPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLeadingIcon;
  final double? width;
  final double height;
  final double borderRadius;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry padding;

  const RomanticPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLeadingIcon = false,
    this.width,
    this.height = 54,
    this.borderRadius = 28,
    this.gradient,
    this.backgroundColor,
    this.textColor = Colors.white,
    this.fontSize = 15.5,
    this.fontWeight = FontWeight.w700,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = gradient ??
        (backgroundColor == null
            ? const LinearGradient(
                colors: [Color(0xFFF43F67), Color(0xFFFF527B)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null);

    final content = Row(
      mainAxisSize: width == null ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null && isLeadingIcon) ...[
          Icon(icon, color: textColor, size: 18),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: GoogleFonts.outfit(
            color: textColor,
            fontSize: fontSize,
            fontWeight: fontWeight,
            letterSpacing: 0.2,
          ),
        ),
        if (icon != null && !isLeadingIcon) ...[
          const SizedBox(width: 8),
          Icon(icon, color: textColor, size: 18),
        ],
      ],
    );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? (effectiveGradient == null ? AppColors.primary : null),
        gradient: effectiveGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: onPressed == null
            ? null
            : const [
                BoxShadow(
                  color: Color(0x3DF43F67),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding,
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
