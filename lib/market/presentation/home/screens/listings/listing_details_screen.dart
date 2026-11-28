import 'dart:ui';

import 'package:animations/animations.dart';
import 'package:chatApp/market/constance/colors.dart';
import 'package:chatApp/services/screen/Home/constance/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/market/Logic/cubit/Favorite/listing_favorite_cubit.dart';
import 'package:chatApp/market/Logic/cubit/Favorite/listing_favorite_state.dart';
import 'package:chatApp/market/Logic/cubit/clients/customer_request_cubit.dart';
import 'package:chatApp/market/Logic/cubit/listing/listing_cubit.dart';
import 'package:chatApp/market/Logic/cubit/listing/listing_state.dart';
import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/market/data/models/listing/listing_image.dart';
import 'package:chatApp/market/data/models/markets/market_listing_model.dart';
import 'package:chatApp/market/data/repositories/Favorite/listing_favorite_repository.dart';
import 'package:chatApp/market/data/repositories/clients/customer_request_repository.dart';
import 'package:chatApp/market/data/repositories/listing_repository.dart';
import 'package:chatApp/market/data/web/clients/Favorite/listing_favorite_web_service.dart';
import 'package:chatApp/market/data/web/clients/ustomer_request_web_service.dart';
import 'package:chatApp/market/data/web/listings/listing_web_service.dart';
import 'package:chatApp/market/helpers/auth_token_helper.dart';
import 'package:chatApp/market/presentation/clients/customer_requests/customer_requests_screen.dart';
import 'package:chatApp/market/presentation/home/widget/admin/ErrorView.dart';
import 'package:chatApp/market/presentation/home/widget/listings/ImageGallery.dart';
import 'package:chatApp/market/presentation/home/widget/listings/LocationDetailedSection.dart';
import 'package:chatApp/market/presentation/home/widget/listings/OwnerCompleteSection.dart';
import 'package:chatApp/services/widgets/ipFun.dart';

class ListingDetailsScreen extends StatelessWidget {
  final int listingId;

  const ListingDetailsScreen({super.key, required this.listingId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ListingCubit(
        repository: ListingRepository(webService: ListingWebService()),
      )..loadListingDetails(listingId),
      child: const _ListingDetailsView(),
    );
  }
}

class _ListingDetailsView extends StatelessWidget {
  const _ListingDetailsView();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        body: BlocBuilder<ListingCubit, ListingState>(
          builder: (context, state) {
            if (state is ListingDetailsLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: cyanAccent,
                  strokeWidth: 2.2,
                ),
              );
            }
            if (state is ListingDetailsError) {
              return ErrorView(
                message: state.message,
                onRetry: () {
                  final arg = ModalRoute.of(context)?.settings.arguments;
                  context.read<ListingCubit>().loadListingDetails(
                    arg is int ? arg : 0,
                  );
                },
              );
            }
            if (state is ListingDetailsLoaded) {
              return _UltraFrostedContent(listing: state.listing);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _UltraFrostedContent extends StatefulWidget {
  final MarketListing listing;

  const _UltraFrostedContent({required this.listing});

  @override
  State<_UltraFrostedContent> createState() => _UltraFrostedContentState();
}

class _UltraFrostedContentState extends State<_UltraFrostedContent> {
  final PageController _pageController = PageController();
  int _currentImage = 0;
  int _activeSegment = 0;

  MarketListing get listing => widget.listing;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String? _buildImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final val = path.trim();
    if (val.startsWith('http')) return val;
    final base = MarketApi.serverUrl.replaceAll(RegExp(r'/+$'), '');
    final clean = val.replaceAll(RegExp(r'^/+'), '');
    return clean.startsWith('storage/')
        ? '$base/$clean'
        : '$base/storage/$clean';
  }

  @override
  Widget build(BuildContext context) {
    final images = listing.images;
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // 1. معرض الصور السينمائي الممتد في الخلفية (Parallax Header)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: size.height * 0.46,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ImageGallery(
                images: images,
                currentImage: _currentImage,
                pageController: _pageController,
                onPageChanged: (index) => setState(() => _currentImage = index),
                buildImageUrl: _buildImageUrl,
                imagePath: (img) => img.path,
              ),
              // تدرج ظل سفلي وأعلى الصورة للاندماج مع البطاقة العائمة
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.6),
                      Colors.transparent,
                      bgDark.withOpacity(0.9),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ],
          ),
        ),

        // 2. زر الرجوع والمشاركة العلوي
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 18,
          right: 18,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _frostedCircleBtn(
                icon: Iconsax.arrow_right_3,
                onTap: () => Navigator.pop(context),
              ),
              _frostedCircleBtn(
                icon: Iconsax.share,
                onTap: () {
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم نسخ رابط الإعلان',
                        style: GoogleFonts.cairo(),
                      ),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xFF0F172A),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // 3. البطاقة الزجاجية البلورية العائمة المتداخلة (Ultra-Frosted Sheet)
        Positioned.fill(
          top: size.height * 0.38,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF080C14).withOpacity(0.82),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.6),
                      blurRadius: 40,
                      offset: const Offset(0, -10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // مؤشر السحب الزجاجي
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 10, bottom: 8),
                        width: 44,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // المحتوى الداخلي بدون سكرول طويل عبر التبويبات
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 100),
                        children: [
                          // العنوان، السعر والكبسولات السريعة
                          _buildHeaderSummary(),
                          const SizedBox(height: 14),

                          // شريط اختيار التبويب الفاخر (Segmented Slider)
                          _buildSegmentedTab(),
                          const SizedBox(height: 14),

                          // محتوى التبويب المختار
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            child: _buildSelectedTabContent(),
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

        // 4. شريط الأكشن السفلي العائم (Floating Bottom Action Dock)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildBottomActionDock(context),
        ),
      ],
    );
  }

  // ==========================================
  // Header Summary: العنوان، السعر والكبسولات
  // ==========================================
  Widget _buildHeaderSummary() {
    final isNegotiable = listing.priceType == 'negotiable';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                listing.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: cyanAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: cyanAccent.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Text(
                    "السعر : ",
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: MarketColors.bg,
                    ),
                  ),
                  Text(
                    listing.price.toString(),
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: cyanAccent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // السعر والكبسولات المصغرة
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _miniChip(
                  icon: isNegotiable
                      ? Iconsax.empty_wallet_change
                      : Iconsax.tag,
                  label: isNegotiable ? 'قابل للتفاوض' : 'سعر نهائي',
                  color: isNegotiable ? amberAccent : const Color(0xFF94A3B8),
                  fontSize: 10,
                ),
                const SizedBox(width: 10),
                _miniChip(
                  icon: Iconsax.box,
                  label: listing.conditionText,
                  color: emeraldAccent,
                  fontSize: 10.5,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _miniChip({
    required IconData icon,
    required String label,
    required Color color,
    required double fontSize,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.cairo(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // Segmented Tabs
  // ==========================================
  Widget _buildSegmentedTab() {
    final tabs = [
      ('الوصف ', Iconsax.document_text),
      ('بيانات المعلن', Iconsax.user),
      ('الموقع ', Iconsax.location),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final sel = _activeSegment == i;
          return Expanded(
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _activeSegment = i);
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: sel
                      ? cyanAccent.withOpacity(0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: sel
                      ? Border.all(color: cyanAccent.withOpacity(0.4))
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      tabs[i].$2,
                      size: 14,
                      color: sel ? cyanAccent : cyanAccent,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      tabs[i].$1,
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: sel ? FontWeight.w900 : FontWeight.w700,
                        color: sel ? Colors.white : cyanAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ==========================================
  // Tab Content Switcher
  // ==========================================
  Widget _buildSelectedTabContent() {
    switch (_activeSegment) {
      case 0:
        return Column(
          key: const ValueKey('tab_specs'),
          children: [
            _frostedTile(
              title: 'المواصفات والنوع',
              icon: Iconsax.element_4,
              child: Column(
                children: [
                  _specRow('القسم الرئيسي', listing.categoryName ?? 'غير محدد'),

                  _specRow('النوع الفرعي', listing.typeName ?? 'غير محدد'),
                  _specRow('حالة السلعة', listing.conditionText),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _frostedTile(
              title: 'الوصف التفصيلي',
              icon: Iconsax.note_text,
              child: Text(
                (listing.description?.trim().isNotEmpty ?? false)
                    ? listing.description!
                    : 'لا يوجد وصف تفصيلي مضاف لهذا الإعلان.',
                style: GoogleFonts.cairo(
                  color: const Color(0xFFCBD5E1),
                  fontSize: 12.5,
                  height: 1.7,
                ),
              ),
            ),
          ],
        );
      case 1:
        return Container(
          key: const ValueKey('tab_owner'),
          child: Theme(
            data: Theme.of(context).copyWith(
              cardColor: Colors.white.withOpacity(0.04),
              canvasColor: const Color(0xFF080C14),
            ),
            child: OwnerCompleteSection(
              listing: listing,
              buildImageUrl: _buildImageUrl,
            ),
          ),
        );
      case 2:
      default:
        return Column(
          key: const ValueKey('tab_location'),
          children: [
            Theme(
              data: Theme.of(context).copyWith(
                cardColor: Colors.white.withOpacity(0.04),
                canvasColor: const Color(0xFF080C14),
              ),
              child: LocationDetailedSection(listing: listing),
            ),
            const SizedBox(height: 12),
            _frostedTile(
              title: 'بيانات التسجيل والتحديث',
              icon: Iconsax.clock,
              child: Column(
                children: [
                  _specRow(
                    'تاريخ الإضافة',
                    listing.createdAt != null
                        ? '${listing.createdAt!.year}/${listing.createdAt!.month}/${listing.createdAt!.day}'
                        : 'غير محدد',
                  ),
                  if (listing.updatedAt != null)
                    _specRow(
                      'آخر تحديث',
                      '${listing.updatedAt!.year}/${listing.updatedAt!.month}/${listing.updatedAt!.day}',
                    ),
                ],
              ),
            ),
          ],
        );
    }
  }

  Widget _specRow(String key, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: GoogleFonts.cairo(color: cyanAccent, fontSize: 12)),
          Text(
            val,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _frostedTile({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: cyanAccent, size: 16),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          child,
        ],
      ),
    );
  }

  // ==========================================
  // Bottom Action Dock
  // ==========================================
  Widget _buildBottomActionDock(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.of(context).padding.bottom + 12,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF06090F).withOpacity(0.88),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.08)),
            ),
          ),
          child: Row(
            children: [
              _FavoriteButton(listingId: listing.id),
              const SizedBox(width: 10),
              // زر المحادثة
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'بدء المحادثة مع المعلن حول: ${listing.title}',
                            style: GoogleFonts.cairo(),
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: const Color(0xFF0F172A),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: cyanAccent.withOpacity(0.4),
                        width: 1.2,
                      ),
                      backgroundColor: Colors.white.withOpacity(0.04),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Iconsax.message_text,
                      color: cyanAccent,
                      size: 18,
                    ),
                    label: Text(
                      'محادثة',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // زر طلب الشراء
              Expanded(
                flex: 3,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [cyanAccent, Color(0xFF0284C7)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: cyanAccent.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      openCreateCustomerRequestScreen(
                        context: context,
                        listingId: listing.id,
                        listingTitle: listing.title,
                        unitPrice:
                            double.tryParse(listing.price.toString()) ?? 0.0,
                        listingImage: listing.mainImage?.image,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Iconsax.bag_2, color: bgDark, size: 19),
                    label: Text(
                      'طلب شراء',
                      style: GoogleFonts.cairo(
                        color: bgDark,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _frostedCircleBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            color: Colors.black.withOpacity(0.4),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Favorite Button Engine
// ============================================================
class _FavoriteButton extends StatelessWidget {
  final int listingId;

  const _FavoriteButton({required this.listingId});

  Future<ListingFavoriteCubit?> _createCubit() async {
    final token = await AuthTokenHelper.getToken();
    if (token == null || token.isEmpty) return null;
    final baseUrl = ipClass().ip;
    final webService = ListingFavoriteWebService(
      baseUrl: '$baseUrl/api',
      token: token,
    );
    return ListingFavoriteCubit(
      repository: ListingFavoriteRepository(webService: webService),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ListingFavoriteCubit?>(
      future: _createCubit(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF38BDF8),
                ),
              ),
            ),
          );
        }

        final cubit = snapshot.data;
        if (cubit == null) {
          return Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'يرجى تسجيل الدخول أولاً',
                      style: GoogleFonts.cairo(),
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Iconsax.heart, color: Colors.white, size: 20),
            ),
          );
        }

        cubit.checkFavoriteStatus(listingId: listingId);

        return BlocProvider.value(
          value: cubit,
          child: BlocConsumer<ListingFavoriteCubit, ListingFavoriteState>(
            listener: (context, state) {},
            builder: (context, state) {
              final isFav = context.read<ListingFavoriteCubit>().isFavorite;
              final isLoading =
                  state is ListingFavoriteAddLoading ||
                  state is ListingFavoriteRemoveLoading;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isFav
                      ? const Color(0xFFF43F5E).withOpacity(0.14)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isFav
                        ? const Color(0xFFF43F5E).withOpacity(0.4)
                        : Colors.white.withOpacity(0.08),
                  ),
                ),
                child: IconButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          HapticFeedback.lightImpact();
                          isFav
                              ? await context
                                    .read<ListingFavoriteCubit>()
                                    .removeFavorite(listingId: listingId)
                              : await context
                                    .read<ListingFavoriteCubit>()
                                    .addFavorite(listingId: listingId);
                        },
                  icon: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF38BDF8),
                          ),
                        )
                      : Icon(
                          isFav ? Iconsax.heart : Iconsax.heart_copy,
                          color: isFav ? const Color(0xFFF43F5E) : Colors.white,
                          size: 21,
                        ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ============================================================
// Create Customer Request Opener
// ============================================================
Future<void> openCreateCustomerRequestScreen({
  required BuildContext context,
  required int listingId,
  required String listingTitle,
  required double unitPrice,
  String? listingImage,
}) async {
  final token = await AuthTokenHelper.getToken();
  if (!context.mounted) return;

  if (token == null || token.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'يرجى تسجيل الدخول أولاً',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0F172A),
      ),
    );
    return;
  }

  final baseUrl = ipClass().ip;
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => CustomerRequestCubit(
          repository: CustomerRequestRepository(
            webService: CustomerRequestWebService(
              baseUrl: '$baseUrl/api',
              token: token,
            ),
          ),
        ),
        child: CreateCustomerRequestScreen(
          listingId: listingId,
          listingTitle: listingTitle,
          unitPrice: unitPrice,
          listingImage: listingImage,
        ),
      ),
    ),
  );
}
