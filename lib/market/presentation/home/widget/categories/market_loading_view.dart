import 'package:chatApp/market/constance/colors.dart';
import 'package:flutter/material.dart';

class MarketLoadingView extends StatelessWidget {
  const MarketLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Skeleton
          Container(
            height: 140,
            decoration: const BoxDecoration(
              color: MarketColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Categories Title Skeleton
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildShimmerBox(width: 120, height: 18),
          ),
          const SizedBox(height: 12),

          // Horizontal Categories Skeleton
          SizedBox(
            height: 95,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 5,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, __) =>
                  _buildShimmerBox(width: 80, height: 95, borderRadius: 14),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Divider(color: MarketColors.border),
          ),

          // Types Title Skeleton
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildShimmerBox(width: 100, height: 18),
          ),
          const SizedBox(height: 12),

          // Horizontal Types Skeleton
          SizedBox(
            height: 115,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, __) =>
                  _buildShimmerBox(width: 105, height: 115, borderRadius: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    double borderRadius = 8,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
