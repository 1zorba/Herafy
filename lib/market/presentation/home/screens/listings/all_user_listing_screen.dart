import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/market/Logic/cubit/clients/get_all_user_listing_cubit.dart';
import 'package:chatApp/market/Logic/cubit/clients/get_all_user_listing_state.dart';
import 'package:chatApp/market/data/models/listing/user_listing_model.dart';
import 'package:chatApp/market/data/repositories/clients/get_all_user_listing_repository.dart';
import 'package:chatApp/market/data/web/listings/get_all_user_listing_web_service.dart';
import 'package:chatApp/services/widgets/ipFun.dart';

class UserListingScreen extends StatelessWidget {
  const UserListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserListingCubit(
        repository: UserListingRepository(webService: UserListingWebService()),
      )..getAllUserListings(),
      child: const _UserListingView(),
    );
  }
}

class _UserListingView extends StatelessWidget {
  const _UserListingView();

  static const Color bgDark = Color(0xFF080C14);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color purpleAccent = Color(0xFFA855F7);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color amberAccent = Color(0xFFFBBF24);
  static const Color errorAccent = Color(0xFFF43F5E);
  static const Color textMuted = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: BlocConsumer<UserListingCubit, UserListingState>(
                listener: (context, state) {
                  if (state is UserListingActionSuccess) {
                    _showNotificationSnack(
                      context,
                      state.message,
                      isError: false,
                    );
                  }

                  if (state is UserListingError) {
                    _showNotificationSnack(
                      context,
                      state.message,
                      isError: true,
                    );
                  }
                },
                builder: (context, state) {
                  return CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      _buildGlassAppBar(context),
                      if (state is UserListingLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: cyanAccent,
                            ),
                          ),
                        ),
                      if (state is UserListingError)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ErrorView(
                            message: state.message,
                            onRetry: () {
                              context
                                  .read<UserListingCubit>()
                                  .getAllUserListings();
                            },
                          ),
                        ),
                      if (state is UserListingSuccess) ...[
                        if (state.listings.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyView(
                              onRefresh: () {
                                context
                                    .read<UserListingCubit>()
                                    .getAllUserListings();
                              },
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final listing = state.listings[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child:
                                      _ListingCard(
                                            listing: listing,
                                            onEdit: () => _showEditDialog(
                                              context,
                                              listing,
                                            ),
                                            onDelete: () => _showDeleteDialog(
                                              context,
                                              listing,
                                            ),
                                          )
                                          .animate()
                                          .fadeIn(
                                            delay: (40 * index).ms,
                                            duration: 260.ms,
                                          )
                                          .slideY(begin: 0.05, end: 0),
                                );
                              }, childCount: state.listings.length),
                            ),
                          ),
                      ],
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

  void _showNotificationSnack(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Iconsax.warning_2 : Iconsax.tick_circle,
                color: isError ? errorAccent : emeraldAccent,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: (isError ? errorAccent : emeraldAccent).withOpacity(0.35),
            ),
          ),
        ),
      );
  }

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.maybePop(context),
            ),
            Column(
              children: [
                Text(
                  'إعلاناتي المعروضة',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'إدارة المعروضات، التعديل والمتابعة',
                  style: GoogleFonts.cairo(
                    color: textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            _glassIconButton(
              icon: Iconsax.refresh_2,
              onTap: () {
                context.read<UserListingCubit>().refreshListings();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Icon(icon, color: Colors.white, size: 19),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ambientBackgroundGradients() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -70,
              right: -60,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cyanAccent.withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 340,
              left: -70,
              child: Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: purpleAccent.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 10,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: emeraldAccent.withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Edit Dialog (Glassmorphic Modal)
  // ============================================================

  void _showEditDialog(BuildContext context, UserListingModel listing) {
    HapticFeedback.lightImpact();

    final titleController = TextEditingController(text: listing.title);
    final descriptionController = TextEditingController(
      text: listing.description ?? '',
    );
    final priceController = TextEditingController(
      text: listing.price?.toStringAsFixed(0) ?? '',
    );
    final cityController = TextEditingController(text: listing.city ?? '');
    final districtController = TextEditingController(
      text: listing.district ?? '',
    );
    final addressController = TextEditingController(
      text: listing.address ?? '',
    );

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 24,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withOpacity(0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cyanAccent.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: cyanAccent.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Iconsax.edit_2,
                              color: cyanAccent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'تعديل بيانات الإعلان',
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Flexible(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              _EditField(
                                controller: titleController,
                                label: 'عنوان الإعلان',
                                icon: Iconsax.document_text,
                              ),
                              const SizedBox(height: 12),
                              _EditField(
                                controller: descriptionController,
                                label: 'الوصف التفصيلي',
                                icon: Iconsax.note_text,
                                maxLines: 3,
                              ),
                              const SizedBox(height: 12),
                              _EditField(
                                controller: priceController,
                                label: 'السعر بالريال',
                                icon: Iconsax.moneys,
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 12),
                              _EditField(
                                controller: cityController,
                                label: 'المدينة',
                                icon: Iconsax.location,
                              ),
                              const SizedBox(height: 12),
                              _EditField(
                                controller: districtController,
                                label: 'المديرية / الحي',
                                icon: Iconsax.building_3,
                              ),
                              const SizedBox(height: 12),
                              _EditField(
                                controller: addressController,
                                label: 'تفاصيل العنوان الإضافي',
                                icon: Iconsax.map,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(
                                'إلغاء',
                                style: GoogleFonts.cairo(
                                  color: textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () async {
                                final price = double.tryParse(
                                  priceController.text.trim(),
                                );
                                final data = <String, dynamic>{
                                  'title': titleController.text.trim(),
                                  'description': descriptionController.text
                                      .trim(),
                                  'price': price,
                                  'city': cityController.text.trim(),
                                  'district': districtController.text.trim(),
                                  'address': addressController.text.trim(),
                                };

                                Navigator.pop(dialogContext);

                                await context
                                    .read<UserListingCubit>()
                                    .updateListing(
                                      listingId: listing.id,
                                      data: data,
                                    );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cyanAccent,
                                foregroundColor: bgDark,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                'حفظ التعديلات',
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13.5,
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
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // Delete Dialog (Warning Glass Modal)
  // ============================================================

  void _showDeleteDialog(BuildContext context, UserListingModel listing) {
    HapticFeedback.heavyImpact();

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withOpacity(0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: errorAccent.withOpacity(0.35)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: errorAccent.withOpacity(0.14),
                          border: Border.all(
                            color: errorAccent.withOpacity(0.3),
                          ),
                        ),
                        child: const Icon(
                          Iconsax.trash,
                          color: errorAccent,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'تأكيد حذف الإعلان',
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'هل أنت متأكد من حذف "${listing.title}" نهائياً من منصة المعروضات؟ لا يمكن التراجع عن هذا الإجراء.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          color: textMuted,
                          fontSize: 12.5,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(
                                'تراجع',
                                style: GoogleFonts.cairo(
                                  color: textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: errorAccent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () async {
                                Navigator.pop(dialogContext);
                                await context
                                    .read<UserListingCubit>()
                                    .deleteListing(listingId: listing.id);
                              },
                              child: Text(
                                'حذف نهائي',
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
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
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// Listing Card (Slate Glass Tile)
// ============================================================

class _ListingCard extends StatelessWidget {
  final UserListingModel listing;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ListingCard({
    required this.listing,
    required this.onEdit,
    required this.onDelete,
  });

  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color amberAccent = Color(0xFFFBBF24);
  static const Color errorAccent = Color(0xFFF43F5E);
  static const Color textMuted = Color(0xFF94A3B8);

  String _imageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final baseUrl = ipClass().ip.replaceAll(RegExp(r'/+$'), '');
    final cleanPath = path.replaceAll(RegExp(r'^/+'), '');
    if (cleanPath.startsWith('storage/')) {
      return '$baseUrl/$cleanPath';
    }
    return '$baseUrl/storage/$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withOpacity(0.09),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ImagesSection(images: listing.images, imageUrl: _imageUrl),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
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
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(status: listing.status),
                      ],
                    ),
                    if (listing.description != null &&
                        listing.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        listing.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFFCBD5E1),
                          fontSize: 12.5,
                          height: 1.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          listing.price != null
                              ? '${listing.price!.toStringAsFixed(0)} ريال'
                              : 'على السوم',
                          style: GoogleFonts.cairo(
                            color: cyanAccent,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (listing.condition?.isNotEmpty == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.08),
                              ),
                            ),
                            child: Text(
                              _conditionText(listing.condition?.toLowerCase() ?? ''),
                              style: GoogleFonts.cairo(
                                color: textMuted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (listing.city != null &&
                            listing.city!.trim().isNotEmpty)
                          _InfoItem(
                            icon: Iconsax.location,
                            text: listing.city!,
                          ),
                        _InfoItem(
                          icon: Iconsax.eye,
                          text: '${listing.viewsCount} مشاهدة',
                        ),
                        _InfoItem(
                          icon: Iconsax.heart,
                          text: '${listing.favoritesCount} حفظ',
                        ),
                      ],
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: onEdit,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: cyanAccent.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: cyanAccent.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Iconsax.edit_2,
                                    color: cyanAccent,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'تعديل الإعلان',
                                    style: GoogleFonts.cairo(
                                      color: cyanAccent,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: onDelete,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: errorAccent.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: errorAccent.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Iconsax.trash,
                                    color: errorAccent,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'حذف',
                                    style: GoogleFonts.cairo(
                                      color: errorAccent,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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

  String _conditionText(String condition) {
    switch (condition) {
      case 'new':
        return 'جديد';
      case 'used':
        return 'مستعمل';
      default:
        return condition.isEmpty ? 'غير محدد' : condition;
    }
  }
}

// ============================================================
// Images Carousel With Glass Indicators
// ============================================================

class _ImagesSection extends StatefulWidget {
  final List<ListingImageModel> images;
  final String Function(String) imageUrl;

  const _ImagesSection({required this.images, required this.imageUrl});

  @override
  State<_ImagesSection> createState() => _ImagesSectionState();
}

class _ImagesSectionState extends State<_ImagesSection> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: const Center(
          child: Icon(Iconsax.image, color: Color(0xFF64748B), size: 42),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            itemCount: widget.images.length,
            onPageChanged: (idx) => setState(() => _currentIndex = idx),
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.imageUrl(widget.images[index].imageUrl),
                  fit: BoxFit.cover,
                  placeholder: (context, url) {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: const Color(0xFF38BDF8).withOpacity(0.8),
                      ),
                    );
                  },
                  errorWidget: (context, url, error) {
                    return Center(
                      child: Icon(
                        Iconsax.image,
                        color: Colors.white.withOpacity(0.3),
                        size: 38,
                      ),
                    );
                  },
                ),
              );
            },
          ),
          if (widget.images.length > 1)
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                  (dotIdx) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _currentIndex == dotIdx ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _currentIndex == dotIdx
                          ? const Color(0xFF38BDF8)
                          : Colors.white.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(10),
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

// ============================================================
// Status Badge
// ============================================================

class _StatusBadge extends StatelessWidget {
  final String? status;

  const _StatusBadge({required this.status});

  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color textMuted = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    final bool active = status == 'active';
    final Color color = active ? emeraldAccent : textMuted;

    String text;
    switch (status) {
      case 'active':
        text = 'نشط';
        break;
      case 'sold':
        text = 'تم البيع';
        break;
      case 'inactive':
        text = 'غير نشط';
        break;
      default:
        text = status ?? 'غير محدد';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: active
                  ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 6)]
                  : null,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.cairo(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Info Item
// ============================================================

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF64748B), size: 14),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.cairo(
            color: const Color(0xFF94A3B8),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// Edit Field
// ============================================================

class _EditField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;

  const _EditField({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.09)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.cairo(
            color: const Color(0xFF94A3B8),
            fontSize: 11.5,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF38BDF8), size: 18),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Empty View
// ============================================================

class _EmptyView extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyView({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withOpacity(0.28),
                      ),
                    ),
                    child: const Icon(
                      Iconsax.box_remove,
                      color: Color(0xFF38BDF8),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد معروضات مضافة',
                    style: GoogleFonts.cairo(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'لم تقم بإضافة أي إعلان في السوق بعد. يمكنك نشر أول إعلان الآن لتبدأ البيع.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF94A3B8),
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: onRefresh,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: Text(
                      'تحديث القائمة',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: const Color(0xFF080C14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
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
}

// ============================================================
// Error View
// ============================================================

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFFF43F5E).withOpacity(0.3),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF43F5E).withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF43F5E).withOpacity(0.28),
                      ),
                    ),
                    child: const Icon(
                      Iconsax.warning_2,
                      color: Color(0xFFF43F5E),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'تعذر تحميل الإعلانات',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
 
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: Text(
                      'إعادة المحاولة',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: const Color(0xFF080C14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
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
}
