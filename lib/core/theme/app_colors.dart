import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette
  static const Color primary = Color(0xFFF43F67); // Romantic Rose Pink
  static const Color primaryLight = Color(0xFFFFF0F3);
  static const Color secondary = Color(0xFFFCE4EA); // Soft Blush Pink
  static const Color background = Color(0xFFFFF9FA); // Warm Ivory / Off White
  static const Color surface = Colors.white;

  // Text Colors
  static const Color textPrimary = Color(0xFF211A1D); // Deep Charcoal
  static const Color textSecondary = Color(0xFF81777D); // Muted Grey
  static const Color textMuted = Color(0xFFA69B9F);

  // Borders & Dividers
  static const Color border = Color(0xFFF5E4E8);
  static const Color borderSubtle = Color(0xFFF9EFF2);

  // Shadows
  static const Color cardShadow = Color(0x14F43F67);
  static const Color shadowSubtle = Color(0x0CF43F67);

  // Accent Colors
  static const Color crownGold = Color(0xFFE5A93C);
  static const Color crownBg = Color(0xFFFFF7E6);
  static const Color notificationDot = Color(0xFFF43F67);

  // Hero Card Dark Gradients
  static const Color heroDark1 = Color(0xFF2C161E);
  static const Color heroDark2 = Color(0xFF1E0E14);

  // Badges & Pills
  static const Color pillActiveBg = Color(0xFFFCE4EA);
  static const Color pillActiveText = Color(0xFFF43F67);
  static const Color pillInactiveBg = Colors.white;
  static const Color pillInactiveText = Color(0xFF554A50);

  // Dynamic Theme Helpers
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color scaffoldBackground(BuildContext context) {
    return isDark(context) ? const Color(0xFF140C10) : background;
  }

  static Color cardSurface(BuildContext context) {
    return isDark(context) ? const Color(0xFF22151B) : Colors.white;
  }

  static Color cardBorder(BuildContext context) {
    return isDark(context) ? const Color(0xFF351F27) : const Color(0xFFFDE8EE);
  }

  static Color textColor(BuildContext context) {
    return isDark(context) ? const Color(0xFFFFF0F4) : textPrimary;
  }

  static Color textMutedColor(BuildContext context) {
    return isDark(context) ? const Color(0xFFB8A9AF) : textSecondary;
  }

  static Color navBarBackground(BuildContext context) {
    return isDark(context) ? const Color(0xFF1C1116) : Colors.white;
  }

  static Color navBarPill(BuildContext context) {
    return isDark(context) ? const Color(0xFF3B1E28) : pillActiveBg;
  }

  static Color inputBackground(BuildContext context) {
    return isDark(context) ? const Color(0xFF22151B) : Colors.white;
  }

  static Color dialogBackground(BuildContext context) {
    return isDark(context) ? const Color(0xFF22151B) : Colors.white;
  }

  static Color subtleContainer(BuildContext context) {
    return isDark(context) ? const Color(0xFF2A1720) : const Color(0xFFFFF0F4);
  }

  static List<Color> backgroundGradient(BuildContext context) {
    return isDark(context)
        ? const [
            Color(0xFF200F17),
            Color(0xFF140C10),
            Color(0xFF140C10),
          ]
        : const [
            Color(0xFFFFF2F6),
            Color(0xFFFFF9FA),
            Color(0xFFFFF9FA),
          ];
  }
}
