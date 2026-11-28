import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shimmer/shimmer.dart';

import 'package:chatApp/market/data/models/listing/listing_image.dart';

class ImageGallery extends StatelessWidget {
  final List<ListingImage> images;
  final int currentImage;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final String? Function(String?) buildImageUrl;
  final String? Function(ListingImage) imagePath;

  const ImageGallery({
    super.key,
    required this.images,
    required this.currentImage,
    required this.pageController,
    required this.onPageChanged,
    required this.buildImageUrl,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 380,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        child: Stack(
          children: [
            // عارض الصور بالتمرير الأفقي
            PageView.builder(
              controller: pageController,
              itemCount: images.isEmpty ? 1 : images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                if (images.isEmpty) return const GalleryPlaceholder();

                final path = imagePath(images[index]);
                final imageUrl = buildImageUrl(path);

                if (imageUrl == null) return const GalleryPlaceholder();

                return CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      const GalleryPlaceholder(loading: true),
                  errorWidget: (_, __, ___) => const GalleryPlaceholder(),
                );
              },
            ),

            // تدرج لوني سينمائي بلوري لعزل عناصر التحكم
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.6),
                        Colors.transparent,
                        const Color(0xFF080C14).withOpacity(0.65),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            // أزرار التحكم العلوية (رجوع، مشاركة، مفضلة)
       
            // مؤشرات النقاط وعداد الصور السفلي
            if (images.length > 1) ...[
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final active = index == currentImage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 5,
                      width: active ? 20 : 5,
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF38BDF8)
                            : Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),
              ),
              Positioned(
                bottom: 18,
                left: 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.15),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '${currentImage + 1} / ${images.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GalleryCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _GalleryCircleButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.38),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.18),
                width: 0.9,
              ),
            ),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }
}

class GalleryPlaceholder extends StatelessWidget {
  final bool loading;
  const GalleryPlaceholder({super.key, this.loading = false});

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Shimmer.fromColors(
        baseColor: const Color(0xFF0F172A),
        highlightColor: const Color(0xFF1E293B),
        child: Container(color: const Color(0xFF0F172A)),
      );
    }
    return Container(
      color: const Color(0xFF0B111E),
      alignment: Alignment.center,
      child: const Icon(
        Iconsax.gallery_slash,
        color: Color(0xFF475569),
        size: 44,
      ),
    );
  }
}
