import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:couple_anniversary_app/core/theme/app_colors.dart';

/// Full screen interactive image viewer with zoom, pan, and share functionality.
class FullScreenImageViewer extends StatefulWidget {
  final String imageUrl;
  final String title;
  final String? subtitle;
  final String? shareText;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrl,
    this.title = '',
    this.subtitle,
    this.shareText,
  });

  /// Convenient static helper to launch the full screen viewer
  static Future<void> open(
    BuildContext context, {
    required String imageUrl,
    String title = '',
    String? subtitle,
    String? shareText,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FullScreenImageViewer(
          imageUrl: imageUrl,
          title: title,
          subtitle: subtitle,
          shareText: shareText,
        ),
      ),
    );
  }

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformController = TransformationController();
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(() {
        if (_animation != null) {
          _transformController.value = _animation!.value;
        }
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _onDoubleTap(TapDownDetails details) {
    final currentMatrix = _transformController.value;
    final isZoomed = currentMatrix.getMaxScaleOnAxis() > 1.2;

    final targetMatrix = isZoomed
        ? Matrix4.identity()
        : (Matrix4.identity()
          ..translate(
            -details.localPosition.dx * 1.5,
            -details.localPosition.dy * 1.5,
          )
          ..scale(2.5));

    _animation = Matrix4Tween(
      begin: currentMatrix,
      end: targetMatrix,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward(from: 0);
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  Future<void> _shareImage() async {
    final text = widget.shareText ??
        '✨ ${widget.title.isNotEmpty ? widget.title : "Couple Anniversary Photo"}\n\nCreated with Anniversary Prompt App ❤️';
    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        text,
        subject: widget.title.isNotEmpty ? widget.title : 'Couple Anniversary Photo',
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      );
    } catch (_) {}
  }

  Widget _buildImageWidget() {
    final cleanUrl = widget.imageUrl.trim();
    if (cleanUrl.isEmpty) {
      return const Center(
        child: Icon(
          Icons.image_not_supported_rounded,
          color: Colors.white54,
          size: 72,
        ),
      );
    }

    if (cleanUrl.startsWith('assets/') || cleanUrl.startsWith('asset:')) {
      final assetPath = cleanUrl.startsWith('asset:') ? cleanUrl.substring(6) : cleanUrl;
      return Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.broken_image_rounded, color: Colors.white54, size: 72),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: cleanUrl,
      fit: BoxFit.contain,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 2.5,
        ),
      ),
      errorWidget: (context, url, error) => const Center(
        child: Icon(Icons.broken_image_rounded, color: Colors.white54, size: 72),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Interactive image viewer
          GestureDetector(
            onTap: _toggleControls,
            onDoubleTapDown: _onDoubleTap,
            child: InteractiveViewer(
              transformationController: _transformController,
              panEnabled: true,
              minScale: 0.8,
              maxScale: 5.0,
              clipBehavior: Clip.none,
              child: Center(
                child: _buildImageWidget(),
              ),
            ),
          ),

          // Top Header Overlay
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            top: _showControls ? 0 : -100,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.78),
                    Colors.black.withValues(alpha: 0.0),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Close button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.title.isNotEmpty)
                              Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                              Text(
                                widget.subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Share button
                      GestureDetector(
                        onTap: _shareImage,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.share_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom Hint Overlay
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            bottom: _showControls ? 0 : -100,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.72),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.zoom_in_rounded,
                              color: Colors.white70,
                              size: 15,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Pinch to zoom • Double tap to expand',
                              style: GoogleFonts.outfit(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small sleek pill / circular button overlay for full screen preview
class FullScreenBadge extends StatelessWidget {
  final VoidCallback onTap;
  final bool compact;

  const FullScreenBadge({
    super.key,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: compact
            ? const EdgeInsets.all(6)
            : const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24, width: 0.8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fullscreen_rounded,
              color: Colors.white,
              size: compact ? 15 : 16,
            ),
            if (!compact) ...[
              const SizedBox(width: 4),
              Text(
                'Full Screen',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
