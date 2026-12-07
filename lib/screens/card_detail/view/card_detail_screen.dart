import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/view/category_prompt_generate_screen.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/common_widgets.dart';

class CardDetailScreen extends StatefulWidget {
  final CardPromptModel card;

  const CardDetailScreen({
    super.key,
    required this.card,
  });

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  late CardPromptModel _card;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _customValues = {};
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _card = widget.card;
    _isFavorite = _card.isFavorite;

    // Initialize controllers for each placeholder
    for (final placeholder in _card.placeholders) {
      final initialVal = _card.defaultValues[placeholder] ?? placeholder;
      _customValues[placeholder] = initialVal;
      final controller = TextEditingController(text: initialVal);
      controller.addListener(() {
        setState(() {
          _customValues[placeholder] = controller.text;
        });
      });
      _controllers[placeholder] = controller;
    }

    // Add to history
    ApiService.addCardToHistory(_card);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncControllersToCustomValues() {
    for (final entry in _controllers.entries) {
      _customValues[entry.key] = entry.value.text.trim();
    }
  }

  void _copyCustomizedPrompt() {
    _syncControllersToCustomValues();
    final customizedText = _card.buildCustomizedPrompt(_customValues);
    Clipboard.setData(ClipboardData(text: customizedText));

    setState(() {
      _card.copyCount++;
    });

    ApiService.postCardCopy(_card.id);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text('Customized Card Prompt copied! 💌')),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareCustomizedPrompt() async {
    _syncControllersToCustomValues();
    final customizedText = _card.buildCustomizedPrompt(_customValues);
    final text = '💌 Customized Anniversary Card Prompt:\n\n$customizedText\n\nCreated with Anniversary Prompt App ❤️';
    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        text,
        subject: 'Anniversary Card: ${_card.title}',
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );
    } catch (_) {
      // Fallback: Copy to clipboard if system share unavailable
      _copyCustomizedPrompt();
    }
  }

  void _toggleFavorite() {
    final newFav = ApiService.toggleFavoriteCard(_card);
    setState(() {
      _isFavorite = newFav;
    });
  }

  Future<void> _pickDateForPlaceholder(String placeholder) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Color(0xFF211A1D),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ];
      final days = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday'
      ];
      final dayName = days[picked.weekday - 1];
      final formatted = '$dayName, ${picked.day} ${months[picked.month - 1]} ${picked.year}';

      final controller = _controllers[placeholder];
      if (controller != null) {
        controller.text = formatted;
        setState(() {
          _customValues[placeholder] = formatted;
        });
      }
    }
  }

  void _openFullScreenImage() {
    final imgUrl = _card.fullImageUrl.isNotEmpty
        ? _card.fullImageUrl
        : (_card.rawImageUrl ??
            (_card.categoryId == 1
                ? 'assets/images/card_wedding.webp'
                : 'assets/images/card_anniversary.webp'));
    FullScreenImageViewer.open(
      context,
      imageUrl: imgUrl,
      title: _card.title,
      subtitle: _card.categoryName.isNotEmpty ? _card.categoryName : 'Anniversary Card',
      shareText:
          '💌 Customized Card:\n\n${_card.buildCustomizedPrompt(_customValues)}\n\nCreated with Anniversary Prompt App ❤️',
    );
  }

  IconData _getPlaceholderIcon(String ph) {
    final lower = ph.toLowerCase();
    if (lower.contains('date') || lower.contains('day') || lower.contains('time')) {
      return Icons.calendar_month_rounded;
    }
    if (lower.contains('venue') ||
        lower.contains('location') ||
        lower.contains('place') ||
        lower.contains('hall') ||
        lower.contains('hotel')) {
      return Icons.location_on_rounded;
    }
    if (lower.contains('groom') ||
        lower.contains('bride') ||
        lower.contains('name') ||
        lower.contains('couple')) {
      return Icons.favorite_rounded;
    }
    return Icons.edit_note_rounded;
  }

  bool _isDateField(String ph) {
    final lower = ph.toLowerCase();
    return lower.contains('date') || lower.contains('day');
  }

  @override
  Widget build(BuildContext context) {
    _syncControllersToCustomValues();
    final customizedPrompt = _card.buildCustomizedPrompt(_customValues);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      body: Stack(
        children: [
          // Background soft romantic gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.backgroundGradient(context),
                  stops: const [0.0, 0.35, 1.0],
                ),
              ),
            ),
          ),


          // Floating rose petals
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: FloatingPetalsPainter(),
              ),
            ),
          ),

          // Main Full Screen Content
          SafeArea(
            child: Column(
              children: [
                // Full Screen Header Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      // Back / Close Button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface(context),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.cardBorder(context)),
                            boxShadow: [
                              BoxShadow(
                                color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x12F43F67),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: AppColors.textColor(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Title
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              _card.categoryName.isNotEmpty
                                  ? _card.categoryName
                                  : 'Card Details',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textColor(context),
                              ),
                            ),
                            Text(
                              'Customize Venue & Date',
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Full Screen Button
                      GestureDetector(
                        onTap: _openFullScreenImage,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface(context),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.cardBorder(context)),
                            boxShadow: [
                              BoxShadow(
                                color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x12F43F67),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.fullscreen_rounded,
                            size: 22,
                            color: AppColors.textColor(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Share Button
                      GestureDetector(
                        onTap: _shareCustomizedPrompt,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface(context),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.cardBorder(context)),
                            boxShadow: [
                              BoxShadow(
                                color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x12F43F67),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.share_rounded,
                            size: 19,
                            color: AppColors.textColor(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Favorite Button
                      GestureDetector(
                        onTap: _toggleFavorite,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface(context),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.cardBorder(context)),
                            boxShadow: [
                              BoxShadow(
                                color: isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0x12F43F67),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 21,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card Preview Image with Tap to Full Screen
                        GestureDetector(
                          onTap: _openFullScreenImage,
                          child: Stack(
                            children: [
                              Container(
                                height: 320,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x1A000000),
                                      blurRadius: 18,
                                      offset: Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: _card.fullImageUrl.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: _card.fullImageUrl,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Container(
                                            color: const Color(0xFFF9EEF1),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              Container(
                                            color: const Color(0xFFF9EEF1),
                                            child: const Icon(
                                              Icons.mail_rounded,
                                              color: AppColors.primary,
                                              size: 48,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          color: const Color(0xFFF9EEF1),
                                          child: const Icon(
                                            Icons.mail_rounded,
                                            color: AppColors.primary,
                                            size: 48,
                                          ),
                                        ),
                                ),
                              ),

                              // Full Screen Badge
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: FullScreenBadge(
                                  onTap: _openFullScreenImage,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Card Title
                        Text(
                          _card.title,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textColor(context),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Editable Placeholders Section (Venue, Date, Names)
                        if (_card.placeholders.isNotEmpty) ...[
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Customize Your Details',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textColor(context),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Edit the venue, date, and couple names below to update your prompt:',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: AppColors.textMutedColor(context),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Placeholder Fields Box
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface(context),
                              borderRadius: BorderRadius.circular(20),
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
                              children: _card.placeholders.map((ph) {
                                final controller = _controllers[ph];
                                final icon = _getPlaceholderIcon(ph);
                                final isDate = _isDateField(ph);

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            icon,
                                            size: 15,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            ph,
                                            style: GoogleFonts.outfit(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textColor(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: controller,
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textColor(context),
                                        ),
                                        decoration: InputDecoration(
                                          filled: true,
                                          fillColor: isDark ? const Color(0xFF2C1922) : const Color(0xFFFFF9FA),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                          suffixIcon: isDate
                                              ? IconButton(
                                                  icon: const Icon(
                                                    Icons.calendar_month_rounded,
                                                    color: AppColors.primary,
                                                    size: 20,
                                                  ),
                                                  onPressed: () =>
                                                      _pickDateForPlaceholder(ph),
                                                )
                                              : null,
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            borderSide: BorderSide(
                                              color: AppColors.cardBorder(context),
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            borderSide: const BorderSide(
                                              color: AppColors.primary,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Customized Prompt Box
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface(context),
                            borderRadius: BorderRadius.circular(20),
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
                                    width: 3.5,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Customized AI Prompt',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textColor(context),
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: _copyCustomizedPrompt,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.pillActiveBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.copy_rounded,
                                            size: 13,
                                            color: AppColors.primary,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Copy',
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SelectableText(
                                customizedPrompt,
                                style: GoogleFonts.outfit(
                                  fontSize: 13.5,
                                  color: AppColors.textColor(context),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Action Buttons: Generate Customized Prompt & Copy Prompt
                        RomanticPrimaryButton(
                          label: '✨ Generate Customized Prompt',
                          icon: Icons.auto_awesome_rounded,
                          isLeadingIcon: true,
                          width: double.infinity,
                          height: 52,
                          borderRadius: 16,
                          onPressed: () {
                            _syncControllersToCustomValues();
                            final latestPrompt = _card.buildCustomizedPrompt(_customValues);

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryPromptGenerateScreen(
                                  prompt: PromptModel(
                                    id: _card.id,
                                    label: _card.title,
                                    promptText: latestPrompt,
                                    rawImageUrl: _card.fullImageUrl.isNotEmpty
                                        ? _card.fullImageUrl
                                        : _card.rawImageUrl,
                                    likes: _card.likesCount,
                                    copyCount: _card.copyCount,
                                    categories: [_card.categoryName],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _copyCustomizedPrompt,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary, width: 1.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              backgroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.copy_rounded, color: AppColors.primary, size: 18),
                            label: const Text(
                              'Copy Customized Prompt',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
