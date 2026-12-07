import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:couple_anniversary_app/main.dart';
import 'package:couple_anniversary_app/core/config/app_config.dart';
import 'package:couple_anniversary_app/core/providers/app_providers.dart';
import 'package:couple_anniversary_app/core/services/preference_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const SettingsScreen({
    super.key,
    this.onBack,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final notif = await PreferenceService.areNotificationsEnabled();
    if (mounted) {
      setState(() {
        _notificationsEnabled = notif;
      });
    }
  }

  void _onThemeModeChanged(ThemeMode mode) {
    try {
      context.read<ThemeProvider>().setThemeMode(mode);
    } catch (_) {}
    ThemeController.setTheme(mode);

    String label = 'System Default';
    if (mode == ThemeMode.light) label = 'Light Mode ☀️';
    if (mode == ThemeMode.dark) label = 'Romantic Dark Mode 🌙';

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Theme set to $label'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onNotificationToggle(bool enabled) {
    setState(() {
      _notificationsEnabled = enabled;
    });
    try {
      context.read<SettingsProvider>().setNotificationsEnabled(enabled);
    } catch (_) {}
    PreferenceService.setNotificationsEnabled(enabled);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled
              ? 'Daily romantic reminders enabled! 💖'
              : 'Notifications have been paused.',
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAboutDialog() {
    final isDark = AppColors.isDark(context);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.dialogBackground(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Logo
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFF43F67),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/home_appbar_user.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Anniversary Prompt App',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textColor(context),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Couple Anniversary App • Version 1.0.0',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Celebrate Love, Create Memories ❤️\n\n'
                    'Your all-in-one companion for romantic couple photoshoots, anniversary milestones, and wedding invitation prompts. Powered by the live MegaPromptHub API.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.textMutedColor(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2C1922) : const Color(0xFFFFF0F4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder(context)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Developer', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMutedColor(context))),
                            Text(AppConfig.developerName, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textColor(context))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Support', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMutedColor(context))),
                            Text(AppConfig.supportEmail, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Package', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMutedColor(context))),
                            Text(AppConfig.appPackageName, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textColor(context))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  RomanticPrimaryButton(
                    label: 'Close',
                    width: double.infinity,
                    height: 46,
                    borderRadius: 14,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showRateAppDialog() async {
    final Uri marketUri = Uri.parse('market://details?id=${AppConfig.appPackageName}');
    final Uri webUri = Uri.parse(AppConfig.playStoreUrl);

    bool opened = false;
    try {
      if (await canLaunchUrl(marketUri)) {
        opened = await launchUrl(marketUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    if (!opened) {
      try {
        if (await canLaunchUrl(webUri)) {
          opened = await launchUrl(webUri, mode: LaunchMode.externalApplication);
        }
      } catch (_) {}
    }

    if (!opened) {
      try {
        await launchUrl(webUri);
      } catch (_) {
        if (mounted) {
          Clipboard.setData(ClipboardData(text: AppConfig.playStoreUrl));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Play Store link copied to clipboard!'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      }
    }
  }

  Future<void> _openMoreApps() async {
    final Uri marketUri = Uri.parse(AppConfig.moreAppsMarketUrl);
    final Uri webUri = Uri.parse(AppConfig.moreAppsWebUrl);
    final Uri searchUri = Uri.parse(AppConfig.moreAppsSearchUrl);

    bool opened = false;

    try {
      // 1. Try opening via Play Store market:// protocol (direct Play Store app)
      if (await canLaunchUrl(marketUri)) {
        opened = await launchUrl(
          marketUri,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (_) {}

    if (!opened) {
      try {
        // 2. Try opening via Play Store developer page
        if (await canLaunchUrl(webUri)) {
          opened = await launchUrl(
            webUri,
            mode: LaunchMode.externalApplication,
          );
        }
      } catch (_) {}
    }

    if (!opened) {
      try {
        // 3. Try opening via Play Store publisher search
        if (await canLaunchUrl(searchUri)) {
          opened = await launchUrl(
            searchUri,
            mode: LaunchMode.externalApplication,
          );
        }
      } catch (_) {}
    }

    if (!opened && mounted) {
      Clipboard.setData(const ClipboardData(text: AppConfig.moreAppsWebUrl));
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.open_in_new_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text('Play Store account link copied to clipboard!'),
              ),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _shareWithFriends() async {
    const shareMessage =
        'Celebrate Love & Create Memories with Anniversary Prompt App ❤️\n\n'
        '✨ Generate stunning AI couple photo prompts\n'
        '💌 Customize anniversary & wedding cards\n'
        '🪄 Photorealistic prompts for Midjourney, ChatGPT & Bing Image Creator\n\n'
        'Download now on Google Play Store:\n'
        'https://play.google.com/store/apps/details?id=com.gammaapps.anniversary.prompts.app';

    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        shareMessage,
        subject: 'Download Anniversary Prompt App ❤️',
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );
    } catch (_) {
      Clipboard.setData(const ClipboardData(text: shareMessage));
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Share link copied to clipboard! Send to your loved ones 💕'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  Future<void> _contactSupport() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      queryParameters: {
        'subject': 'Anniversary Prompt App Support',
        'body': 'Hi Gamma Apps Team,\n\nI need assistance with Anniversary Prompt App (v${AppConfig.version}):\n\n',
      },
    );

    bool opened = false;
    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        opened = await launchUrl(emailLaunchUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    if (!opened) {
      try {
        opened = await launchUrl(emailLaunchUri);
      } catch (_) {}
    }

    if (!opened && mounted) {
      Clipboard.setData(const ClipboardData(text: AppConfig.supportEmail));
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Support email copied: ${AppConfig.supportEmail} ✉️'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  Future<void> _showPrivacyPolicy() async {
    final uri = Uri.parse(AppConfig.privacyPolicyUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {
      try {
        await launchUrl(uri);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open browser. Link: https://sites.google.com/view/anniversarypromptapp'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final activeThemeMode = themeProvider.themeMode;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      body: SafeArea(
        child: Column(
          children: [
                // Top Header (Back & Title)
                RomanticHeaderBar(
                  title: 'Settings',
                  onBack: widget.onBack,
                ),

                const SizedBox(height: 8),

                // Settings List
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // SECTION 1: General
                        _buildSectionHeader('General'),
                        const SizedBox(height: 8),
                        _buildCardContainer(
                          children: [
                            // 1. Simple Dark Theme Toggle
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  _buildLeadingIcon(Icons.dark_mode_outlined),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Dark Theme',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textColor(context),
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: activeThemeMode == ThemeMode.dark ||
                                        (activeThemeMode == ThemeMode.system &&
                                            AppColors.isDark(context)),
                                    activeTrackColor: AppColors.primary,
                                    activeColor: Colors.white,
                                    onChanged: (enabled) => _onThemeModeChanged(
                                      enabled
                                          ? ThemeMode.dark
                                          : ThemeMode.light,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            _buildDivider(),

                            // 2. Notifications Toggle
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  _buildLeadingIcon(Icons.notifications_none_rounded),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Notifications',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textColor(context),
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: _notificationsEnabled,
                                    activeTrackColor: AppColors.primary,
                                    activeColor: Colors.white,
                                    onChanged: _onNotificationToggle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // SECTION 2: Support & More
                        _buildSectionHeader('Support & More'),
                        const SizedBox(height: 8),
                        _buildCardContainer(
                          children: [
                            // 1. More Apps (Play Store Account)
                            _buildNavigationTile(
                              icon: Icons.apps_rounded,
                              title: 'More Apps',
                              onTap: _openMoreApps,
                            ),
                            _buildDivider(),

                            // 2. Rate App
                            _buildNavigationTile(
                              icon: Icons.star_outline_rounded,
                              title: 'Rate App',
                              onTap: _showRateAppDialog,
                            ),
                            _buildDivider(),

                            // 3. Share with Friends
                            _buildNavigationTile(
                              icon: Icons.share_outlined,
                              title: 'Share with Friends',
                              onTap: _shareWithFriends,
                            ),
                            _buildDivider(),

                            // 4. Contact Support
                            _buildNavigationTile(
                              icon: Icons.email_outlined,
                              title: 'Contact Support',
                              onTap: _contactSupport,
                            ),
                            _buildDivider(),

                            // 5. About Couple Anniversary App
                            _buildNavigationTile(
                              icon: Icons.info_outline_rounded,
                              title: 'About Couple Anniversary App',
                              onTap: _showAboutDialog,
                            ),
                            _buildDivider(),

                            // 6. Privacy Policy
                            _buildNavigationTile(
                              icon: Icons.shield_outlined,
                              title: 'Privacy Policy',
                              onTap: _showPrivacyPolicy,
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // App Version
                        Center(
                          child: Text(
                            'Version 1.0.0',
                            style: GoogleFonts.outfit(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMutedColor(context),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

  Widget _buildSectionHeader(String title) {
    return RomanticSectionHeader(
      title: title,
      padding: const EdgeInsets.only(left: 4, bottom: 2),
    );
  }

  Widget _buildCardContainer({required List<Widget> children}) {
    final isDark = AppColors.isDark(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder(context)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.3) : const Color(0x0CF43F67),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildLeadingIcon(IconData icon) {
    final isDark = AppColors.isDark(context);

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF331A25) : const Color(0xFFFFF0F4),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: AppColors.primary,
        size: 20,
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _buildLeadingIcon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor(context),
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMutedColor(context),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.cardBorder(context),
      ),
    );
  }
}
