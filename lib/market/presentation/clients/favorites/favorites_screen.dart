import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/market/Logic/cubit/Favorite/listing_favorite_cubit.dart';
import 'package:chatApp/market/Logic/cubit/Favorite/listing_favorite_state.dart';
import 'package:chatApp/market/data/models/listing_favorite_model.dart';
import 'package:chatApp/market/data/repositories/Favorite/listing_favorite_repository.dart';
import 'package:chatApp/market/data/web/clients/Favorite/listing_favorite_web_service.dart';
import 'package:chatApp/market/presentation/home/screens/listings/listing_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final String baseUrl;
  final String token;

  const FavoritesScreen({
    super.key,
    required this.baseUrl,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    final webService = ListingFavoriteWebService(
      baseUrl: baseUrl,
      token: token,
    );

    final repository = ListingFavoriteRepository(webService: webService);

    return BlocProvider(
      create: (_) =>
          ListingFavoriteCubit(repository: repository)..getFavorites(),
      child: const _FavoritesView(),
    );
  }
}

// ============================================================
// Favorites View (Dark Glassmorphic UI)
// ============================================================

class _FavoritesView extends StatelessWidget {
  const _FavoritesView();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: BlocConsumer<ListingFavoriteCubit, ListingFavoriteState>(
                listener: (context, state) {
                  if (state is ListingFavoriteRemoveSuccess) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: const Row(
                            children: [
                              Icon(
                                Iconsax.trash,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'تمت إزالة الإعلان من المفضلة بنجاح',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: const Color(0xFF0F172A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      );

                    context.read<ListingFavoriteCubit>().getFavorites();
                  }

                  if (state is ListingFavoritesError) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            state.message,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: const Color(0xFFF43F5E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      );
                  }

                  if (state is ListingFavoriteRemoveError) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            state.message,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: const Color(0xFFF43F5E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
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
                      if (state is ListingFavoritesLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Color(0xFF38BDF8),
                            ),
                          ),
                        ),
                      if (state is ListingFavoritesError)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ErrorView(
                            message: state.message,
                            onRetry: () {
                              context
                                  .read<ListingFavoriteCubit>()
                                  .getFavorites();
                            },
                          ),
                        ),
                      if (state is ListingFavoritesSuccess) ...[
                        if (state.favorites.isEmpty)
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyFavorites(),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final favorite = state.favorites[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _FavoriteItem(favorite: favorite),
                                );
                              }, childCount: state.favorites.length),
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

  // ============================================================
  // Glass AppBar
  // ============================================================

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.pop(context),
            ),
            const Column(
              children: [
                Text(
                  'قائمة المفضلة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'معروضاتك المحفوظة للرجوع السريع',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            _glassIconButton(
              icon: Iconsax.refresh_2,
              onTap: () {
                context.read<ListingFavoriteCubit>().getFavorites();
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
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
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
              top: -60,
              right: -50,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF43F5E).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 300,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 10,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Favorite Item (Interactive Glass Tile)
// ============================================================

class _FavoriteItem extends StatelessWidget {
  final ListingFavoriteModel favorite;

  const _FavoriteItem({required this.favorite});

  String? _resolveImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) {
      return null;
    }

    final value = path.trim();

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final baseUrl = MarketApi.serverUrl.replaceAll(RegExp(r'/+$'), '');
    final cleanPath = value.replaceAll(RegExp(r'^/+'), '');

    if (cleanPath.startsWith('storage/')) {
      return '$baseUrl/$cleanPath';
    }

    return '$baseUrl/storage/$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    final listing = favorite.listing;

    if (listing == null) {
      return const SizedBox.shrink();
    }

    final String? imagePath = listing.images.isNotEmpty
        ? listing.images.first.path
        : null;
    final String? imageUrl = _resolveImageUrl(imagePath);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ListingDetailsScreen(listingId: listing.id),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            splashColor: const Color(0xFF38BDF8).withOpacity(0.12),
            highlightColor: const Color(0xFF38BDF8).withOpacity(0.05),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.09),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // صورة الإعلان المصغرة
                  _FavoriteImage(imageUrl: imageUrl),

                  const SizedBox(width: 14),

                  // تفاصيل وبيانات الإعلان
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          listing.price != null
                              ? '${listing.price!.toStringAsFixed(0)} ريال'
                              : 'على السوم',
                          style: const TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (listing.city != null &&
                            listing.city!.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Iconsax.location,
                                size: 13,
                                color: Color(0xFF94A3B8),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  listing.city!,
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
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // زر الإزالة من المفضلة
                  InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.read<ListingFavoriteCubit>().removeFavorite(
                        listingId: favorite.listingId,
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF43F5E).withOpacity(0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF43F5E).withOpacity(0.3),
                          width: 0.8,
                        ),
                      ),
                      child: const Icon(
                        Iconsax.heart_remove,
                        color: Color(0xFFF43F5E),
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
    );
  }
}

// ============================================================
// Favorite Image Container
// ============================================================

class _FavoriteImage extends StatelessWidget {
  final String? imageUrl;

  const _FavoriteImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl == null
          ? const _ImagePlaceholder()
          : Image.network(
              imageUrl!,
              width: 82,
              height: 82,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF38BDF8),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const _ImagePlaceholder();
              },
            ),
    );
  }
}

// ============================================================
// Image Placeholder
// ============================================================

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Iconsax.image, color: Color(0xFF64748B), size: 26),
    );
  }
}

// ============================================================
// Empty Favorites (Frosted Glass Panel)
// ============================================================

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF43F5E).withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF43F5E).withOpacity(0.28),
                      ),
                    ),
                    child: const Icon(
                      Iconsax.heart_slash,
                      size: 34,
                      color: Color(0xFFF43F5E),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'لا توجد إعلانات في المفضلة',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'الإعلانات التي تضغط على حفظها ستظهر هنا للرجوع إليها لاحقاً.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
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
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF43F5E).withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF43F5E).withOpacity(0.28),
                      ),
                    ),
                    child: const Icon(
                      Iconsax.wifi_square,
                      size: 34,
                      color: Color(0xFFF43F5E),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذر جلب المفضلة',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: const Text(
                      'إعادة المحاولة',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: const Color(0xFF080C14),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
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
