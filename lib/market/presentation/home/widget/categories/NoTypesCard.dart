import 'package:chatApp/market/constance/colors.dart';
import 'package:flutter/material.dart';
class NoTypesCard extends StatelessWidget {
  const NoTypesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MarketColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: MarketColors.textSecondary,
            size: 28,
          ),
          SizedBox(width: 13),
          Expanded(
            child: Text(
              'لا توجد خدمات متاحة لهذه الفئة حالياً.',
              style: TextStyle(
                color: MarketColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
