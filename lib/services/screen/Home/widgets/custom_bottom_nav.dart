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

      backgroundColor: const Color.fromARGB(255, 72, 68, 68),

      activeColor: const Color(0xFF6366F1),

      color: Colors.grey.shade500,

      elevation: 12,

      height: 48,

      initialActiveIndex: currentIndex,

      onTap: onTap,

      items: const [
        // ======================================================
        // العمال
        // ======================================================
        TabItem(icon: Icons.home, activeIcon: Icons.home, title: 'الرئيسية'),
        TabItem(
          icon: Icons.person_2_sharp,
          activeIcon: Icons.person_2_sharp,
          title: 'البروفايل',
        ),

        // ======================================================
        // الحراج
        // ======================================================
        TabItem(
          icon: Icons.message_sharp,
          activeIcon: Icons.message_sharp,
          title: 'الرسائل',
        ),

        TabItem(
          icon: Icons.request_page_sharp,
          activeIcon: Icons.request_page_sharp,
          title: 'الطبلات',
        ),
      ],
    );
  }
}
