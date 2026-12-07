import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/screens/home/view/home_screen.dart';
import 'package:couple_anniversary_app/screens/categories/view/categories_screen.dart';
import 'package:couple_anniversary_app/screens/templates/view/anniversary_templates_screen.dart';
import 'package:couple_anniversary_app/screens/favorites/view/favorites_screen.dart';
import 'package:couple_anniversary_app/screens/history/view/history_screen.dart';
import 'package:couple_anniversary_app/screens/settings/view/settings_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
        onNavigateToCategories: () {
          setState(() {
            _currentIndex = 1;
          });
        },
      ),
      CategoriesScreen(
        onBack: () {
          setState(() {
            _currentIndex = 0;
          });
        },
        onFavorites: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FavoritesScreen()),
          );
        },
      ),
      AnniversaryTemplatesScreen(
        onBack: () {
          setState(() {
            _currentIndex = 0;
          });
        },
      ),
      const HistoryScreen(),
      SettingsScreen(
        onBack: () {
          setState(() {
            _currentIndex = 0;
          });
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.navBarBackground(context),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.cardBorder(context)),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.45)
                      : const Color(0x1CF43F67),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_rounded,
                  unselectedIcon: Icons.home_outlined,
                  label: 'Home',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.grid_view_rounded,
                  unselectedIcon: Icons.grid_view_outlined,
                  label: 'Categories',
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.style_rounded,
                  unselectedIcon: Icons.style_outlined,
                  label: 'Templates',
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.access_time_filled_rounded,
                  unselectedIcon: Icons.access_time_rounded,
                  label: 'History',
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.settings_rounded,
                  unselectedIcon: Icons.settings_outlined,
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData unselectedIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;
    final isDark = AppColors.isDark(context);
    final unselectedColor = isDark ? const Color(0xFFB5A4AB) : const Color(0xFF81777D);

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3B1E28) : AppColors.pillActiveBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 21,
                  color: AppColors.primary,
                ),
              )
            else
              Icon(
                unselectedIcon,
                size: 21,
                color: unselectedColor,
              ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
