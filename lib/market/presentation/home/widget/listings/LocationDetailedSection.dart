import 'package:chatApp/market/data/models/markets/market_listing_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class LocationDetailedSection extends StatelessWidget {
  final MarketListing listing;

  const LocationDetailedSection({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1); // Indigo
    const Color accentCyan = Color(0xFF38BDF8); // Electric Cyan

    final hasCoordinates = listing.lat != null && listing.lng != null;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            icon: Iconsax.location,
            title: 'الموقع والعنوان الجغرافي',
          ),
          const SizedBox(height: 16),
          _LocationRowItem(
            title: 'المنطقة والمدينة',
            value: listing.locationText,
            icon: Iconsax.map,
          ),
          if (listing.address != null &&
              listing.address!.trim().isNotEmpty) ...[
            Divider(height: 20, color: const Color(0xFF334155).withOpacity(0.6)),
            _LocationRowItem(
              title: 'العنوان بالتفصيل',
              value: listing.address!.trim(),
              icon: Iconsax.routing,
            ),
          ],
          if (hasCoordinates) ...[
            Divider(height: 20, color: const Color(0xFF334155).withOpacity(0.6)),
            _LocationRowItem(
              title: 'الإحداثيات الجغرافية (GPS)',
              value:
                  '${listing.lat!.toStringAsFixed(4)}, ${listing.lng!.toStringAsFixed(4)}',
              icon: Iconsax.global,
            ),
          ],
          const SizedBox(height: 16),

          // خريطة مصغرة توضيحية داكنة وزجاجية
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryColor.withOpacity(0.18),
                  const Color(0xFF0F172A).withOpacity(0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasCoordinates
                    ? accentCyan.withOpacity(0.35)
                    : const Color(0xFF334155),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accentCyan.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: accentCyan.withOpacity(0.3)),
                  ),
                  child: const Icon(
                    Iconsax.map_1,
                    color: accentCyan,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hasCoordinates
                      ? 'الموقع محدد على الخريطة بدقة'
                      : 'الموقع تقريبي بناءً على المدينة',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0);
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;

  const SectionCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.65), // سطح زجاجي داكن
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const SectionTitle({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    const Color accentCyan = Color(0xFF38BDF8);

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withOpacity(0.8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Icon(icon, color: accentCyan, size: 19),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _LocationRowItem extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _LocationRowItem({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentCyan = Color(0xFF38BDF8);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: accentCyan),
        const SizedBox(width: 8),
        Text(
          '$title: ',
          style: GoogleFonts.cairo(
            color: const Color(0xFF94A3B8),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}