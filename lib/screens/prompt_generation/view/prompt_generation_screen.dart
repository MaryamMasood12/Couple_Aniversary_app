import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/full_screen_image_viewer.dart';

class PromptGenerationScreen extends StatefulWidget {
  final String promptText;
  final String title;
  final String? imageUrl;
  final String? categoryName;
  final bool isCardPrompt;
  final Map<String, String>? customValues;

  const PromptGenerationScreen({
    super.key,
    required this.promptText,
    required this.title,
    this.imageUrl,
    this.categoryName,
    this.isCardPrompt = false,
    this.customValues,
  });

  @override
  State<PromptGenerationScreen> createState() => _PromptGenerationScreenState();
}

class _PromptGenerationScreenState extends State<PromptGenerationScreen>
    with TickerProviderStateMixin {
  bool _isGenerating = true;
  late final AnimationController _progressController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  Timer? _statusTimer;
  int _currentStepIndex = 0;
  bool _isLiked = false;
  int _likeCount = 284;
  int _copyCount = 142;

  final List<String> _loadingSteps = [
    '✨ Reading your customized details (Venue, Date, Names)...',
    '🎨 Applying photorealistic 8K anniversary art styles & lighting...',
    '🪄 Optimizing for Midjourney v6, DALL-E 3 & Bing Image Creator...',
    '🎉 Finalizing your high-resolution customized AI prompt...',
  ];

  @override
  void initState() {
    super.initState();

    // 4.5 seconds progress controller
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startGeneration();
  }

  void _startGeneration() {
    setState(() {
      _isGenerating = true;
      _currentStepIndex = 0;
    });

    _progressController.reset();
    _progressController.forward();

    // Cycle through steps every 1.15 seconds (total ~4.5s)
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(milliseconds: 1125), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_currentStepIndex < _loadingSteps.length - 1) {
        setState(() {
          _currentStepIndex++;
        });
      } else {
        timer.cancel();
      }
    });

    // Complete generation after exactly 4.5 seconds
    Future.delayed(const Duration(milliseconds: 4500), () {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _copyPrompt() {
    Clipboard.setData(ClipboardData(text: widget.promptText));
    setState(() {
      _copyCount++;
    });

    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Prompt copied! Ready to paste in Midjourney / AI tools ❤️',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _sharePrompt() async {
    final text = '✨ AI Romantic Prompt:\n\n${widget.promptText}\n\nCreated with Anniversary Prompt App ❤️';
    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        text,
        subject: 'AI Romantic Prompt: ${widget.title}',
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );
    } catch (_) {
      // Fallback: Copy to clipboard if system share unavailable
      _copyPrompt();
    }
  }

  String _getCustomNames() {
    if (widget.customValues == null) return '';
    final m = widget.customValues!;
    final name1 = m['Name 1'] ?? m['BRIDE_NAME'] ?? m['Bride Name'] ?? m['Bride'] ?? '';
    final name2 = m['Name 2'] ?? m['GROOM_NAME'] ?? m['Groom Name'] ?? m['Groom'] ?? '';
    if (name1.isNotEmpty && name2.isNotEmpty) return '$name1 & $name2';
    final couple = m['COUPLE_NAMES'] ?? m['Couple Names'] ?? m['Couple'] ?? '';
    if (couple.isNotEmpty) return couple;
    if (name1.isNotEmpty) return name1;
    if (name2.isNotEmpty) return name2;
    return '';
  }

  String _getCustomDate() {
    if (widget.customValues == null) return '';
    final m = widget.customValues!;
    return m['DATE'] ?? m['Date'] ?? m['Event Date'] ?? m['EVENT_DATE'] ?? '';
  }

  String _getCustomVenue() {
    if (widget.customValues == null) return '';
    final m = widget.customValues!;
    return m['VENUE NAME'] ?? m['VENUE'] ?? m['Venue'] ?? m['Location'] ?? '';
  }

  String _getCustomMilestone() {
    if (widget.customValues == null) return '';
    final m = widget.customValues!;
    return m['YEARS'] ?? m['Years'] ?? m['Milestone'] ?? '';
  }

  void _openFullScreen() {
    final imgUrl = widget.imageUrl ?? '';
    if (imgUrl.isEmpty) return;

    final customNames = _getCustomNames();
    final customDate = _getCustomDate();
    final customVenue = _getCustomVenue();

    final title = (widget.isCardPrompt && customNames.isNotEmpty) ? customNames : widget.title;
    final subtitleList = <String>[];
    if (widget.categoryName != null && widget.categoryName!.isNotEmpty) {
      subtitleList.add(widget.categoryName!);
    }
    if (customDate.isNotEmpty) subtitleList.add(customDate);
    if (customVenue.isNotEmpty) subtitleList.add(customVenue);

    FullScreenImageViewer.open(
      context,
      imageUrl: imgUrl,
      title: title,
      subtitle: subtitleList.isNotEmpty ? subtitleList.join(' • ') : null,
      shareText: '✨ AI Romantic Prompt:\n\n${widget.promptText}\n\nCreated with Anniversary Prompt App ❤️',
    );
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      if (_isLiked) {
        _likeCount++;
        HapticFeedback.selectionClick();
      } else {
        _likeCount--;
      }
    });
  }

  void _showAiToolsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = AppColors.isDark(context);

        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardSurface(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SafeArea(
            top: false,
            bottom: true,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sleek drag handle indicator
                    Center(
                      child: Container(
                        width: 42,
                        height: 4.5,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF4A343E) : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 3.5,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Open in AI Tool',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textColor(context),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: Icon(Icons.close_rounded, color: AppColors.textMutedColor(context)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Prompt will be automatically copied to clipboard. Simply paste inside the tool!',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textMutedColor(context)),
                    ),
                    const SizedBox(height: 16),

                    _buildAiToolTile(
                      icon: Icons.palette_rounded,
                      iconColor: const Color(0xFF0078D4),
                      name: 'Bing Image Creator (DALL-E 3)',
                      desc: 'Auto-loads prompt in Microsoft DALL-E generator',
                      url: 'https://www.bing.com/images/create?q=${Uri.encodeComponent(widget.promptText)}',
                    ),
                    _buildAiToolTile(
                      icon: Icons.chat_bubble_outline_rounded,
                      iconColor: const Color(0xFF10A37F),
                      name: 'ChatGPT / DALL-E',
                      desc: 'Auto-loads prompt in OpenAI ChatGPT message box',
                      url: 'https://chatgpt.com/?q=${Uri.encodeComponent(widget.promptText)}',
                    ),
                    _buildAiToolTile(
                      icon: Icons.photo_library_rounded,
                      iconColor: const Color(0xFFE91E63),
                      name: 'Lexica Art (Instant Photo AI)',
                      desc: 'Instantly generates photorealistic results for your prompt',
                      url: 'https://lexica.art/?q=${Uri.encodeComponent(widget.promptText)}',
                    ),
                    _buildAiToolTile(
                      icon: Icons.sailing_rounded,
                      iconColor: const Color(0xFF7289DA),
                      name: 'Midjourney',
                      desc: 'Copied to clipboard. Paste in Midjourney Discord / Web',
                      url: 'https://www.midjourney.com',
                    ),
                    _buildAiToolTile(
                      icon: Icons.auto_awesome_rounded,
                      iconColor: const Color(0xFF9C27B0),
                      name: 'Google Gemini',
                      desc: 'Copied to clipboard. Paste in Google Gemini prompt box',
                      url: 'https://gemini.google.com/app',
                    ),
                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAiToolTile({
    required IconData icon,
    required Color iconColor,
    required String name,
    required String desc,
    required String url,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: AppColors.textColor(context),
        ),
      ),
      subtitle: Text(
        desc,
        style: TextStyle(
          fontSize: 11.5,
          color: AppColors.textMutedColor(context),
        ),
      ),
      trailing: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.primary),
      onTap: () async {
        Navigator.pop(context);
        _copyPrompt();
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Opening $name... Prompt is auto-loaded & copied! 🚀',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            duration: const Duration(seconds: 3),
          ),
        );
        final uri = Uri.parse(url);
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } catch (_) {
          await launchUrl(uri);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      appBar: AppBar(
        title: Text(
          _isGenerating ? 'Generating Prompt...' : 'Your AI Prompt',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: AppColors.textColor(context),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: AppColors.textColor(context)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14.0),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: const Color(0xFFF43F67),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.20),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9.5),
                child: Image.asset(
                  'assets/images/home_appbar_user.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isGenerating ? _buildLoadingView() : _buildGeneratedResultView(),
    );
  }

  /// 4.5-Second Loading State with Romantic Animations
  Widget _buildLoadingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Pulsing Glowing Romantic Couple Logo
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: const Color(0xFFF43F67),
                    width: 2.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.45),
                      blurRadius: 30,
                      spreadRadius: 2,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/home_appbar_user.jpg',
                        fit: BoxFit.cover,
                      ),
                      // Subtle corner glowing AI badge
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF43F67),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 36),

            // Title
            Text(
              'Crafting Your Romantic Prompt',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
                color: AppColors.textColor(context),
              ),
            ),

            const SizedBox(height: 8),

            // Animated Status Step Text
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _loadingSteps[_currentStepIndex],
                key: ValueKey<int>(_currentStepIndex),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.35,
                ),
              ),
            ),

            const SizedBox(height: 28),

            // 4.5s Progress Bar
            AnimatedBuilder(
              animation: _progressController,
              builder: (context, child) {
                return Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _progressController.value,
                        backgroundColor: AppColors.cardBorder(context),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${(_progressController.value * 100).toInt()}% Complete',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMutedColor(context),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),

            // Romantic tips
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardSurface(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder(context)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_outlined, color: Color(0xFFE5A824), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      (widget.isCardPrompt && _getCustomNames().isNotEmpty)
                          ? 'Personalizing card for ${_getCustomNames()} with your chosen date and venue...'
                          : 'Customizing with your venue, date, and love story details...',
                      style: TextStyle(fontSize: 12, color: AppColors.textMutedColor(context)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Generated Prompt Result Screen with Copy, Share, Like, and Open in AI Tools
  Widget _buildGeneratedResultView() {
    return SafeArea(
      top: false,
      bottom: true,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Success Banner Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFC8E6C9)),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32), size: 22),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Prompt Generated Successfully! Ready to use.',
                    style: TextStyle(
                      color: Color(0xFF1B5E20),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Image & Title Card or Customized Card Preview
          if (widget.isCardPrompt && widget.customValues != null && widget.customValues!.isNotEmpty) ...[
            _buildCustomizedCardPreview(),
            _buildCustomizedDetailsSummary(context),
          ] else ...[
            GestureDetector(
              onTap: _openFullScreen,
              child: Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      (widget.imageUrl != null && widget.imageUrl!.isNotEmpty)
                          ? (widget.imageUrl!.startsWith('asset:')
                              ? Image.asset(
                                  widget.imageUrl!.substring(6),
                                  fit: BoxFit.cover,
                                )
                              : CachedNetworkImage(
                                  imageUrl: widget.imageUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (c, u) => Container(color: const Color(0xFF33161E)),
                                  errorWidget: (c, u, e) => Image.asset(
                                    'assets/images/home_appbar_user.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ))
                          : Image.asset(
                              'assets/images/home_appbar_user.jpg',
                              fit: BoxFit.cover,
                            ),
                      // Gradient overlay
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.65),
                              ],
                              stops: const [0.45, 1.0],
                            ),
                          ),
                        ),
                      ),
                      // Full Screen Badge (Top Right)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: FullScreenBadge(
                          onTap: _openFullScreen,
                        ),
                      ),
                      // Title over image
                      Positioned(
                        bottom: 12,
                        left: 14,
                        right: 14,
                        child: Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Generated Prompt Box
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardSurface(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.cardBorder(context), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFF43F67),
                          width: 1.4,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6.6),
                        child: Image.asset(
                          'assets/images/home_appbar_user.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      'AI Generation Prompt',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textColor(context),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.subtleContainer(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '8K Photorealistic',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Prompt Text
                SelectableText(
                  widget.promptText,
                  style: GoogleFonts.outfit(
                    fontSize: 14.5,
                    color: AppColors.textColor(context),
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 14),

                // Stats footer
                Row(
                  children: [
                    Icon(Icons.favorite_rounded, color: _isLiked ? AppColors.primary : Colors.grey, size: 14),
                    const SizedBox(width: 4),
                    Text('$_likeCount Likes', style: TextStyle(fontSize: 11.5, color: AppColors.textMutedColor(context))),
                    const SizedBox(width: 14),
                    const Icon(Icons.copy_rounded, color: Colors.grey, size: 13),
                    const SizedBox(width: 4),
                    Text('$_copyCount Copies', style: TextStyle(fontSize: 11.5, color: AppColors.textMutedColor(context))),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 4 Action Buttons: Copy, Share, Like, Open in AI Tools
          Row(
            children: [
              // 1. Copy Button (Large Primary)
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onTap: _copyPrompt,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFF43F67),
                          Color(0xFFE02D54),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.copy_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Copy Prompt',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // 2. Share Button
              GestureDetector(
                onTap: _sharePrompt,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFDE8EE)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.share_rounded,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // 3. Like Button
              GestureDetector(
                onTap: _toggleLike,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _isLiked ? const Color(0xFFFDE8EE) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isLiked ? AppColors.primary : const Color(0xFFFDE8EE),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      _isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: _isLiked ? AppColors.primary : AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 4. Open in AI Tools Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _showAiToolsBottomSheet,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: Colors.white,
              ),
              icon: const Icon(Icons.rocket_launch_rounded, color: AppColors.primary, size: 19),
              label: const Text(
                'Open in AI Tools (Midjourney / Bing / DALL-E)',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Regenerate Button
          Center(
            child: TextButton.icon(
              onPressed: _startGeneration,
              icon: const Icon(Icons.refresh_rounded, size: 18, color: AppColors.textSecondary),
              label: const Text(
                'Regenerate Prompt Variations',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 36),
        ],
      ),
    ),
  );
  }

  Widget _buildCustomizedCardPreview() {
    final names = _getCustomNames();
    final date = _getCustomDate();
    final venue = _getCustomVenue();
    final milestone = _getCustomMilestone();

    return GestureDetector(
      onTap: _openFullScreen,
      child: Container(
        height: 250,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFF43F67).withValues(alpha: 0.35),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.16),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              (widget.imageUrl != null && widget.imageUrl!.isNotEmpty)
                  ? (widget.imageUrl!.startsWith('asset:')
                      ? Image.asset(
                          widget.imageUrl!.substring(6),
                          fit: BoxFit.cover,
                        )
                      : CachedNetworkImage(
                          imageUrl: widget.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (c, u) => Container(color: const Color(0xFF33161E)),
                          errorWidget: (c, u, e) => Image.asset(
                            'assets/images/home_appbar_user.jpg',
                            fit: BoxFit.cover,
                          ),
                        ))
                  : Image.asset(
                      'assets/images/home_appbar_user.jpg',
                      fit: BoxFit.cover,
                    ),

              // Romantic luxury gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.50),
                      Colors.black.withValues(alpha: 0.22),
                      Colors.black.withValues(alpha: 0.88),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),

              // Decorative inner luxury border
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 1.0,
                    ),
                  ),
                ),
              ),

              // Top row: Category tag & Full Screen Badge
              Positioned(
                top: 14,
                left: 14,
                right: 14,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.48),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.7),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 12),
                          const SizedBox(width: 5),
                          Text(
                            (widget.categoryName != null && widget.categoryName!.isNotEmpty)
                                ? widget.categoryName!.toUpperCase()
                                : 'CUSTOMIZED CARD',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FullScreenBadge(onTap: _openFullScreen),
                  ],
                ),
              ),

              // Center / Bottom Customized Content
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (milestone.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF43F67).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          milestone,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],

                    // Couple Names
                    Text(
                      names.isNotEmpty ? names : widget.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.85),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Date & Venue badges
                    if (date.isNotEmpty || venue.isNotEmpty) ...[
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (date.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.calendar_month_rounded, color: Color(0xFFFFB6C1), size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    date,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (venue.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on_rounded, color: Color(0xFFFFB6C1), size: 12),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      venue,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomizedDetailsSummary(BuildContext context) {
    if (widget.customValues == null || widget.customValues!.isEmpty) {
      return const SizedBox.shrink();
    }

    final isDark = AppColors.isDark(context);

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder(context)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x0CF43F67),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Your Customized Details Applied',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor(context),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded, color: Color(0xFF2E7D32), size: 12),
                    SizedBox(width: 3),
                    Text(
                      'Applied',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.customValues!.entries.map((entry) {
              final label = entry.key;
              final val = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.subtleContainer(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.cardBorder(context),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$label: ',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMutedColor(context),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        val,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
