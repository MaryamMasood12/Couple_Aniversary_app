import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:couple_anniversary_app/core/theme/app_theme.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';
import 'package:couple_anniversary_app/screens/splash/view/splash_screen.dart';
import 'package:couple_anniversary_app/core/providers/app_providers.dart';

class ThemeController {
  static final ValueNotifier<ThemeMode> themeModeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  static Future<void> loadTheme() async {
    final mode = await PreferenceService.getThemeMode();
    themeModeNotifier.value = mode;
  }

  static Future<void> setTheme(ThemeMode mode) async {
    themeModeNotifier.value = mode;
    await PreferenceService.setThemeMode(mode);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  await ThemeController.loadTheme();
  await ApiService.loadLocalUserData();
  runApp(const AnniversaryPromptApp());
}

class AnniversaryPromptApp extends StatelessWidget {
  final Widget? homeOverride;

  const AnniversaryPromptApp({
    super.key,
    this.homeOverride,
  });

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: Builder(
        builder: (context) {
          final themeProvider = context.watch<ThemeProvider>();
          final mode = themeProvider.themeMode;
          final isPlatformDark =
              WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
          final isDark = mode == ThemeMode.dark || (mode == ThemeMode.system && isPlatformDark);

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: isDark ? const Color(0xFF1C1116) : Colors.white,
              systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            ),
            child: MaterialApp(
              title: 'Anniversary Prompt App',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeProvider.themeMode,
              home: homeOverride ?? const SplashScreen(),
            ),
          );
        },
      ),
    );
  }
}
