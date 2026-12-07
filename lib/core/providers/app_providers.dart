import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:couple_anniversary_app/core/providers/theme_provider.dart';
import 'package:couple_anniversary_app/core/providers/settings_provider.dart';
import 'package:couple_anniversary_app/core/providers/favorites_provider.dart';
import 'package:couple_anniversary_app/core/providers/categories_provider.dart';
import 'package:couple_anniversary_app/core/providers/templates_provider.dart';

export 'theme_provider.dart';
export 'settings_provider.dart';
export 'favorites_provider.dart';
export 'categories_provider.dart';
export 'templates_provider.dart';

/// AppProviders helper to wrap the app root in MultiProvider cleanly
class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => CategoriesProvider()),
        ChangeNotifierProvider(create: (_) => TemplatesProvider()),
      ],
      child: child,
    );
  }
}
