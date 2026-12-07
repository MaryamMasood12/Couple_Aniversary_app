import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:couple_anniversary_app/core/models/card_prompt_model.dart';
import 'package:couple_anniversary_app/core/models/prompt_model.dart';
import 'package:couple_anniversary_app/core/services/api_service.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';
import 'package:couple_anniversary_app/core/widgets/shimmer_loading.dart';
import 'package:couple_anniversary_app/screens/prompt_generation/view/category_prompt_generate_screen.dart';
import 'package:couple_anniversary_app/screens/view_all/view/simple_image_view_screen.dart';

class _TemplateSectionData {
  final String title;
  final String bannerTitle;
  final String subtitle;
  final String imageAsset;
  final String? networkImageUrl;
  final List<CardPromptModel> cards;

  const _TemplateSectionData({
    required this.title,
    required this.bannerTitle,
    required this.subtitle,
    required this.imageAsset,
    this.networkImageUrl,
    required this.cards,
  });
}

class AnniversaryTemplatesScreen extends StatefulWidget {
  final int initialTabIndex;
  final VoidCallback? onBack;
  final VoidCallback? onFavorites;

  const AnniversaryTemplatesScreen({
    super.key,
    this.initialTabIndex = 0,
    this.onBack,
    this.onFavorites,
  });

  @override
  State<AnniversaryTemplatesScreen> createState() =>
      _AnniversaryTemplatesScreenState();
}

class _AnniversaryTemplatesScreenState
    extends State<AnniversaryTemplatesScreen> {
  bool _showSearchBar = false;
  int _activeSectionIndex = 0;
  final PageController _sectionPageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<CardPromptModel> _annivCards = [];
  bool _annivLoading = true;

  final List<CardPromptModel> _weddingCards = [];
  bool _weddingLoading = true;

  @override
  void initState() {
    super.initState();

    final cachedAnniv = ApiService.getCachedCards(3);
    if (cachedAnniv != null && cachedAnniv.isNotEmpty) {
      _annivCards.addAll(cachedAnniv);
      _annivLoading = false;
    } else {
      _fetchAnniversaryCards();
    }

    final cachedWedding = ApiService.getCachedCards(1);
    if (cachedWedding != null && cachedWedding.isNotEmpty) {
      _weddingCards.addAll(cachedWedding);
      _weddingLoading = false;
    } else {
      _fetchWeddingCards();
    }
  }

  @override
  void dispose() {
    _sectionPageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAnniversaryCards() async {
    setState(() => _annivLoading = true);
    final items = await ApiService.fetchCardPrompts(
      categoryId: 3,
      page: 1,
      limit: 60,
    );
    if (mounted) {
      setState(() {
        _annivCards
          ..clear()
          ..addAll(items.isNotEmpty
              ? items
              : ApiService.getCuratedCardPrompts(categoryId: 3));
        _annivLoading = false;
      });
    }
  }

  Future<void> _fetchWeddingCards() async {
    setState(() => _weddingLoading = true);
    final items = await ApiService.fetchCardPrompts(
      categoryId: 1,
      page: 1,
      limit: 60,
    );
    if (mounted) {
      setState(() {
        _weddingCards
          ..clear()
          ..addAll(items.isNotEmpty
              ? items
              : ApiService.getCuratedCardPrompts(categoryId: 1));
        _weddingLoading = false;
      });
    }
  }

  List<CardPromptModel> _applySearch(List<CardPromptModel> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list
        .where((c) =>
            c.title.toLowerCase().contains(q) ||
            c.promptTemplate.toLowerCase().contains(q))
        .toList();
  }

  List<_TemplateSectionData> _buildSections() {
    final anniv = _applySearch(_annivCards);
    final wedding = _applySearch(_weddingCards);
    final bridal = _applySearch(ApiService.getCachedCards(4) ?? []);
    final birthday = _applySearch(ApiService.getCachedCards(2) ?? []);
    final party = _applySearch(ApiService.getCachedCards(5) ?? []);
    final christmas = _applySearch(ApiService.getCachedCards(6) ?? []);

    final milestones = anniv.where((c) {
      final t = '${c.title} ${c.promptTemplate}'.toLowerCase();
      return t.contains('milestone') ||
          t.contains('year') ||
          t.contains('jubilee') ||
          t.contains('25th') ||
          t.contains('50th') ||
          t.contains('forever');
    }).toList();

    final romantic = anniv.where((c) {
      final t = '${c.title} ${c.promptTemplate}'.toLowerCase();
      return t.contains('romantic') ||
          t.contains('love') ||
          t.contains('rose') ||
          t.contains('heart') ||
          t.contains('together');
    }).toList();

    final elegant = anniv.where((c) {
      final t = '${c.title} ${c.promptTemplate}'.toLowerCase();
      return t.contains('elegant') ||
          t.contains('gold') ||
          t.contains('silver') ||
          t.contains('classic') ||
          t.contains('floral') ||
          t.contains('luxury');
    }).toList();

    final sections = <_TemplateSectionData>[
      _TemplateSectionData(
        title: 'Anniversary Invitations',
        bannerTitle: 'ANNIVERSARY\nEVENT',
        subtitle: 'Invitation • Milestone • Dinner',
        imageAsset: 'assets/images/card_anniversary.webp',
        cards: anniv,
      ),
      _TemplateSectionData(
        title: 'Wedding Invitations',
        bannerTitle: 'WEDDING\nEVENT',
        subtitle: 'Invitation • Engagement • Reception',
        imageAsset: 'assets/images/card_wedding.webp',
        cards: wedding,
      ),
      if (milestones.isNotEmpty)
        _TemplateSectionData(
          title: 'Milestones & Jubilees',
          bannerTitle: 'MILESTONES &\nJUBILEES',
          subtitle: '1st • 25th • 50th Golden Years',
          imageAsset: 'assets/images/sunset_vibes.webp',
          cards: milestones,
        ),
      if (romantic.isNotEmpty)
        _TemplateSectionData(
          title: 'Romantic Florals',
          bannerTitle: 'ROMANTIC\nFLORALS',
          subtitle: 'Roses • Love Letters • Keepsake',
          imageAsset: 'assets/images/dreamy_romance_hearts.webp',
          cards: romantic,
        ),
      if (elegant.isNotEmpty)
        _TemplateSectionData(
          title: 'Elegant & Gold',
          bannerTitle: 'ELEGANT\nGOLD',
          subtitle: 'Luxury Foil • Classic Typography',
          imageAsset: 'assets/images/lake_sunset.webp',
          cards: elegant,
        ),
      if (bridal.isNotEmpty)
        _TemplateSectionData(
          title: 'Bridal Shower',
          bannerTitle: 'BRIDAL\nSHOWER',
          subtitle: 'Brunch • Floral • Celebration',
          imageAsset: 'assets/images/card_wedding.webp',
          networkImageUrl: bridal.first.fullImageUrl,
          cards: bridal,
        ),
      if (birthday.isNotEmpty)
        _TemplateSectionData(
          title: 'Birthday Celebrations',
          bannerTitle: 'BIRTHDAY\nCELEBRATION',
          subtitle: 'Party • Milestones • Wishes',
          imageAsset: 'assets/images/card_anniversary.webp',
          networkImageUrl: birthday.first.fullImageUrl,
          cards: birthday,
        ),
      if (party.isNotEmpty)
        _TemplateSectionData(
          title: 'Party & Events',
          bannerTitle: 'PARTY &\nEVENTS',
          subtitle: 'Invites • Gatherings • Themes',
          imageAsset: 'assets/images/sunset_vibes.webp',
          networkImageUrl: party.first.fullImageUrl,
          cards: party,
        ),
      if (christmas.isNotEmpty)
        _TemplateSectionData(
          title: 'Holiday Celebrations',
          bannerTitle: 'HOLIDAY\nGALA',
          subtitle: 'Festive • Winter • Celebration',
          imageAsset: 'assets/images/winter_couple.webp',
          networkImageUrl: christmas.first.fullImageUrl,
          cards: christmas,
        ),
    ];

    return sections;
  }

  void _openCardDetail(CardPromptModel card) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPromptGenerateScreen(
          isTemplate: true,
          prompt: PromptModel(
            id: card.id,
            label: card.title,
            promptText: card.buildCustomizedPrompt(card.defaultValues),
            rawImageUrl:
                card.fullImageUrl.isNotEmpty ? card.fullImageUrl : card.rawImageUrl,
            likes: card.likesCount,
            copyCount: card.copyCount,
            categories: [card.categoryName],
          ),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openViewAll(String title, List<CardPromptModel> cards) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _AllTemplatesGridScreen(
          title: title,
          cards: cards,
          onCardTap: _openCardDetail,
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _annivLoading && _weddingLoading;
    final sections = _buildSections();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      body: SafeArea(
        child: Column(
          children: [
            // Clean Header with Search Icon Toggle
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack ?? () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface(context),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.cardBorder(context)),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 17,
                        color: AppColors.textColor(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Templates',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textColor(context),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showSearchBar = !_showSearchBar;
                        if (!_showSearchBar) {
                          _searchController.clear();
                          _searchQuery = '';
                        }
                      });
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _showSearchBar
                            ? AppColors.primary
                            : AppColors.cardSurface(context),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _showSearchBar
                              ? AppColors.primary
                              : AppColors.cardBorder(context),
                        ),
                      ),
                      child: Icon(
                        _showSearchBar
                            ? Icons.close_rounded
                            : Icons.search_rounded,
                        size: 20,
                        color: _showSearchBar
                            ? Colors.white
                            : AppColors.textColor(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Expandable Search Bar (shown only when Search icon is tapped)
            if (_showSearchBar)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.inputBackground(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.cardBorder(context)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (val) =>
                        setState(() => _searchQuery = val.trim()),
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textColor(context),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search invitations & templates...',
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textMutedColor(context),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.textMutedColor(context),
                        size: 20,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.textMutedColor(context),
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),

            // Single Screen Layout: Horizontal Category Card Swipe + Synced Templates Row
            Expanded(
              child: isLoading
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ShimmerBox(
                            width: double.infinity,
                            height: 320,
                            borderRadius: 22,
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            height: 210,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: 4,
                              itemBuilder: (_, _) => const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: ShimmerBox(
                                  width: 136,
                                  height: 210,
                                  borderRadius: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Builder(
                      builder: (context) {
                        final safeIndex = _activeSectionIndex < sections.length
                            ? _activeSectionIndex
                            : 0;
                        final activeSection = sections[safeIndex];

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),

                            // Horizontal Swipeable Category Banner Cards (fills remaining upper height)
                            Expanded(
                              child: PageView.builder(
                                controller: _sectionPageController,
                                physics: const BouncingScrollPhysics(),
                                itemCount: sections.length,
                                onPageChanged: (index) {
                                  setState(() => _activeSectionIndex = index);
                                },
                                itemBuilder: (context, index) {
                                  final sec = sections[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: _CategoryBannerCard(
                                      title: sec.bannerTitle,
                                      subtitle: sec.subtitle,
                                      imageAsset: sec.imageAsset,
                                      networkImageUrl: sec.networkImageUrl,
                                      onExplore: () => _openViewAll(
                                        sec.title,
                                        sec.cards,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Pill Dots Indicator
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(sections.length, (index) {
                                final active = index == safeIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: active ? 22 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.primary
                                        : AppColors.primary
                                            .withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 18),

                            // Active Section Title & View all >
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    activeSection.title,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textColor(context),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _openViewAll(
                                      activeSection.title,
                                      activeSection.cards,
                                    ),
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
                            ),
                            const SizedBox(height: 12),

                            // Synced Templates Horizontal Row (compact 3+ cards visible like reference)
                            SizedBox(
                              height: 175,
                              child: activeSection.cards.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No templates found',
                                        style: TextStyle(
                                          color: AppColors.textMutedColor(
                                              context),
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      itemCount: activeSection.cards.length,
                                      itemBuilder: (context, cardIndex) {
                                        final card =
                                            activeSection.cards[cardIndex];
                                        final isFav = ApiService.favoriteCardIds
                                            .contains(card.id);
                                        return GestureDetector(
                                          onTap: () => _openCardDetail(card),
                                          child: Container(
                                            width: 112,
                                            margin: const EdgeInsets.only(
                                                right: 8),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: AppColors.cardBorder(
                                                    context),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.06),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  card.fullImageUrl.isNotEmpty
                                                      ? CachedNetworkImage(
                                                          imageUrl:
                                                              card.fullImageUrl,
                                                          fit: BoxFit.cover,
                                                          placeholder: (_, _) =>
                                                              const ShimmerBox(
                                                            borderRadius: 10,
                                                          ),
                                                          errorWidget:
                                                              (_, _, _) =>
                                                                  Container(
                                                            color: AppColors
                                                                .subtleContainer(
                                                                    context),
                                                            child: const Icon(
                                                              Icons
                                                                  .favorite_rounded,
                                                              color: AppColors
                                                                  .primary,
                                                            ),
                                                          ),
                                                        )
                                                      : Container(
                                                          color: AppColors
                                                              .subtleContainer(
                                                                  context),
                                                        ),
                                                  Positioned(
                                                    top: 6,
                                                    right: 6,
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          ApiService
                                                              .toggleFavoriteCard(
                                                                  card);
                                                        });
                                                      },
                                                      child: Container(
                                                        width: 28,
                                                        height: 28,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.black
                                                              .withValues(
                                                                  alpha: 0.45),
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                        child: Icon(
                                                          isFav
                                                              ? Icons
                                                                  .favorite_rounded
                                                              : Icons
                                                                  .favorite_border_rounded,
                                                          color: isFav
                                                              ? AppColors
                                                                  .primary
                                                              : Colors.white,
                                                          size: 15,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final String? networkImageUrl;
  final VoidCallback onExplore;

  const _CategoryBannerCard({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    this.networkImageUrl,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onExplore,
      child: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.22),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              (networkImageUrl != null && networkImageUrl!.isNotEmpty)
                  ? CachedNetworkImage(
                      imageUrl: networkImageUrl!,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorWidget: (_, _, _) => Image.asset(
                        imageAsset,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    )
                  : Image.asset(
                      imageAsset,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      Colors.black.withValues(alpha: 0.58),
                      Colors.black.withValues(alpha: 0.82),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        height: 1.08,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.88),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: onExplore,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF211A1D),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        textStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Explore'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllTemplatesGridScreen extends StatefulWidget {
  final String title;
  final List<CardPromptModel> cards;
  final ValueChanged<CardPromptModel> onCardTap;

  const _AllTemplatesGridScreen({
    required this.title,
    required this.cards,
    required this.onCardTap,
  });

  @override
  State<_AllTemplatesGridScreen> createState() =>
      _AllTemplatesGridScreenState();
}

class _AllTemplatesGridScreenState extends State<_AllTemplatesGridScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.title,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textColor(context),
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: AppColors.textColor(context),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: widget.cards.isEmpty
          ? Center(
              child: Text(
                'No templates available.',
                style: TextStyle(
                  color: AppColors.textMutedColor(context),
                  fontSize: 14,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 32),
              physics: const BouncingScrollPhysics(),
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    _buildBentoMosaic(constraints.maxWidth),
              ),
            ),
    );
  }

  Widget _buildBentoMosaic(double maxWidth) {
    const double gap = 8.0;
    final double unit = (maxWidth - gap * 2) / 3;
    final double unitHeight = unit * 1.32;
    final double largeWidth = unit * 2 + gap;
    final double largeHeight = unitHeight * 2 + gap;

    final List<Widget> rows = [];
    int i = 0;
    int blockIndex = 0;

    while (i < widget.cards.length) {
      final int pattern = blockIndex % 4;

      if ((pattern == 0 || pattern == 2) && i + 2 < widget.cards.length) {
        final c0 = widget.cards[i];
        final c1 = widget.cards[i + 1];
        final c2 = widget.cards[i + 2];

        final largeTile = _MosaicTemplateTile(
          card: c0,
          width: largeWidth,
          height: largeHeight,
          isLarge: true,
          onView: () => _openViewImage(c0),
          onFavorite: () => _toggleFavorite(c0),
          onGeneratePrompt: () => widget.onCardTap(c0),
        );

        final stackedColumn = Column(
          children: [
            _MosaicTemplateTile(
              card: c1,
              width: unit,
              height: unitHeight,
              isLarge: false,
              onView: () => _openViewImage(c1),
              onFavorite: () => _toggleFavorite(c1),
              onGeneratePrompt: () => widget.onCardTap(c1),
            ),
            const SizedBox(height: gap),
            _MosaicTemplateTile(
              card: c2,
              width: unit,
              height: unitHeight,
              isLarge: false,
              onView: () => _openViewImage(c2),
              onFavorite: () => _toggleFavorite(c2),
              onGeneratePrompt: () => widget.onCardTap(c2),
            ),
          ],
        );

        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: pattern == 0
                ? [largeTile, const SizedBox(width: gap), stackedColumn]
                : [stackedColumn, const SizedBox(width: gap), largeTile],
          ),
        );
        i += 3;
      } else {
        final int count =
            (widget.cards.length - i) >= 3 ? 3 : (widget.cards.length - i);
        final List<Widget> rowChildren = [];
        for (int c = 0; c < count; c++) {
          final card = widget.cards[i + c];
          rowChildren.add(
            _MosaicTemplateTile(
              card: card,
              width: unit,
              height: unitHeight,
              isLarge: false,
              onView: () => _openViewImage(card),
              onFavorite: () => _toggleFavorite(card),
              onGeneratePrompt: () => widget.onCardTap(card),
            ),
          );
          if (c < count - 1) rowChildren.add(const SizedBox(width: gap));
        }
        rows.add(Row(children: rowChildren));
        i += count;
      }

      if (i < widget.cards.length) {
        rows.add(const SizedBox(height: gap));
      }
      blockIndex++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }

  void _toggleFavorite(CardPromptModel card) {
    setState(() {
      ApiService.toggleFavoriteCard(card);
    });
  }

  void _openViewImage(CardPromptModel card) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimpleImageViewScreen(imageUrl: card.fullImageUrl),
      ),
    );
  }
}

class _MosaicTemplateTile extends StatelessWidget {
  final CardPromptModel card;
  final double width;
  final double height;
  final bool isLarge;
  final VoidCallback onView;
  final VoidCallback onFavorite;
  final VoidCallback onGeneratePrompt;

  const _MosaicTemplateTile({
    required this.card,
    required this.width,
    required this.height,
    required this.isLarge,
    required this.onView,
    required this.onFavorite,
    required this.onGeneratePrompt,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFav = ApiService.favoriteCardIds.contains(card.id);
    final double inset = isLarge ? 10 : 6;
    final double favSize = isLarge ? 34 : 28;
    final double favIconSize = isLarge ? 18 : 14;

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: onGeneratePrompt,
              child: card.fullImageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: card.fullImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          const ShimmerBox(borderRadius: 14),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.subtleContainer(context),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.subtleContainer(context),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.60),
                    ],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: inset,
              right: inset,
              child: GestureDetector(
                onTap: onFavorite,
                child: Container(
                  width: favSize,
                  height: favSize,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isFav ? AppColors.primary : Colors.white,
                    size: favIconSize,
                  ),
                ),
              ),
            ),
            Positioned(
              left: isLarge ? 10 : 6,
              right: isLarge ? 10 : 6,
              bottom: isLarge ? 10 : 6,
              child: isLarge
                  ? Row(
                      children: [
                        GestureDetector(
                          onTap: onView,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.48),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.30),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.visibility_outlined,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'View',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: onGeneratePrompt,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Generate Prompt',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: onView,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.48),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            child: const Icon(
                              Icons.visibility_outlined,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: onGeneratePrompt,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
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
}
