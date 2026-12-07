import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';
import 'package:couple_anniversary_app/screens/main_nav/view/main_nav_screen.dart';

class _OnboardingSlideData {
  final String imagePath;
  final String title;
  final String subtitle;

  const _OnboardingSlideData({
    required this.imagePath,
    required this.title,
    required this.subtitle,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      imagePath: 'assets/onboard1.webp',
      title: 'Every Love Story\nDeserves to Be\nCelebrated',
      subtitle: 'Make every anniversary\na beautiful memory.',
    ),
    _OnboardingSlideData(
      imagePath: 'assets/onboard2.webp',
      title: 'Create Something\nTruly Special',
      subtitle: 'Discover beautiful templates\nand romantic inspiration.',
    ),
    _OnboardingSlideData(
      imagePath: 'assets/onborad3.webp',
      title: 'Say It Beautifully',
      subtitle: 'Find the perfect words\nto express your love.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onContinueTap() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    await PreferenceService.setOnboardingCompleted(true);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F9),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) =>
                      _OnboardingSlide(data: _slides[index]),
                ),
              ),

              // Bottom centered page dots + full-width Next / Continue button
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 4, 28, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (index) {
                          final isActive = index == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 8 : 7,
                            height: isActive ? 8 : 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isActive
                                  ? const Color(0xFF7D2343)
                                  : const Color(0xFFEAC2CF),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _onContinueTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE54D78),
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shadowColor: const Color(0xFFE54D78)
                                .withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: Text(
                            isLastPage ? 'Continue' : 'Next',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Top-right Skip button on first 2 screens
          if (!isLastPage)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              right: 16,
              child: GestureDetector(
                onTap: _completeOnboarding,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    'Skip',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5A4E54),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  final _OnboardingSlideData data;
  const _OnboardingSlide({required this.data});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final imageHeight = screenHeight * 0.63;

    return Column(
      children: [
        // Top image with pink S-wave bottom edge
        SizedBox(
          width: double.infinity,
          height: imageHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Pink wave accent layer behind the white wave cutout
              CustomPaint(
                painter: _PinkWaveAccentPainter(),
                child: const SizedBox.expand(),
              ),
              // Main image clipped with smooth S-wave at the bottom
              ClipPath(
                clipper: _WaveImageClipper(),
                child: Image.asset(
                  data.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stack) => Container(
                    color: const Color(0xFFF8E7EC),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFE54D78),
                      size: 56,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Bottom text area
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2B2226),
                    height: 1.18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B5B62),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Path _buildWavePath(Size size, {double yOffset = 0}) {
  final path = Path();
  path.lineTo(0, size.height - 42 + yOffset);
  path.cubicTo(
    size.width * 0.28,
    size.height - 6 + yOffset,
    size.width * 0.65,
    size.height - 66 + yOffset,
    size.width,
    size.height - 26 + yOffset,
  );
  path.lineTo(size.width, 0);
  path.close();
  return path;
}

class _WaveImageClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _buildWavePath(size, yOffset: -12);

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _PinkWaveAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF7B9CA)
      ..style = PaintingStyle.fill;
    canvas.drawPath(_buildWavePath(size), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
