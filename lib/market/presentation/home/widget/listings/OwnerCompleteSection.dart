import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatApp/market/data/models/markets/market_listing_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class OwnerCompleteSection extends StatelessWidget {
  final MarketListing listing;
  final String? Function(String?) buildImageUrl;

  const OwnerCompleteSection({
    super.key,
    required this.listing,
    required this.buildImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1); // Indigo
    const Color accentCyan = Color(0xFF38BDF8); // Electric Cyan
    const Color cardBg = Color(0xFF1E293B); // Dark Glass Surface

    final dynamic user = listing.user;
    final name = user is Map
        ? (user['name']?.toString() ?? 'مستخدم معتمد')
        : 'مستخدم معتمد';
    final phone = user is Map ? (user['phone']?.toString() ?? '') : '';

    final avatarPath = user is Map
        ? (user['profile_image']?.toString() ??
              user['profile_image_url']?.toString() ??
              user['avatar']?.toString() ??
              user['image']?.toString())
        : null;

    final avatarUrl = buildImageUrl(avatarPath);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg.withOpacity(0.65),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          Row(
            children: [
              const Icon(Iconsax.user, color: accentCyan, size: 20),
              const SizedBox(width: 8),
              Text(
                'معلومات صاحب الإعلان',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // بيانات صاحب الإعلان مع زر الاتصال
          Row(
            children: [
              // صورة المستخدم بإطار متوهج
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: avatarUrl != null && avatarUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: avatarUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accentCyan,
                            ),
                          ),
                          errorWidget: (_, __, ___) =>
                              DefaultAvatarBadge(name: name),
                        )
                      : DefaultAvatarBadge(name: name),
                ),
              ),
              const SizedBox(width: 14),

              // الاسم والرقم
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: Color(0xFFF59E0B), // شارة ذهبية
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      phone.isNotEmpty
                          ? phone
                          : 'معرف المستخدم: #${listing.userId}',
                      style: GoogleFonts.cairo(
                        color: const Color(0xFF94A3B8),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // زر الاتصال المباشر بنمط زجاجي ملون
              if (phone.isNotEmpty)
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'الاتصال بالرقم: $phone',
                          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Iconsax.call, color: accentCyan, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A).withOpacity(0.8),
                    side: const BorderSide(color: Color(0xFF334155)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0);
  }
}

class DefaultAvatarBadge extends StatelessWidget {
  final String name;

  const DefaultAvatarBadge({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final firstChar = name.isNotEmpty ? name.characters.first : 'ح';

    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: Text(
        firstChar,
        style: GoogleFonts.cairo(
          color: const Color(0xFF38BDF8),
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
