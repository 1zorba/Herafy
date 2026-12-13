
import 'dart:ui';

import 'package:chatApp/market/presentation/admin/analytics/analytics_screen.dart';
import 'package:flutter/material.dart';

import 'package:chatApp/services/screen/admin/GetUsers.dart';
import 'package:chatApp/services/screen/admin/GetWorkers.dart';
import 'package:chatApp/services/screen/admin/GetOther.dart';
import 'package:chatApp/services/screen/admin/GetTeachers.dart';
 import 'package:chatApp/services/screen/admin/contact_messages_screen.dart';
import 'package:chatApp/services/screen/admin/categoreis.dart';
import 'package:chatApp/services/screen/admin/create_job_screen.dart';
import 'package:chatApp/services/screen/admin/create_job_category_screen.dart';
import 'package:chatApp/services/screen/admin/JobFiltersScreen%20.dart';

import 'package:chatApp/market/presentation/admin/add_category_screen.dart';
import 'package:chatApp/market/presentation/admin/category_screen.dart';

import 'drawer_item.dart';
import 'drawer_section_header.dart';

class AdminDrawer extends StatelessWidget {
  final String adminName;
  final String adminEmail;
  final Widget adminAvatar;

  final VoidCallback onEditProfile;
  final void Function(Widget screen) onNavigate;
  final VoidCallback onLogout;

  const AdminDrawer({
    super.key,
    required this.adminName,
    required this.adminEmail,
    required this.adminAvatar,
    required this.onEditProfile,
    required this.onNavigate,
    required this.onLogout,
  });

  static const Color _primaryColor = Color(0xFF6366F1);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF090E17).withOpacity(0.96),
      surfaceTintColor: Colors.transparent,
      width: 300,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 25,
          sigmaY: 25,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildProfileHeader(),

              Divider(
                color: Colors.white.withOpacity(0.08),
                height: 1,
              ),

              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  children: [
                    const DrawerSectionHeader(
                      title: 'الرئيسية',
                    ),

                    DrawerItem(
                      icon: Icons.dashboard_rounded,
                      title: 'لوحة التحكم',
                      color: _primaryColor,
                      selected: true,
                      onTap: () => Navigator.pop(context),
                    ),

                    const DrawerSectionHeader(
                      title: 'إدارة المستخدمين',
                    ),

                    DrawerItem(
                      icon: Icons.people_alt_rounded,
                      title: 'جميع المستخدمين',
                      color: Colors.blue,
                      onTap: () => onNavigate(Getusers()),
                    ),

                    DrawerItem(
                      icon: Icons.analytics_rounded,
                      title: 'التحليلات',
                      color: Colors.purple,
                      onTap: () => onNavigate(AnalyticsScreen()),
                    ),

                    DrawerItem(
                      icon: Icons.engineering_rounded,
                      title: 'جميع العمال',
                      color: Colors.orange,
                      onTap: () => onNavigate(Getworkers()),
                    ),

                    DrawerItem(
                      icon: Icons.school_rounded,
                      title: 'جميع المعلمين',
                      color: Colors.teal,
                      onTap: () => onNavigate(GetTeachers()),
                    ),

                    DrawerItem(
                      icon: Icons.business_rounded,
                      title: 'أصحاب العمل',
                      color: Colors.green,
                      onTap: () => onNavigate(GetOthers()),
                    ),

                    const DrawerSectionHeader(
                      title: 'إدارة المهن',
                    ),

                    DrawerItem(
                      icon: Icons.add_business_rounded,
                      title: 'إنشاء المهن',
                      color: Colors.cyan,
                      onTap: () => onNavigate(CreateJobScreen()),
                    ),

                    DrawerItem(
                      icon: Icons.category_rounded,
                      title: 'إنشاء فئات المهن',
                      color: Colors.amber,
                      onTap: () => onNavigate(
                        CreateJobCategoryScreen(),
                      ),
                    ),

                    DrawerItem(
                      icon: Icons.list_alt_rounded,
                      title: 'عرض الفئات والمهن',
                      color: Colors.indigo,
                      onTap: () => onNavigate(
                        JobCategoriesScreen(),
                      ),
                    ),

                    DrawerItem(
                      icon: Icons.filter_alt_rounded,
                      title: 'تصفية المهن',
                      color: Colors.deepPurple,
                      onTap: () => onNavigate(
                        JobFiltersScreen(),
                      ),
                    ),

                    const DrawerSectionHeader(
                      title: 'إدارة السوق',
                    ),

                    DrawerItem(
                      icon: Icons.storefront_rounded,
                      title: 'فئات السوق',
                      color: Colors.lightBlue,
                      onTap: () => onNavigate(
                        CategoriesScreen(),
                      ),
                    ),

                    DrawerItem(
                      icon: Icons.add_circle_outline_rounded,
                      title: 'إضافة فئة للسوق',
                      color: Colors.greenAccent,
                      onTap: () => onNavigate(
                        AddCategoryScreen(),
                      ),
                    ),

                    DrawerItem(
                      icon: Icons.report_gmailerrorred_rounded,
                      title: 'البلاغات والشكاوى',
                      color: Colors.redAccent,
                      onTap: () => onNavigate(
                        ContactMessagesScreen(),
                      ),
                    ),
                  ],
                ),
              ),

              Divider(
                color: Colors.white.withOpacity(0.08),
                height: 1,
              ),

              Padding(
                padding: const EdgeInsets.all(12),
                child: DrawerItem(
                  icon: Icons.logout_rounded,
                  title: 'تسجيل الخروج',
                  color: Colors.redAccent,
                  onTap: onLogout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return InkWell(
      onTap: onEditProfile,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            adminAvatar,

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    adminName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    adminEmail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            const Icon(
              Icons.edit_rounded,
              color: Color(0xFF94A3B8),
              size: 17,
            ),
          ],
        ),
      ),
    );
  }
}
