import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/curved_wave_clipper.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/double_heart_ribbon.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/floating_petals_painter.dart';

class OnboardingPage1 extends StatelessWidget {
  const OnboardingPage1({super.key});

  // High quality photo matching the reference image (groom in black suit & bride in red lace dress with romantic smile)
  static const String coupleImageUrl =
      'https://images.unsplash.com/photo-1583939003579-730e3918a45a?q=80&w=1000&auto=format&fit=crop';
  static const String fallbackImageUrl =
      'https://megaprompthub.flutterapis.space/uploads/prompts/P-CPL-GL-STUD-U-01.jpg';

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final topSectionHeight = screenSize.height * 0.46;

    return Stack(
      children: [
        // Background Ivory / Warm Blush
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFF7F9),
                Color(0xFFFFF0F4),
                Color(0xFFFDE8EE),
              ],
            ),
          ),
        ),

        // Floating Rose Petals across the screen
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: FloatingPetalsPainter(),
            ),
          ),
        ),

        // Upper Section: Romantic Couple Photograph
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topSectionHeight,
          child: Stack(
            children: [
              // Clipped Couple Photo with gentle curved bottom
              ClipPath(
                clipper: CurvedPhotoClipper(),
                child: SizedBox(
                  width: double.infinity,
                  height: topSectionHeight,
                  child: CachedNetworkImage(
                    imageUrl: coupleImageUrl,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.0, -0.2),
                    placeholder: (context, url) => Container(
                      color: const Color(0xFFF8E7EC),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => CachedNetworkImage(
                      imageUrl: fallbackImageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (c, u, e) => Container(
                        color: const Color(0xFF4A1F29),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.secondary,
                          size: 64,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Translucent pink satin ribbon wave below the photo
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 55,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: RibbonWavePainter(),
                  ),
                ),
              ),

              // Top-Left Cherry Blossom Branch
              const Positioned(
                top: 0,
                left: 0,
                child: IgnorePointer(
                  child: CherryBlossomDecoration(),
                ),
              ),

              // Top-Right Ribbon Heart
              const Positioned(
                top: 55,
                right: 25,
                child: IgnorePointer(
                  child: FloatingCornerHeart(),
                ),
              ),
            ],
          ),
        ),

        // Lower Section: Content Panel
        Positioned(
          top: topSectionHeight - 20,
          left: 0,
          right: 0,
          bottom: 95, // Leave room for bottom bar
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Romantic Double-Heart Logo with Ribbon Flourishes
                  const SizedBox(height: 6),
                  const DoubleHeartRibbon(width: 170, height: 38),
                  const SizedBox(height: 8),

                  // Heading: "Welcome to"
                  Text(
                    'Welcome to',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 3),

                  // App Name: "Anniversary Prompt App"
                  Text(
                    'Anniversary Prompt App',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFFD82558),
                      letterSpacing: -0.4,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Description
                  Text(
                    'Discover romantic prompts,\nbeautiful cards and more to celebrate\nyour special moments.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: const Color(0xFF5A4E54),
                      fontWeight: FontWeight.w400,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Heart Divider: — ♡ —
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 1,
                        color: const Color(0xFFE5CFD6),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.favorite_border_rounded,
                          size: 13,
                          color: Color(0xFFD82558),
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 1,
                        color: const Color(0xFFE5CFD6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Three Circular Feature Highlights
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFeatureHighlight(
                        icon: Icons.image_outlined,
                        title: 'AI Couple\nPrompts',
                      ),
                      _buildFeatureHighlight(
                        icon: Icons.markunread_mailbox_outlined,
                        title: 'Anniversary &\nWedding Cards',
                      ),
                      _buildFeatureHighlight(
                        icon: Icons.auto_fix_high_rounded,
                        title: 'Create\nMemories',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // Bottom-Left Red Roses Bouquet
        const Positioned(
          bottom: -5,
          left: -5,
          child: IgnorePointer(
            child: RoseBouquetDecoration(),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureHighlight({
    required IconData icon,
    required String title,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pink Circular Background with Clean Line Icon
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xFFFCE4EA),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFFAD1DC),
              width: 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x10F43F67),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: const Color(0xFFD82558),
            size: 24,
          ),
        ),
        const SizedBox(height: 8),

        // Feature Title (2 lines)
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}
