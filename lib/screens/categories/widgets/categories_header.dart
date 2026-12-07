import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/widgets/common_widgets.dart';
import 'package:couple_anniversary_app/screens/favorites/view/favorites_screen.dart';

class CategoriesHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onFavorites;

  const CategoriesHeader({
    super.key,
    this.onBack,
    this.onFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Circular Back Button
          RomanticBackButton(
            onPressed: onBack,
          ),

          // Centered Title
          Text(
            'Categories',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF211A1D),
              letterSpacing: -0.3,
            ),
          ),

          // Circular Favorites Shortcut Button
          RomanticFavoriteButton(
            isFavoriteOverride: true,
            onToggle: () {
              if (onFavorites != null) {
                onFavorites!();
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
