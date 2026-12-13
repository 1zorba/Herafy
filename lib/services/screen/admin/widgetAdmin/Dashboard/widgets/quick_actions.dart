import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/market/presentation/admin/add_category_screen.dart';
import 'package:chatApp/market/presentation/admin/category_screen.dart';
import 'package:chatApp/services/screen/admin/create_job_screen.dart';

class QuickActions extends StatelessWidget {
  final Function(Widget screen) onNavigate;

  const QuickActions({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Iconsax.briefcase,
            label: 'إنشاء مهنة',
            onTap: () => onNavigate(CreateJobScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionButton(
            icon: Iconsax.folder_add,
            label: 'إضافة فئة',
            onTap: () => onNavigate(AddCategoryScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionButton(
            icon: Iconsax.shop,
            label: 'فئات السوق',
            onTap: () => onNavigate(CategoriesScreen()),
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.09)),
            ),
            child: Column(
              children: [
                Icon(icon, color: const Color(0xFFE2E8F0), size: 20),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
