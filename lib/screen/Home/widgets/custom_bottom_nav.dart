import 'package:flutter/material.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ConvexAppBar(
      style: TabStyle.react,

      backgroundColor: Colors.white,

      activeColor: const Color(0xFF6366F1),

      color: Colors.grey.shade500,

      elevation: 12,

      height: 50,

      initialActiveIndex: currentIndex,

      onTap: onTap,

      items: const [
        TabItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          title: 'الرئيسية',
        ),

        TabItem(
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_rounded,
          title: 'طلباتي',
        ),

        TabItem(
          icon: Icons.chat_bubble_outline_rounded,
          activeIcon: Icons.chat_bubble_rounded,
          title: 'محادثاتي',
        ),

        TabItem(
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          title: 'البروفايل',
        ),
      ],
    );
  }
}
