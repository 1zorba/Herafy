
import 'dart:io';

import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/services/dmin_local_service.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/dashboard_stat_card.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chatApp/services/screen/Auth/login.dart';
import 'package:chatApp/services/models/admin/admin_stats.dart';

import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/services/admin_profile_service.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/services/dashboard_service.dart';
 
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/dashboard_background.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/dashboard_error_card.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/dashboard_header.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/dashboard_section_label.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/dashboard_stats_grid.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/drawer/admin_drawer.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/profile/admin_avatar.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/profile/admin_profile_sheet.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/quick_actions.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Dashboard/widgets/system_pulse_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {

  // Services
  final AdminProfileService _profileService = AdminProfileService();
  final AdminLocalService _localService = AdminLocalService();
  final DashboardService _dashboardService = DashboardService();

  Future<AdminStats>? statsFuture;

  String? _token;

  // بيانات المدير
  String _adminName = 'مدير النظام';
  String _adminEmail = 'admin@system.local';
  String? _adminImage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // =========================================================
  // تحميل البيانات
  // =========================================================

  Future<void> _load() async {
    try {
      final adminData = await _localService.getAdminData();
      final token = await _localService.getToken();

      if (!mounted) return;

      setState(() {
        _adminName = adminData['name'] ?? 'محمد الشرعبي';
        _adminEmail = adminData['email'] ?? 'admin@hirafi.com';
        _adminImage = adminData['image'];
        _token = token;
      });

      if (token == null || token.isEmpty) {
        setState(() {
          statsFuture = null;
        });
        return;
      }

      setState(() {
        statsFuture = _dashboardService.getDashboardStats(token);
      });
    } catch (e) {
      debugPrint('Dashboard loading error: $e');
    }
  }

  // =========================================================
  // تسجيل الخروج
  // =========================================================

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (_) => false,
    );
  }

  // =========================================================
  // التنقل
  // =========================================================

  void _navigate(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  void _openDrawerPage(Widget screen) {
    Navigator.pop(context);
    _navigate(screen);
  }

  // =========================================================
  // تعديل الملف الشخصي
  // =========================================================


void _openEditProfileSheet() {
  if (_token == null || _token!.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('انتهت جلسة الدخول، يرجى تسجيل الدخول مجدداً'),
      ),
    );
    return;
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return AdminProfileSheet(
        adminName: _adminName,
        adminEmail: _adminEmail,
        adminImage: _adminImage,

        onSave: (String name, String email, File? image) async {
          final newName = name.trim();
          final newEmail = email.trim();

          if (newName.isEmpty || newEmail.isEmpty) {
            throw Exception('يرجى إدخال الاسم والبريد الإلكتروني');
          }

          final response = await _profileService.updateProfile(
            name: newName,
            email: newEmail,
            token: _token!,
            image: image,
          );

          final user = response['user'] as Map<String, dynamic>;

          if (!mounted) return;

          setState(() {
            _adminName = user['name']?.toString() ?? newName;
            _adminEmail = user['email']?.toString() ?? newEmail;
            _adminImage = user['image_url']?.toString() ?? _adminImage;
          });
        },
      );
    },
  );
}

 

  // =========================================================
  // بناء الواجهة
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),

        drawer: AdminDrawer(
          adminName: _adminName,
          adminEmail: _adminEmail,

          adminAvatar: AdminAvatar(
            size: 48,
            imageUrl: _adminImage,
          ),

          onEditProfile: () {
            Navigator.pop(context);
            _openEditProfileSheet();
          },

          onNavigate: _openDrawerPage,
          onLogout: _handleLogout,
        ),

        body: Stack(
          children: [
            const DashboardBackground(),

            SafeArea(
              child: RefreshIndicator(
                color: const Color(0xFF38BDF8),
                backgroundColor: const Color(0xFF0F172A),
                onRefresh: _load,

                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),

                  slivers: [
                    DashboardHeader(
                      adminName: _adminName,
                      adminEmail: _adminEmail,
                      onEditProfile: _openEditProfileSheet,
                      onRefresh: _load,
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                        ),

                        child: FutureBuilder<AdminStats>(
                          future: statsFuture,

                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                    ConnectionState.waiting ||
                                statsFuture == null) {
                              return const Padding(
                                padding: EdgeInsets.only(top: 160),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF38BDF8),
                                  ),
                                ),
                              );
                            }

                            if (snapshot.hasError) {
                              return DashboardErrorCard(
                                error: snapshot.error.toString(),
                                onRetry: _load,
                              );
                            }

                            if (!snapshot.hasData) {
                              return const Center(
                                child: Text(
                                  'لا تتوفر إحصائيات',
                                  style: TextStyle(
                                    color: Colors.white54,
                                  ),
                                ),
                              );
                            }

                            return _dashboardBody(snapshot.data!);
                          },
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 36),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // محتوى لوحة التحكم
  // =========================================================

  Widget _dashboardBody(AdminStats stats) {
    final total =
        stats.usersCount +
        stats.messagesCount +
        stats.conversationsCount +
        stats.workersCount +
        stats.CategoriesCount +
        stats.TeachersCount +
        stats.employersCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SystemPulseCard(total: total),

        const SizedBox(height: 24),

        const DashboardSectionLabel(
          title: 'الإجراءات السريعة',
        ),

        const SizedBox(height: 12),

        QuickActions(
          onNavigate: _navigate,
        ),

        const SizedBox(height: 26),

        const DashboardSectionLabel(
          title: 'المؤشرات الرئيسية (اضغط للانتقال)',
        ),

        const SizedBox(height: 14),

        DashboardStatsGrid(
          stats: stats,
          onNavigate: _navigate,
        ),
      ],
    );
  }
}
