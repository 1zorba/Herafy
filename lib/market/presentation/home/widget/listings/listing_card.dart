import 'dart:ui';

import 'package:chatApp/market/presentation/home/screens/listings/comments/listing_comments_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/market/data/models/markets/market_listing_model.dart';

class ListingCard extends StatefulWidget {
  final MarketListing listing;
  final VoidCallback? onTap;

  final int likeCount;
  final int commentCount;
  final int viewCount;

  final bool isLiked;
  final bool isSaved;
  final bool isGridView;

  final ValueChanged<bool>? onLikeChanged;
  final ValueChanged<bool>? onSaveChanged;

  final VoidCallback? onComments;
  final VoidCallback? onViews;

  const ListingCard({
    super.key,
    required this.listing,
    this.onTap,
    this.likeCount = 0,
    this.commentCount = 0,
    this.viewCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isGridView = false,
    this.onLikeChanged,
    this.onSaveChanged,
    this.onComments,
    this.onViews,
  });

  @override
  State<ListingCard> createState() => _ListingCardState();
}

class _ListingCardState extends State<ListingCard>
    with TickerProviderStateMixin {
  bool _isExpanded = false;

  late bool _liked;
  late int _likes;
  late bool _saved;

  late AnimationController _heartAnimController;
  late Animation<double> _heartScaleAnim;

  late AnimationController _saveAnimController;
  late Animation<double> _saveScaleAnim;

  @override
  void initState() {
    super.initState();

    _liked = widget.isLiked;
    _likes = widget.likeCount;
    _saved = widget.isSaved;

    _heartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _heartScaleAnim =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.45), weight: 40),
          TweenSequenceItem(tween: Tween(begin: 1.45, end: 0.9), weight: 35),
          TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 25),
        ]).animate(
          CurvedAnimation(
            parent: _heartAnimController,
            curve: Curves.easeOutBack,
          ),
        );

    _saveAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _saveScaleAnim =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
          TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
        ]).animate(
          CurvedAnimation(parent: _saveAnimController, curve: Curves.easeInOut),
        );
  }

  @override
  void didUpdateWidget(covariant ListingCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isLiked != widget.isLiked) {
      _liked = widget.isLiked;
    }

    if (oldWidget.likeCount != widget.likeCount) {
      _likes = widget.likeCount;
    }

    if (oldWidget.isSaved != widget.isSaved) {
      _saved = widget.isSaved;
    }
  }

  @override
  void dispose() {
    _heartAnimController.dispose();
    _saveAnimController.dispose();
    super.dispose();
  }

  // ============================================================
  // LIKE
  // ============================================================

  void _handleLikeToggle() {
    HapticFeedback.lightImpact();

    setState(() {
      _liked = !_liked;
      _likes = _liked ? _likes + 1 : (_likes > 0 ? _likes - 1 : 0);
    });

    _heartAnimController.forward(from: 0.0);
    widget.onLikeChanged?.call(_liked);
  }

  // ============================================================
  // SAVE
  // ============================================================

  void _handleSaveToggle() {
    HapticFeedback.selectionClick();

    setState(() {
      _saved = !_saved;
    });

    _saveAnimController.forward(from: 0.0);
    widget.onSaveChanged?.call(_saved);
  }

  // ============================================================
  // EXPAND IMAGE
  // ============================================================

  void _toggleExpandImage() {
    HapticFeedback.mediumImpact();

    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  // ============================================================
  // IMAGE URL
  // ============================================================

  String? _resolveImageUrl(String? path) {
    final value = path?.trim();

    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final base = MarketApi.serverUrl.replaceFirst(RegExp(r'/$'), '');

    if (value.startsWith('/')) {
      return '$base$value';
    }

    if (value.startsWith('storage/')) {
      return '$base/$value';
    }

    return '$base/storage/$value';
  }

  // ============================================================
  // PUBLISHED TIME
  // ============================================================

  String _formatTimeAgo(DateTime? createdAt) {
    if (createdAt == null) {
      return '';
    }

    final now = DateTime.now();
    final publishedAt = createdAt.toLocal();

    if (publishedAt.isAfter(now)) {
      return 'الآن';
    }

    final difference = now.difference(publishedAt);

    if (difference.inSeconds < 60) {
      return 'الآن';
    }

    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;

      if (minutes == 1) return 'منذ دقيقة';
      if (minutes == 2) return 'منذ دقيقتين';
      if (minutes < 11) return 'منذ $minutes دقائق';

      return 'منذ $minutes دقيقة';
    }

    if (difference.inHours < 24) {
      final hours = difference.inHours;

      if (hours == 1) return 'منذ ساعة';
      if (hours == 2) return 'منذ ساعتين';
      if (hours < 11) return 'منذ $hours ساعات';

      return 'منذ $hours ساعة';
    }

    if (difference.inDays == 1) {
      return 'منذ يوم';
    }

    if (difference.inDays == 2) {
      return 'منذ يومين';
    }

    if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    }

    if (difference.inDays < 30) {
      final weeks = difference.inDays ~/ 7;

      if (weeks == 1) return 'منذ أسبوع';
      if (weeks == 2) return 'منذ أسبوعين';

      return 'منذ $weeks أسابيع';
    }

    if (difference.inDays < 365) {
      final months = difference.inDays ~/ 30;

      if (months == 1) return 'منذ شهر';
      if (months == 2) return 'منذ شهرين';
      if (months < 11) return 'منذ $months أشهر';

      return 'منذ $months شهرًا';
    }

    final years = difference.inDays ~/ 365;

    if (years == 1) return 'منذ سنة';
    if (years == 2) return 'منذ سنتين';

    return 'منذ $years سنوات';
  }

  Widget _buildPublishedTime() {
    final publishedTime = _formatTimeAgo(widget.listing.createdAt);

    if (publishedTime.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Iconsax.clock, size: 13, color: Color(0xFF94A3B8)),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            publishedTime,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // OPEN COMMENTS
  // ============================================================

  Future<void> _openComments() async {
    HapticFeedback.lightImpact();

    if (widget.onComments != null) {
      widget.onComments!.call();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (!mounted) return;

    if (token == null || token.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Iconsax.lock_1, color: Colors.white, size: 19),
              SizedBox(width: 10),
              Expanded(child: Text('يجب تسجيل الدخول أولاً لإضافة تعليق')),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1E293B),
          margin: const EdgeInsets.all(14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );

      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(.72),
      enableDrag: true,
      builder: (_) {
        return ListingCommentsBottomSheet(
          listingId: widget.listing.id,
          listingTitle: widget.listing.title,
          baseUrl: MarketApi.serverUrl,
          token: token,
        );
      },
    );
  }

  // ============================================================
  // FULL SCREEN IMAGE
  // ============================================================

  void _openFullScreenViewer(String imageUrl) {
    HapticFeedback.heavyImpact();

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withOpacity(0.92),
        pageBuilder: (context, _, __) {
          return _FullScreenImageViewer(imageUrl: imageUrl);
        },
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final imgUrl = _resolveImageUrl(widget.listing.mainImage?.path);

    if (widget.isGridView) {
      return _buildGridCard(imgUrl);
    }

    return _buildListTile(imgUrl);
  }

  // ============================================================
  // LIST CARD
  // ============================================================

  Widget _buildListTile(String? imgUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(22),
            splashColor: const Color(0xFF38BDF8).withOpacity(0.12),
            highlightColor: const Color(0xFF38BDF8).withOpacity(0.04),
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _isExpanded
                      ? const Color(0xFF38BDF8).withOpacity(0.35)
                      : Colors.white.withOpacity(0.09),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.32),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isExpanded)
                    _buildExpandedBanner(imgUrl)
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildThumbnail(imgUrl),
                        const SizedBox(width: 13),
                        Expanded(child: _buildDetailsColumn()),
                      ],
                    ),

                  if (_isExpanded) ...[
                    const SizedBox(height: 12),
                    _buildDetailsColumn(),
                  ],

                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.09),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  _buildActionBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // THUMBNAIL
  // ============================================================

  Widget _buildThumbnail(String? imgUrl) {
    return GestureDetector(
      onDoubleTap: () {
        if (imgUrl != null && imgUrl.isNotEmpty) {
          _openFullScreenViewer(imgUrl);
        }
      },
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.09)),
            ),
            clipBehavior: Clip.antiAlias,
            child: imgUrl != null && imgUrl.isNotEmpty
                ? Image.network(
                    imgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder(),
                  )
                : _buildPlaceholder(),
          ),
          if (imgUrl != null && imgUrl.isNotEmpty)
            Positioned(
              bottom: 4,
              left: 4,
              child: _glassActionBubble(
                icon: Iconsax.maximize_4,
                color: const Color(0xFF38BDF8),
                onTap: _toggleExpandImage,
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // EXPANDED BANNER
  // ============================================================

  Widget _buildExpandedBanner(String? imgUrl) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      height: 210,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imgUrl != null && imgUrl.isNotEmpty)
            GestureDetector(
              onTap: () => _openFullScreenViewer(imgUrl),
              child: Image.network(
                imgUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              ),
            )
          else
            _buildPlaceholder(),

          Positioned(
            top: 8,
            left: 8,
            child: _glassActionBubble(
              icon: Iconsax.minus,
              color: Colors.white,
              onTap: _toggleExpandImage,
            ),
          ),

          if (imgUrl != null && imgUrl.isNotEmpty)
            Positioned(
              top: 8,
              right: 8,
              child: _glassActionBubble(
                icon: Iconsax.scan,
                color: const Color(0xFF38BDF8),
                onTap: () => _openFullScreenViewer(imgUrl),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // DETAILS
  // ============================================================

  Widget _buildDetailsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                widget.listing.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Text(
                widget.listing.conditionText.isNotEmpty
                    ? widget.listing.conditionText
                    : 'مستعمل',
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        Row(
          children: [
            const Icon(Iconsax.location, size: 13, color: Color(0xFF94A3B8)),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                widget.listing.city ?? 'الموقع غير محدد',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        _buildPublishedTime(),

        const SizedBox(height: 6),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                widget.listing.priceText.isNotEmpty
                    ? widget.listing.priceText
                    : 'على السوم',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF38BDF8),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (widget.viewCount > 0)
              InkWell(
                onTap: widget.onViews,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Iconsax.eye,
                        size: 13,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.viewCount}',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // ACTION BAR: LIKE + COMMENTS + SAVE
  // ============================================================

  Widget _buildActionBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // LIKE
        ScaleTransition(
          scale: _heartScaleAnim,
          child: _interactiveDockButton(
            icon: _liked ? Iconsax.heart : Iconsax.heart_copy,
            label: '$_likes',
            color: const Color(0xFFF43F5E),
            isActive: _liked,
            onTap: _handleLikeToggle,
          ),
        ),

        // COMMENTS
        _interactiveDockButton(
          icon: Iconsax.message,
          label: '${widget.commentCount}',
          color: const Color(0xFF38BDF8),
          isActive: widget.commentCount > 0,
          onTap: _openComments,
        ),

        // SAVE
        ScaleTransition(
          scale: _saveScaleAnim,
          child: _interactiveDockButton(
            icon: _saved ? Iconsax.archive_1 : Iconsax.archive_add,
            label: _saved ? 'محفوظ' : 'حفظ',
            color: const Color(0xFFFBBF24),
            isActive: _saved,
            onTap: _handleSaveToggle,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // INTERACTIVE BUTTON
  // ============================================================

  Widget _interactiveDockButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? color.withOpacity(0.35) : Colors.transparent,
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16.5,
              color: isActive ? color : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? color : const Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // GLASS ACTION BUBBLE
  // ============================================================

  Widget _glassActionBubble({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(5.5),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: color.withOpacity(0.35)),
              ),
              child: Icon(icon, color: color, size: 14),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // GRID CARD
  // ============================================================

  Widget _buildGridCard(String? imgUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // IMAGE
                  Expanded(
                    flex: 56,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imgUrl != null && imgUrl.isNotEmpty)
                          GestureDetector(
                            onTap: () => _openFullScreenViewer(imgUrl),
                            child: Image.network(
                              imgUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _buildPlaceholder(),
                            ),
                          )
                        else
                          _buildPlaceholder(),

                        if (imgUrl != null && imgUrl.isNotEmpty)
                          Positioned(
                            bottom: 6,
                            left: 6,
                            child: _glassActionBubble(
                              icon: Iconsax.maximize_4,
                              color: const Color(0xFF38BDF8),
                              onTap: () => _openFullScreenViewer(imgUrl),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // DETAILS
                  Expanded(
                    flex: 44,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.listing.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          Text(
                            widget.listing.priceText.isNotEmpty
                                ? widget.listing.priceText
                                : 'على السوم',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          // PUBLISHED TIME
                          _buildPublishedTime(),

                          // GRID ACTIONS
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // LIKE
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _handleLikeToggle,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ScaleTransition(
                                        scale: _heartScaleAnim,
                                        child: Icon(
                                          _liked
                                              ? Iconsax.heart
                                              : Iconsax.heart_copy,
                                          size: 16,
                                          color: _liked
                                              ? const Color(0xFFF43F5E)
                                              : const Color(0xFF94A3B8),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$_likes',
                                        style: TextStyle(
                                          color: _liked
                                              ? const Color(0xFFF43F5E)
                                              : const Color(0xFF94A3B8),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // COMMENTS
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _openComments,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Iconsax.message,
                                        size: 16,
                                        color: widget.commentCount > 0
                                            ? const Color(0xFF38BDF8)
                                            : const Color(0xFF94A3B8),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${widget.commentCount}',
                                        style: TextStyle(
                                          color: widget.commentCount > 0
                                              ? const Color(0xFF38BDF8)
                                              : const Color(0xFF94A3B8),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // SAVE
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _handleSaveToggle,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: ScaleTransition(
                                    scale: _saveScaleAnim,
                                    child: Icon(
                                      _saved
                                          ? Iconsax.archive_1
                                          : Iconsax.archive_add,
                                      size: 16,
                                      color: _saved
                                          ? const Color(0xFFFBBF24)
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }

  // ============================================================
  // PLACEHOLDER
  // ============================================================

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.white.withOpacity(0.02),
      child: const Center(
        child: Icon(Iconsax.image, color: Color(0xFF64748B), size: 26),
      ),
    );
  }
}

// ============================================================
// FULL SCREEN IMAGE VIEWER
// ============================================================

class _FullScreenImageViewer extends StatelessWidget {
  final String imageUrl;

  const _FullScreenImageViewer({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(color: Colors.black.withOpacity(0.75)),
          ),

          Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.5,
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Iconsax.image,
                    color: Colors.white54,
                    size: 64,
                  );
                },
              ),
            ),
          ),

          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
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
