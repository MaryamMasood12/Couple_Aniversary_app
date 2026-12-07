import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/curved_wave_clipper.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/double_heart_ribbon.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/floating_petals_painter.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/glossy_hearts_painter.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/anniversary_card_widget.dart';
import 'package:couple_anniversary_app/screens/onboarding/widgets/wedding_card_widget.dart';

class OnboardingPage3 extends StatefulWidget {
  const OnboardingPage3({super.key});

  @override
  State<OnboardingPage3> createState() => _OnboardingPage3State();
}

class _OnboardingPage3State extends State<OnboardingPage3>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _slideController;
  late final AnimationController _floatController;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _slideController,
        curve: Curves.easeOutBack,
      ),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOutSine,
      ),
    );

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        _slideController.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final topSectionHeight = screenSize.height * 0.47;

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

        // Floating Rose Petals
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: FloatingPetalsPainter(),
            ),
          ),
        ),

        // Upper Section: Floating Glossy 3D Hearts & Dual Card Previews
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topSectionHeight,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Stack(
              children: [
                // Top-Left Cherry Blossoms
                const Positioned(
                  top: 0,
                  left: 0,
                  child: IgnorePointer(
                    child: CherryBlossomDecoration(),
                  ),
                ),

                // Floating 3D Glossy Hearts
                AnimatedBuilder(
                  animation: _floatAnimation,
                  builder: (context, child) {
                    return CustomPaint(
                      size: Size(screenSize.width, topSectionHeight),
                      painter: GlossyHeartsPainter(
                        animationValue: _floatAnimation.value,
                      ),
                    );
                  },
                ),

                // Translucent Ribbon Wave at the bottom of the section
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

                // Two Overlapping Tilted Cards: Anniversary Card & Wedding Card
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Center(
                      child: SizedBox(
                        width: 320,
                        height: 260,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Card 2: Wedding Invitation (Right, Background, Tilted +9 degrees)
                            Positioned(
                              right: 4,
                              top: 14,
                              child: Transform.rotate(
                                angle: 0.15, // ~ +8.5 degrees clockwise
                                child: const WeddingCardWidget(
                                  width: 155,
                                  height: 220,
                                ),
                              ),
                            ),

                            // Card 1: Happy Anniversary Card (Left, Foreground, Tilted -7 degrees)
                            Positioned(
                              left: 6,
                              top: 0,
                              child: Transform.rotate(
                                angle: -0.11, // ~ -6.5 degrees counter-clockwise
                                child: const AnniversaryCardWidget(
                                  width: 184,
                                  height: 248,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Lower Section: Heading, Description, and 4 Feature Highlights
        Positioned(
          top: topSectionHeight - 22,
          left: 0,
          right: 0,
          bottom: 92, // Leave room for bottom navigation bar
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),

                  // Double-Heart Romantic Logo with Ribbons
                  const DoubleHeartRibbon(width: 170, height: 38),
                  const SizedBox(height: 6),

                  // Heading Line 1: "Anniversary &"
                  Text(
                    'Anniversary &',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),

                  // Heading Line 2: "Wedding Cards"
                  Text(
                    'Wedding Cards',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 30,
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
                    'Create beautiful cards to celebrate\nyour love story.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: const Color(0xFF5A4E54),
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Four Circular Feature Items: 60+ Templates, Fully Editable, Share Easily, Keep Memories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFeatureItem(
                        icon: Icons.card_giftcard_rounded,
                        title: '60+\nTemplates',
                      ),
                      _buildFeatureItem(
                        icon: Icons.edit_note_rounded,
                        title: 'Fully\nEditable',
                      ),
                      _buildFeatureItem(
                        icon: Icons.share_outlined,
                        title: 'Share\nEasily',
                      ),
                      _buildFeatureItem(
                        icon: Icons.favorite_border_rounded,
                        title: 'Keep\nMemories',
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

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pink Circular Background with Line Icon
        Container(
          width: 52,
          height: 52,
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

        // Title (2 lines)
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}
