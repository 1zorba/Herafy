import 'package:chatApp/market/presentation/home/widget/categories/type_card.dart';
import 'package:flutter/material.dart';

import '../../../../constance/colors.dart';
import '../../../../data/models/markets/market_type.dart';
 
class CategoryTypesSection extends StatelessWidget {
  final List<MarketType> types;
  final void Function(MarketType type)? onTypeTap;

  const CategoryTypesSection({
    super.key,
    required this.types,
    this.onTypeTap,
  });

  @override
  Widget build(BuildContext context) {
    if (types.isEmpty) {
      return Container(
        
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: MarketColors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'لا توجد أنواع متاحة لهذه الفئة حاليًا.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: MarketColors.textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    final activeTypes = types
        .where((type) => type.isActive)
        .toList();

    if (activeTypes.isEmpty) {
      return Container(
      
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: MarketColors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'لا توجد أنواع مفعلة حاليًا.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: MarketColors.textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MarketColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MarketColors.border,
        ),
      ),
      child: Wrap(
        spacing: 9,
        runSpacing: 10,
        children: activeTypes.map((type) {
          return TypeCard(
            type: type,
            onTap: () => onTypeTap?.call(type),
          );
        }).toList(),
      ),
    );
  }
}