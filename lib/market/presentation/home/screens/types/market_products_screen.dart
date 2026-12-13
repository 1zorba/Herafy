import 'package:chatApp/market/constance/colors.dart';
import 'package:flutter/material.dart';

class MarketProductsScreen extends StatelessWidget {
  final int typeId;
  final String typeName;

  const MarketProductsScreen({
    super.key,
    required this.typeId,
    required this.typeName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MarketColors.background,
      appBar: AppBar(
        backgroundColor: MarketColors.primary,
        elevation: 0,
        title: Text(
          typeName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ), 
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: MarketColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 48,
                color: MarketColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'إعلانات $typeName',
              style: const TextStyle(
                color: MarketColors.text,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'سيتم جلب الإعلانات الخاصة بـ (Type ID: $typeId) من الباك إيند.',
              style: const TextStyle(
                color: MarketColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}