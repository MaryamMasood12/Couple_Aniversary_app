import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';
import 'package:couple_anniversary_app/screens/templates/view/anniversary_templates_screen.dart';
import 'package:couple_anniversary_app/screens/view_all/view/prompts_view_all_screen.dart';
import 'package:couple_anniversary_app/screens/view_all/view/simple_image_view_screen.dart';

class CategoryPromptGenerateScreen extends StatefulWidget {
  final PromptModel prompt;
  final bool isTemplate;

  const CategoryPromptGenerateScreen({
    super.key,
    required this.prompt,
    this.isTemplate = false,
  });

  @override
  State<CategoryPromptGenerateScreen> createState() =>
      _CategoryPromptGenerateScreenState();
}

class _CategoryPromptGenerateScreenState
    extends State<CategoryPromptGenerateScreen> {
  int _secondsRemaining = 3;
  bool _isCountingDown = false;
  bool _isGenerated = false;
  bool _isExpanded = false;
  Timer? _countdownTimer;
  List<PromptModel> _relatedItems = [];
  bool _isLoadingRelated = true;

  @override
  void initState() {
    super.initState();
    if (widget.isTemplate) {
      final cachedCards = ApiService.getCachedCards(3);
      if (cachedCards != null && cachedCards.isNotEmpty) {
        _relatedItems = cachedCards
            .where((c) => c.id != widget.prompt.id)
            .take(15)
            .map(
              (c) => PromptModel(
                id: c.id,
                label: c.title,
                promptText: c.buildCustomizedPrompt(c.defaultValues),
                rawImageUrl:
                    c.fullImageUrl.isNotEmpty ? c.fullImageUrl : c.rawImageUrl,
                likes: c.likesCount,
                copyCount: c.copyCount,
                categories: [c.categoryName],
              ),
            )
            .toList();
        _isLoadingRelated = false;
        return;
      }
    } else {
      final cachedPrompts = ApiService.cachedAllPrompts;
      if (cachedPrompts != null && cachedPrompts.isNotEmpty) {
        final targetCat = widget.prompt.categories.isNotEmpty
            ? widget.prompt.categories.first.toLowerCase()
            : '';
        var filtered = cachedPrompts.where((p) {
          if (p.id == widget.prompt.id) return false;
          if (targetCat.isEmpty) return true;
          return p.categories.any((c) => c.toLowerCase() == targetCat);
        }).toList();
        if (filtered.isEmpty) {
          filtered =
              cachedPrompts.where((p) => p.id != widget.prompt.id).toList();
        }
        _relatedItems = filtered.take(12).toList();
        _isLoadingRelated = false;
        return;
      }
    }
    _loadRelatedItems();
  }

  Future<void> _loadRelatedItems() async {
    try {
      if (widget.isTemplate) {
        final cards = await ApiService.fetchCardPrompts(
          categoryId: 3,
          page: 1,
          limit: 15,
        );
        final mapped = cards
            .where((c) => c.id != widget.prompt.id)
            .map(
              (c) => PromptModel(
                id: c.id,
                label: c.title,
                promptText: c.buildCustomizedPrompt(c.defaultValues),
                rawImageUrl:
                    c.fullImageUrl.isNotEmpty ? c.fullImageUrl : c.rawImageUrl,
                likes: c.likesCount,
                copyCount: c.copyCount,
                categories: [c.categoryName],
              ),
            )
            .toList();
        if (mounted) {
          setState(() {
            _relatedItems = mapped;
            _isLoadingRelated = false;
          });
        }
      } else {
        final res = await ApiService.fetchPrompts(perPage: 40);
        final all = (res['prompts'] as List<PromptModel>?) ?? [];
        final targetCat = widget.prompt.categories.isNotEmpty
            ? widget.prompt.categories.first.toLowerCase()
            : '';
        var filtered = all.where((p) {
          if (p.id == widget.prompt.id) return false;
          if (targetCat.isEmpty) return true;
          return p.categories.any((c) => c.toLowerCase() == targetCat);
        }).toList();
        if (filtered.isEmpty) {
          filtered = all.where((p) => p.id != widget.prompt.id).toList();
        }
        if (mounted) {
          setState(() {
            _relatedItems = filtered.take(12).toList();
            _isLoadingRelated = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingRelated = false);
      }
    }
  }

  void _startCountdown() {
    if (_isCountingDown) return;
    _countdownTimer?.cancel();
    setState(() {
      _secondsRemaining = 3;
      _isCountingDown = true;
      _isGenerated = false;
      _isExpanded = false;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining > 1) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
          _isCountingDown = false;
          _isGenerated = true;
        });
        ApiService.addPromptToHistory(widget.prompt);
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Color _countdownButtonColor() {
    if (!_isCountingDown || _isGenerated) return AppColors.primary;
    switch (_secondsRemaining) {
      case 3:
        return const Color(0xFFE11D48);
      case 2:
        return const Color(0xFFD97706);
      case 1:
        return const Color(0xFF059669);
      default:
        return AppColors.primary;
    }
  }

  void _openEnlargedImage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimpleImageViewScreen(
          imageUrl: widget.prompt.fullImageUrl,
        ),
      ),
    );
  }

  void _copyFullPrompt() {
    Clipboard.setData(ClipboardData(text: widget.prompt.promptText));
    ApiService.addPromptToHistory(widget.prompt);
    ApiService.postPromptStats(promptId: widget.prompt.id, action: 'copy');
    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 19),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Full prompt copied to clipboard!',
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

  Future<void> _shareFullPrompt() async {
    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        widget.prompt.promptText,
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );
    } catch (_) {
      _copyFullPrompt();
    }
  }

  void _goHome() {
    if (_isGenerated) {
      ApiService.addPromptToHistory(widget.prompt);
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _openAiTool(String name, String url) async {
    Clipboard.setData(ClipboardData(text: widget.prompt.promptText));
    ApiService.addPromptToHistory(widget.prompt);
    ApiService.postPromptStats(promptId: widget.prompt.id, action: 'copy');

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Prompt copied! Opening $name...',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );

    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.prompt.fullImageUrl;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      body: SafeArea(
        child: !_isGenerated
            ? _buildCountdownView(context, imageUrl)
            : _buildGeneratedView(context, imageUrl),
      ),
    );
  }

  Widget _buildCountdownView(BuildContext context, String imageUrl) {
    final btnColor = _countdownButtonColor();
    final screenHeight = MediaQuery.of(context).size.height;
    final imageHeight = (screenHeight * 0.48).clamp(280.0, 420.0);

    return Stack(
      children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 56, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Selected Image with Favorite (top-right)
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: imageHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildImage(context, imageUrl),
                      // Top-right Favorite (Heart)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              ApiService.toggleFavoritePrompt(widget.prompt);
                            });
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              ApiService.favoritePromptIds
                                      .contains(widget.prompt.id)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: ApiService.favoritePromptIds
                                      .contains(widget.prompt.id)
                                  ? AppColors.primary
                                  : Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // View & Copy icon-only row below the card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: _openEnlargedImage,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.visibility_outlined,
                          color: AppColors.textColor(context),
                          size: 22,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _copyFullPrompt,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.copy_rounded,
                          color: AppColors.textColor(context),
                          size: 21,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Generate Prompt Countdown Button
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  color: btnColor,
                  borderRadius: BorderRadius.circular(27),
                  boxShadow: [
                    BoxShadow(
                      color: btnColor.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(27),
                    onTap: _isCountingDown ? null : _startCountdown,
                    child: Center(
                      child: _isCountingDown
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: 0.22),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$_secondsRemaining',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Generating Prompt in $_secondsRemaining...',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Generate Prompt',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),

              // Related Images Section below the button (with shimmer while loading)
              if (_isLoadingRelated || _relatedItems.isNotEmpty) ...[
                const SizedBox(height: 22),
                _buildRelatedSection(context),
              ],
            ],
          ),
        ),
        _buildBackButton(context),
      ],
    );
  }

  Widget _buildRelatedSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.isTemplate ? 'Related Templates' : 'Related Prompts',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textColor(context),
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => widget.isTemplate
                        ? const AnniversaryTemplatesScreen()
                        : const PromptsViewAllScreen(),
                  ),
                );
              },
              child: Row(
                children: [
                  Text(
                    'View all',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 155,
          child: _isLoadingRelated
              ? ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 4,
                  itemBuilder: (_, _) => const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: ShimmerBox(
                      width: 112,
                      height: 155,
                      borderRadius: 14,
                    ),
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _relatedItems.length,
                  itemBuilder: (context, index) {
                    final item = _relatedItems[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryPromptGenerateScreen(
                              prompt: item,
                              isTemplate: widget.isTemplate,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 112,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.cardBorder(context),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: _buildImage(context, item.fullImageUrl),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGeneratedView(BuildContext context, String imageUrl) {
    final isDark = AppColors.isDark(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final imageHeight = (screenHeight * 0.33).clamp(210.0, 290.0);

    return Column(
      children: [
        // Top Bar with Back on left, Title centered, Done on top-right
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface(context),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardBorder(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 17,
                    color: AppColors.textColor(context),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Generated Prompt',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textColor(context),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _goHome,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Done',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Scrollable Image + Prompt Card
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Generated Image at the top (tappable to view enlarged)
                GestureDetector(
                  onTap: _openEnlargedImage,
                  child: Container(
                    height: imageHeight,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.45),
                          AppColors.crownGold.withValues(alpha: 0.30),
                          AppColors.primary.withValues(alpha: 0.25),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.45)
                              : AppColors.primary.withValues(alpha: 0.18),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(23),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildImage(context, imageUrl),
                          Positioned(
                            right: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.open_in_full_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'View',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Attractive Generated Prompt Card below the image
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.cardBorder(context)),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.28)
                            : AppColors.cardShadow,
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Clean Prompt Card Header
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 18,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Your Prompt',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textColor(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Prompt Text with reliable Read More / Read Less (max 9 lines initially)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final textStyle = GoogleFonts.plusJakartaSans(
                            fontSize: 13.8,
                            height: 1.58,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textColor(context),
                          );

                          final tp = TextPainter(
                            text: TextSpan(
                              text: widget.prompt.promptText,
                              style: textStyle,
                            ),
                            maxLines: 9,
                            textScaler: MediaQuery.textScalerOf(context),
                            textDirection: TextDirection.ltr,
                          )..layout(maxWidth: constraints.maxWidth);

                          final hasOverflow = tp.didExceedMaxLines ||
                              widget.prompt.promptText.length > 260;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                alignment: Alignment.topLeft,
                                child: _isExpanded
                                    ? SelectableText(
                                        widget.prompt.promptText,
                                        style: textStyle,
                                      )
                                    : Text(
                                        widget.prompt.promptText,
                                        maxLines: 9,
                                        overflow: TextOverflow.ellipsis,
                                        style: textStyle,
                                      ),
                              ),
                              if (hasOverflow) ...[
                                const SizedBox(height: 12),
                                GestureDetector(
                                  onTap: () {
                                    setState(() => _isExpanded = !_isExpanded);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.subtleContainer(context),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _isExpanded
                                              ? 'Read Less'
                                              : 'Read More',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          _isExpanded
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons
                                                  .keyboard_arrow_down_rounded,
                                          size: 17,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Action Buttons: Copy Prompt, Share + Real AI Tools Row
        Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
          decoration: BoxDecoration(
            color: AppColors.scaffoldBackground(context),
            border: Border(
              top: BorderSide(color: AppColors.cardBorder(context)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _copyFullPrompt,
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: const Text('Copy Prompt'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _shareFullPrompt,
                      icon: const Icon(Icons.share_rounded, size: 17),
                      label: const Text('Share'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textColor(context),
                        side: BorderSide(color: AppColors.cardBorder(context)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Open in AI Tools',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMutedColor(context),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 64,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _AiToolChip(
                      name: 'ChatGPT',
                      assetPath: 'assets/Ai_tools/chatgpt.png',
                      onTap: () => _openAiTool(
                        'ChatGPT',
                        'https://chatgpt.com/?q=${Uri.encodeComponent(widget.prompt.promptText)}',
                      ),
                    ),
                    _AiToolChip(
                      name: 'Gemini',
                      assetPath: 'assets/Ai_tools/gemini.png',
                      onTap: () => _openAiTool(
                        'Gemini',
                        'https://gemini.google.com/app',
                      ),
                    ),
                    _AiToolChip(
                      name: 'Midjourney',
                      assetPath: 'assets/Ai_tools/midjourney.png',
                      onTap: () => _openAiTool(
                        'Midjourney',
                        'https://www.midjourney.com',
                      ),
                    ),
                    _AiToolChip(
                      name: 'Claude',
                      assetPath: 'assets/Ai_tools/claude.png',
                      onTap: () => _openAiTool(
                        'Claude',
                        'https://claude.ai/new',
                      ),
                    ),
                    _AiToolChip(
                      name: 'Ideogram',
                      assetPath: 'assets/Ai_tools/ideogram.png',
                      onTap: () => _openAiTool(
                        'Ideogram',
                        'https://ideogram.ai',
                      ),
                    ),
                    _AiToolChip(
                      name: 'Leonardo',
                      assetPath:
                          'assets/Ai_tools/leonardo-ai-logo-png_seeklogo-619354 (1).png',
                      onTap: () => _openAiTool(
                        'Leonardo AI',
                        'https://app.leonardo.ai',
                      ),
                    ),
                    _AiToolChip(
                      name: 'SeaArt',
                      assetPath: 'assets/Ai_tools/Searart.ai logo.jpg',
                      onTap: () => _openAiTool(
                        'SeaArt AI',
                        'https://www.seaart.ai',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Positioned(
      top: 10,
      left: 14,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.cardSurface(context),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.cardBorder(context)),
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 17,
            color: AppColors.textColor(context),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context, String imageUrl) {
    if (imageUrl.isEmpty) {
      return Container(
        color: AppColors.subtleContainer(context),
        child: const Icon(
          Icons.favorite_rounded,
          color: AppColors.primary,
          size: 44,
        ),
      );
    }
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        width: double.infinity,
      );
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      width: double.infinity,
      placeholder: (_, _) => const ShimmerBox(borderRadius: 18),
      errorWidget: (_, _, _) => Container(
        color: AppColors.subtleContainer(context),
        child: const Icon(
          Icons.favorite_rounded,
          color: AppColors.primary,
          size: 44,
        ),
      ),
    );
  }
}

class _AiToolChip extends StatelessWidget {
  final String name;
  final String assetPath;
  final VoidCallback onTap;

  const _AiToolChip({
    required this.name,
    required this.assetPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.cardSurface(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder(context)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
