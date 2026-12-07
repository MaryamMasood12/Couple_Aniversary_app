import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';
import 'package:couple_anniversary_app/screens/main_nav/view/main_nav_screen.dart';
import 'package:couple_anniversary_app/screens/onboarding/view/onboarding_screen.dart';

const _darkBg2 = Color(0xFF0F040A);

/// Full-Screen Immersive Anniversary Splash Screen
class SplashScreen extends StatefulWidget {
  final Duration minDisplayDuration;
  final bool autoNavigate;

  const SplashScreen({
    super.key,
    this.minDisplayDuration = const Duration(seconds: 4),
    this.autoNavigate = true,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainCtrl;
  late final AnimationController _progressCtrl;
  late final Animation<Offset> _nameSlide;
  late final Animation<double> _nameFade;

  @override
  void initState() {
    super.initState();
    _mainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _progressCtrl = AnimationController(
      vsync: this,
      duration: widget.minDisplayDuration,
    )..forward();

    _nameSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _mainCtrl,
      curve: Curves.easeOutCubic,
    ));

    _nameFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    _mainCtrl.forward();

    if (widget.autoNavigate) {
      _initializeApp();
    }
  }

  Future<void> _initializeApp() async {
    final stopwatch = Stopwatch()..start();
    bool onboardingCompleted = false;

    try {
      final results = await Future.wait([
        PreferenceService.isOnboardingCompleted(),
        ApiService.fetchSubcategories(),
        ApiService.preloadAllPrompts(),
        ApiService.fetchCardPrompts(categoryId: 3, page: 1, limit: 60),
      ]);
      onboardingCompleted = (results[0] as bool?) ?? false;
    } catch (e) {
      debugPrint('Splash initialization error: $e');
      try {
        onboardingCompleted = await PreferenceService.isOnboardingCompleted();
      } catch (_) {}
    }

    final elapsed = stopwatch.elapsedMilliseconds;
    final minMs = widget.minDisplayDuration.inMilliseconds;
    if (elapsed < minMs) {
      await Future.delayed(Duration(milliseconds: minMs - elapsed));
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity:
              CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: onboardingCompleted
              ? const MainNavScreen()
              : const OnboardingScreen(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mainCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg2,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen splash image
          Positioned.fill(
            child: Image.asset(
              'assets/splash.png',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stack) => Container(
                color: _darkBg2,
              ),
            ),
          ),

          // Soft gradient scrim so the app name stands out clearly
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    _darkBg2.withValues(alpha: 0.45),
                    _darkBg2.withValues(alpha: 0.72),
                  ],
                  stops: const [0.0, 0.42, 0.68, 1.0],
                ),
              ),
            ),
          ),

          // Prominent app name positioned slightly below center
          Align(
            alignment: const Alignment(0.0, 0.34),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: SlideTransition(
                position: _nameSlide,
                child: FadeTransition(
                  opacity: _nameFade,
                  child: const _AppNameText(),
                ),
              ),
            ),
          ),

          // Sleek animated loading line at the bottom (4 seconds)
          Positioned(
            bottom: MediaQuery.paddingOf(context).bottom + 36,
            left: 48,
            right: 48,
            child: AnimatedBuilder(
              animation: _progressCtrl,
              builder: (context, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 5,
                    color: Colors.white.withValues(alpha: 0.25),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _progressCtrl.value.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFF8FAB),
                              Color(0xFFF43F67),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF43F67)
                                  .withValues(alpha: 0.6),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AppNameText extends StatelessWidget {
  const _AppNameText();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Anniversary',
          textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            fontSize: 44,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 1.4,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.65),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
              Shadow(
                color: const Color(0xFFF43F67).withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'P R O M P T S',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFFFD6E0),
            letterSpacing: 7,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.7),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
