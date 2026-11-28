
// ============================================================
// HEADER & SEARCH BAR
// ============================================================
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_categories_types_cubit.dart';
import 'package:chatApp/market/constance/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MarketHeaderSection extends StatelessWidget {
  final TextEditingController searchController;

  const MarketHeaderSection({required this.searchController});

  @override
  Widget build(BuildContext context) {
    return 
    Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [MarketColors.primary, Color(0xFF022C22)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.of(context).padding.top + 12,
          16,
          20,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.storefront_rounded,
                      color: MarketColors.gold,
                      size: 26,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'حراج حرفي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    context.read<MarketCategoriesCubit>().loadCategories(
                      force: true,
                    );
                  },
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                style: const TextStyle(color: MarketColors.text, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'ابحث عن سيارة، جوال، عقار...',
                  hintStyle: TextStyle(
                    color: MarketColors.textSecondary,
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: MarketColors.primary,
                    size: 22,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  
  }
}