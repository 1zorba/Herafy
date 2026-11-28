 import 'package:chatApp/market/constance/colors.dart';
import 'package:chatApp/market/data/models/markets/market_listing_model.dart';
 import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class HeroTitleAndPriceCard extends StatelessWidget {
  final MarketListing listing;

  const HeroTitleAndPriceCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    final isNegotiable = listing.priceType == 'negotiable';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  listing.title,
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF0F172A),
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3EF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: MarketColors.primary.withOpacity(0.2),
                  ),
                ),
                child: Text(
                  '#${listing.id}',
                  style: GoogleFonts.cairo(
                    color: MarketColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                listing.priceText,
                style: GoogleFonts.cairo(
                  color: MarketColors.primary,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isNegotiable
                      ? const Color(0xFFFFFBEB)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isNegotiable
                        ? const Color(0xFFFDE68A)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isNegotiable ? Iconsax.empty_wallet_change : Iconsax.tag,
                      size: 14,
                      color: isNegotiable
                          ? const Color(0xFFB45309)
                          : const Color(0xFF475569),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isNegotiable ? 'قابل للتفاوض' : 'سعر نهائي',
                      style: GoogleFonts.cairo(
                        color: isNegotiable
                            ? const Color(0xFFB45309)
                            : const Color(0xFF475569),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0);
  }
}
