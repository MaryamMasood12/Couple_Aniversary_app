import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/curved_wave_clipper.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/floating_petals_painter.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/curved_underline_painter.dart';

class OnboardingPage2 extends StatefulWidget {
  const OnboardingPage2({super.key});

  @override
  State<OnboardingPage2> createState() => _OnboardingPage2State();
}

class _OnboardingPage2State extends State<OnboardingPage2>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _floatController;

  late final Animation<double> _fadeAnimation;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    // Fade-in animation
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );

    // Floating animation for decorative hearts
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(
      begin: -4.0,
      end: 4.0,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOutSine,
      ),
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final topSectionHeight = screenSize.height * 0.50;

    return Stack(
      children: [
        // Background Ivory & Soft Blush Gradient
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

        // Upper Section: Hero Wedding Chairs Image (ONLY chairs image, no other image cards)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topSectionHeight,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Stack(
              children: [
                // Clipped Wedding Chairs Photo with gentle curved bottom
                ClipPath(
                  clipper: CurvedPhotoClipper(),
                  child: SizedBox(
                    width: double.infinity,
                    height: topSectionHeight,
                    child: Image.asset(
                      'assets/images/onboarding2_hero.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFFF8E7EC),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.primary,
                          size: 64,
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

                // Top-Left Floating White Outlined Hearts
                AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (context, child) {
                    return Positioned(
                      top: 75 + _floatAnimation.value,
                      left: 28,
                      child: child!,
                    );
                  },
                  child: const Column(
                    children: [
                      Icon(
                        Icons.favorite_border_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                      SizedBox(height: 6),
                      Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: Icon(
                          Icons.favorite_border_rounded,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                // Upper Floating White Hearts
                AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (context, child) {
                    return Positioned(
                      top: 60 - _floatAnimation.value,
                      left: screenSize.width * 0.54,
                      child: child!,
                    );
                  },
                  child: const Row(
                    children: [
                      Icon(
                        Icons.favorite_border_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.favorite_border_rounded,
                        color: Colors.white70,
                        size: 12,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Lower Section: Main Heading, Description, and Feature Highlights
        Positioned(
          top: topSectionHeight - 16,
          left: 0,
          right: 0,
          bottom: 96,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),

                  // Heading Line 1: "Explore AI-Powered"
                  Text(
                    'Explore AI-Powered',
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
                  const SizedBox(height: 2),

                  // Heading Line 2: "Romantic Prompts" with subtle curved underline
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Romantic Prompts',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          fontStyle: FontStyle.italic,
                          color: const Color(0xFFD82558),
                          letterSpacing: -0.4,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const SizedBox(
                        width: 180,
                        height: 8,
                        child: CustomPaint(
                          painter: CurvedUnderlinePainter(
                            color: Color(0xFFD82558),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Supporting Description
                  Text(
                    'Get stunning couple photo prompts\nfor your special moments.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFF5A4E54),
                      fontWeight: FontWeight.w500,
                      height: 1.45,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Feature Highlights Cards (Clean, Romantic, No extra image cards)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFCE6EC),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD82558).withValues(alpha: 0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildFeatureRow(
                          icon: Icons.camera_enhance_rounded,
                          title: 'Ultra-HD Couple Prompts',
                          subtitle: 'Sunset, Studio, Cinematic & 16+ styles',
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(color: Color(0xFFFDE8EE), height: 1),
                        ),
                        _buildFeatureRow(
                          icon: Icons.copy_all_rounded,
                          title: 'One-Tap Copy & Paste',
                          subtitle: 'Ready to generate in Midjourney / AI',
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(color: Color(0xFFFDE8EE), height: 1),
                        ),
                        _buildFeatureRow(
                          icon: Icons.favorite_rounded,
                          title: 'Save & Personalize',
                          subtitle: 'Bookmark your favorite romantic ideas',
                        ),
                      ],
                    ),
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

  Widget _buildFeatureRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F4),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFFCD5E0),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFD82558),
            size: 19,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
