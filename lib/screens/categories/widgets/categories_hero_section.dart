import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

class CategoriesHeroSection extends StatelessWidget {
  const CategoriesHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      height: 160,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background soft romantic glow
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0x30FCE4EA),
                    Color(0x15FCE4EA),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Right side: Romantic couple photograph
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 170,
            child: Stack(
              children: [
                // Soft glow shadow behind the couple
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x25F43F67),
                          blurRadius: 20,
                          offset: Offset(-5, 5),
                        ),
                      ],
                    ),
                  ),
                ),

                // Couple Image
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(32),
                    bottomLeft: Radius.circular(32),
                    topRight: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: Image.asset(
                      'assets/images/onboarding2_hero.webp',
                      fit: BoxFit.cover,
                      alignment: const Alignment(0.2, -0.3),
                      errorBuilder: (context, error, stackTrace) {
                        return Image.network(
                          'https://images.unsplash.com/photo-1583939003579-730e3918a45a?q=80&w=1000&auto=format&fit=crop',
                          fit: BoxFit.cover,
                          alignment: const Alignment(0.2, -0.3),
                          errorBuilder: (c, e, s) => Container(
                            color: const Color(0xFFFDE8EE),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Soft gradient blending on the left edge of the image
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 35,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFFFFF9FA),
                          Color(0x00FFF9FA),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Floating outline hearts between text and couple
          Positioned(
            left: 175,
            top: 15,
            child: Transform.rotate(
              angle: -0.2,
              child: const Icon(
                CupertinoIcons.heart,
                size: 16,
                color: Color(0xFFF43F67),
              ),
            ),
          ),
          Positioned(
            left: 195,
            top: 28,
            child: Transform.rotate(
              angle: 0.25,
              child: const Icon(
                CupertinoIcons.heart,
                size: 20,
                color: Color(0xFFF43F67),
              ),
            ),
          ),

          // Left side: Text Content
          Positioned(
            left: 0,
            top: 10,
            bottom: 10,
            right: 155,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // "Explore Our"
                Text(
                  'Explore Our',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFF211A1D),
                    height: 1.1,
                  ),
                ),

                // "Categories"
                Text(
                  'Categories',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFFF43F67),
                    height: 1.15,
                  ),
                ),

                const SizedBox(height: 6),

                // Subtitle
                Text(
                  'Find the perfect style for your romantic moments',
                  maxLines: 2,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF75686E),
                    height: 1.25,
                  ),
                ),

                const SizedBox(height: 6),

                // Trailing flourish under subtitle
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 22,
                      height: 1.2,
                      color: const Color(0xFFEAA1B4),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      CupertinoIcons.heart,
                      size: 11,
                      color: Color(0xFFF43F67),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 32,
                      height: 1.2,
                      color: const Color(0xFFEAA1B4),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
