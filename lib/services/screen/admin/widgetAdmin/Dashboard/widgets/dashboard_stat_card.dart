import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/dashboard_stats_grid.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/services/models/admin/admin_stats.dart';

import 'package:chatApp/services/screen/admin/GetUsers.dart';
import 'package:chatApp/services/screen/admin/GetWorkers.dart';
import 'package:chatApp/services/screen/admin/GetOther.dart';
import 'package:chatApp/services/screen/admin/GetTeachers.dart';
import 'package:chatApp/services/screen/admin/contact_messages_screen.dart';
import 'package:chatApp/services/screen/admin/categoreis.dart';

import 'dashboard_stat_card.dart';

class DashboardStatsGrid extends StatelessWidget {
  final AdminStats stats;
  final Function(Widget screen) onNavigate;

  const DashboardStatsGrid({
    super.key,
    required this.stats,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatItem(
        title: 'المستخدمون',
        count: stats.usersCount,
        icon: Iconsax.people,
        color: const Color(0xFF38BDF8),
        screen: Getusers(),
      ),
      _StatItem(
        title: 'العمال',
        count: stats.workersCount,
        icon: Iconsax.user_cirlce_add,
        color: const Color(0xFFA855F7),
        screen: Getworkers(),
      ),
      _StatItem(
        title: 'أصحاب العمل',
        count: stats.employersCount,
        icon: Iconsax.buildings,
        color: const Color(0xFF34D399),
        screen: GetOthers(),
      ),
      _StatItem(
        title: 'المعلمون',
        count: stats.TeachersCount,
        icon: Iconsax.teacher,
        color: const Color(0xFFFBBF24),
        screen: GetTeachers(),
      ),
      _StatItem(
        title: 'البلاغات والرسائل',
        count: stats.messagesCount,
        icon: Iconsax.message_question,
        color: const Color(0xFFF43F5E),
        screen: ContactMessagesScreen(),
      ),
      _StatItem(
        title: 'الفئات والمهن',
        count: stats.CategoriesCount,
        icon: Iconsax.category,
        color: const Color(0xFF818CF8),
        screen: JobCategoriesScreen(),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return DashboardStatCard(
          title: item.title,
          count: item.count,
          icon: item.icon,
          glowColor: item.color,
          onTap: () => onNavigate(item.screen),
        );
      },
    );
  }
}

class _StatItem {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final Widget screen;

  const _StatItem({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.screen,
  });
}
