import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:couple_anniversary_app/main.dart';
import 'package:couple_anniversary_app/screens/splash/view/splash_screen.dart';
import 'package:couple_anniversary_app/screens/categories/view/categories_screen.dart';
import 'package:couple_anniversary_app/screens/main_nav/view/main_nav_screen.dart';
import 'package:couple_anniversary_app/screens/templates/view/anniversary_templates_screen.dart';
import 'package:couple_anniversary_app/screens/card_detail/view/card_detail_screen.dart';
import 'package:couple_anniversary_app/screens/settings/view/settings_screen.dart';
import 'package:couple_anniversary_app/core/providers/app_providers.dart';
import 'package:couple_anniversary_app/core/widgets/common_widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Splash Screen renders branding, logo, and loading indicator', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': false});

    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(autoNavigate: false),
      ),
    );

    // Initial pump for animations
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Splash branding elements
    expect(find.text('Anniversary'), findsOneWidget);
    expect(find.text('Prompt App'), findsOneWidget);
    expect(find.text('Celebrate Love, Create Memories'), findsOneWidget);
    expect(find.text('Loading Amazing Prompts...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Splash Screen auto-navigates to Onboarding when not completed, then complete onboarding to Home', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': false});

    await tester.pumpWidget(
      const AnniversaryPromptApp(
        homeOverride: SplashScreen(minDisplayDuration: Duration(milliseconds: 200)),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Anniversary'), findsOneWidget);

    // Wait for splash transition (200ms delay + 600ms page transition)
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 650));

    // Should now be on Onboarding Page 1
    expect(find.text('Welcome to'), findsOneWidget);
    expect(find.text('Anniversary Prompt App'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    // Tap Continue -> Page 2
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Explore AI-Powered'), findsOneWidget);
    expect(find.text('Romantic Prompts'), findsOneWidget);

    // Tap Continue -> Page 3
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Anniversary &'), findsOneWidget);
    expect(find.text('Wedding Cards'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Get Started -> Home
    await tester.tap(find.text('Get Started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));

    // Verify Home Screen loaded
    expect(find.text('Celebrate Love, Create Memories ❤️'), findsOneWidget);
  });

  testWidgets('Splash Screen auto-navigates directly to Home if onboarding already completed', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});

    await tester.pumpWidget(
      const AnniversaryPromptApp(
        homeOverride: SplashScreen(minDisplayDuration: Duration(milliseconds: 200)),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Anniversary'), findsOneWidget);

    // Wait for splash transition
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 650));

    // Verify Home Screen loaded directly without onboarding
    expect(find.text('Celebrate Love, Create Memories ❤️'), findsOneWidget);
  });

  testWidgets('CategoriesScreen displays header, hero, main categories, and more styles', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CategoriesScreen(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Header
    expect(find.text('Categories'), findsWidgets);

    // Verify Hero Section
    expect(find.text('Explore Our'), findsOneWidget);
    expect(find.text('Find the perfect style for your romantic moments'), findsOneWidget);

    // Verify Main Categories
    expect(find.text('Sunset\nDate'), findsOneWidget);
    expect(find.text('Studio\nEditorial'), findsOneWidget);
    expect(find.text('Cinematic\nCouple'), findsOneWidget);
    expect(find.text('Travel\nRomance'), findsOneWidget);

    // Verify More Styles
    expect(find.text('More Styles'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);
    expect(find.text('Pre-Wedding'), findsOneWidget);
  });

  testWidgets('Bottom navigation tab switching to CategoriesScreen and tapping a category navigates to prompts', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap Categories tab in bottom navigation
    await tester.tap(find.text('Categories').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Categories Screen is visible
    expect(find.text('Explore Our'), findsOneWidget);
    expect(find.text('Sunset\nDate'), findsOneWidget);

    // Tap Sunset Date category card
    await tester.tap(find.text('Sunset\nDate'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Prompts View All Screen opened
    expect(find.text('Sunset Date'), findsWidgets);
  });

  testWidgets('AnniversaryTemplatesScreen renders header, search, tabs, filter chips, and cards', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AnniversaryTemplatesScreen(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Header
    expect(find.text('Anniversary Templates'), findsOneWidget);
    expect(find.text('Beautiful designs for every love story'), findsOneWidget);

    // Verify Search
    expect(find.text('Search templates...'), findsOneWidget);

    // Verify Tabs
    expect(find.text('Anniversary'), findsOneWidget);
    expect(find.text('Wedding'), findsOneWidget);

    // Verify Filter Chips
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Milestones'), findsOneWidget);
    expect(find.text('Romantic'), findsOneWidget);
    expect(find.text('Elegant'), findsOneWidget);
    expect(find.text('60 Templates'), findsOneWidget);

    // Verify Grid cards
    expect(find.text('Classic Anniversary'), findsOneWidget);
  });

  testWidgets('AnniversaryTemplatesScreen tab switching loads Wedding templates and detail screen navigates', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AnniversaryTemplatesScreen(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Switch to Wedding Tab
    await tester.tap(find.text('Wedding'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Wedding Cards loaded
    expect(find.text('Wedding & Marriage Design #1'), findsOneWidget);

    // Tap Wedding card to open detail
    await tester.tap(find.text('Wedding & Marriage Design #1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Card Detail Screen is visible with placeholders and Copy button
    expect(find.byType(CardDetailScreen), findsOneWidget);
    expect(find.text('Copy Customized Card Prompt'), findsOneWidget);

    // Scroll to copy button and tap
    await tester.ensureVisible(find.text('Copy Customized Card Prompt'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Copy Customized Card Prompt'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify snackbar feedback
    expect(find.text('Customized Card Prompt copied! 💌'), findsOneWidget);
  });

  testWidgets('SettingsScreen renders General & Support sections with functional theme and options', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'system',
      'notifications_enabled': true,
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: SettingsScreen(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Title & Sections
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);

    // Verify General items
    expect(find.text('Theme Mode'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);

    // Verify Support items
    expect(find.text('About AI Prompt Studio'), findsOneWidget);
    expect(find.text('Rate App'), findsOneWidget);
    expect(find.text('Share with Friends'), findsOneWidget);
    expect(find.text('Contact Support'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsOneWidget);

    // Test Contact Support tap
    await tester.tap(find.text('Contact Support'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Support email copied: gammaappsofficial@gmail.com ✉️'), findsOneWidget);

    // Test Theme Mode switching to Dark
    await tester.tap(find.text('Dark'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Theme set to Romantic Dark Mode 🌙'), findsOneWidget);

    // Test Notifications toggle
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Notifications have been paused.'), findsOneWidget);

    // Test Share with Friends
    await tester.tap(find.text('Share with Friends'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Share link copied to clipboard! Send to your loved ones 💕'), findsOneWidget);
  });

  testWidgets('Providers (ThemeProvider, SettingsProvider, FavoritesProvider) manage state reactively', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    late ThemeProvider themeProv;
    late SettingsProvider settingsProv;
    late FavoritesProvider favProv;

    await tester.pumpWidget(
      AppProviders(
        child: Builder(
          builder: (context) {
            themeProv = context.watch<ThemeProvider>();
            settingsProv = context.watch<SettingsProvider>();
            favProv = context.watch<FavoritesProvider>();
            return MaterialApp(
              themeMode: themeProv.themeMode,
              home: Scaffold(
                body: Column(
                  children: [
                    Text('CurrentTheme: ${themeProv.themeMode}'),
                    Text('Notif: ${settingsProv.notificationsEnabled}'),
                    Text('FavCount: ${favProv.totalFavorites}'),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.pump();
    expect(find.text('CurrentTheme: ThemeMode.system'), findsOneWidget);
    expect(find.text('Notif: true'), findsOneWidget);
    expect(find.text('FavCount: 0'), findsOneWidget);

    // Update Theme via Provider
    await themeProv.setThemeMode(ThemeMode.dark);
    await tester.pump();
    expect(find.text('CurrentTheme: ThemeMode.dark'), findsOneWidget);

    // Toggle Favorite via Provider
    await favProv.toggleFavorite(85);
    await tester.pump();
    expect(find.text('FavCount: 1'), findsOneWidget);
    expect(favProv.isFavorite(85), isTrue);

    // Toggle Notifications via Provider
    await settingsProv.setNotificationsEnabled(false);
    await tester.pump();
    expect(find.text('Notif: false'), findsOneWidget);
  });

  testWidgets('Common Reusable Widgets render and respond to interaction properly', (WidgetTester tester) async {
    bool buttonPressed = false;
    bool backPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              RomanticHeaderBar(
                title: 'Romantic Moments',
                subtitle: 'Celebrate your love',
                onBack: () => backPressed = true,
              ),
              RomanticSectionHeader(
                title: 'Popular Styles',
                showAccentBar: true,
                actionLabel: 'View All',
                onActionTap: () {},
              ),
              const RomanticPageIndicators(
                currentIndex: 1,
                count: 3,
              ),
              RomanticPrimaryButton(
                label: 'Celebrate Now',
                icon: Icons.favorite,
                onPressed: () => buttonPressed = true,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();

    // Verify Header Bar
    expect(find.text('Romantic Moments'), findsOneWidget);
    expect(find.text('Celebrate your love'), findsOneWidget);

    // Verify Section Header
    expect(find.text('Popular Styles'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);

    // Verify Primary Button
    expect(find.text('Celebrate Now'), findsOneWidget);

    // Test Back button tap
    await tester.tap(find.byType(RomanticBackButton));
    expect(backPressed, isTrue);

    // Test Primary button tap
    await tester.tap(find.text('Celebrate Now'));
    expect(buttonPressed, isTrue);
  });
}
