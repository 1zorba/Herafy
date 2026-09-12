import 'package:chatApp/data/jobs_data.dart';
import 'package:chatApp/screen/admin/GetOther.dart';
import 'package:chatApp/screen/admin/GetTeachers.dart';
import 'package:chatApp/screen/admin/GetUsers.dart';
import 'package:chatApp/screen/admin/GetWorkers.dart';
import 'package:chatApp/screen/admin/JobFiltersScreen%20.dart';
import 'package:chatApp/screen/admin/admin_service.dart';
import 'package:chatApp/screen/admin/admin_stats.dart';
import 'package:chatApp/screen/admin/categoreis.dart';
import 'package:chatApp/screen/admin/contact_messages_screen.dart';
import 'package:chatApp/screen/admin/create_job_category_screen.dart';
import 'package:chatApp/screen/admin/create_job_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const primary = Color(0xFF6366F1);
  static const secondary = Color(0xFF4F46E5);
  static const bg = Color(0xFFF7F7FC);
  static const dark = Color(0xFF18181B);
  static const grey = Color(0xFF71717A);

  final AdminService service = AdminService();
  Future<AdminStats>? statsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return;

    AdminService.token = token;

    setState(() {
      statsFuture = service.getStats();
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');

    if (!mounted) return;

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تسجيل الخروج'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // اربط هنا صفحة تسجيل الدخول الخاصة بك
  }

  void _openSection(String title, Widget page) {
    Navigator.pop(context);

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        drawer: _drawer(),
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: dark),
          title: const Text(
            'لوحة التحكم',
            style: TextStyle(color: dark, fontWeight: FontWeight.w900),
          ),
          actions: [
            IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: FutureBuilder<AdminStats>(
          future: statsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting ||
                statsFuture == null) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
            }

            if (snapshot.hasError) {
              return _error(snapshot.error.toString());
            }

            if (!snapshot.hasData) {
              return const Center(child: Text('لا توجد بيانات حالياً'));
            }

            return _dashboard(snapshot.data!);
          },
        ),
      ),
    );
  }

  // =========================================================
  // DRAWER
  // =========================================================

  Widget _drawer() {
    return Drawer(
      backgroundColor: Colors.white,
      width: 310,
      child: SafeArea(
        child: Column(
          children: [
            _adminProfile(),

            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _section('الرئيسية'),

                  _item(
                    Icons.dashboard_rounded,
                    'لوحة التحكم',
                    selected: true,
                    onTap: () => Navigator.pop(context),
                  ),

                  _item(
                    Icons.analytics_rounded,
                    'الإحصائيات',
                    onTap: () =>
                        _openSection('الإحصائيات', AdminDashboardScreen()),
                  ),

                  const SizedBox(height: 12),

                  _section('إدارة المستخدمين'),

                  _item(
                    Icons.people_alt_rounded,
                    'جميع المستخدمين',
                    onTap: () => _openSection('المستخدمين', Getusers()),
                  ),

                  _item(
                    Icons.engineering_rounded,
                    'جميع العمال',
                    onTap: () => _openSection('العمال', Getworkers()),
                  ),

                  _item(
                    Icons.school_rounded,
                    'جميع المعلمين',
                    onTap: () => _openSection('المعلمين', GetTeachers()),
                  ),

                  _item(
                    Icons.business_center_rounded,
                    'أصحاب العمل',
                    onTap: () => _openSection('أصحاب العمل', GetOthers()),
                  ),

                  const SizedBox(height: 12),

                  _section('إدارة التطبيق'),

                  _item(
                    Icons.chat_bubble_rounded,
                    'انشاء فئات',
                    onTap: () =>
                        _openSection('الفئات', CreateJobCategoryScreen()),
                  ),
                  _item(
                    Icons.chat_bubble_rounded,
                    'عرض فئات',
                    onTap: () =>
                        _openSection('عرض الفئات', JobCategoriesScreen()),
                  ),
                  _item(
                    Icons.person,
                    'عرض المهن',
                    onTap: () =>
                        _openSection('عرض المهن', JobFiltersScreen()),
                  ),
                  _item(
                    Icons.work,
                    'انشاء المهن',
                    onTap: () =>
                        _openSection('عرض المهن', CreateJobScreen()),
                  ),

                  _item(
                    Icons.message_rounded,
                    'الرسائل',
                    onTap: () =>
                        _openSection('الرسائل', AdminDashboardScreen()),
                  ),

                  _item(
                    Icons.notifications_rounded,
                    'الإشعارات',
                    onTap: () =>
                        _openSection('الإشعارات', AdminDashboardScreen()),
                  ),

                  _item(
                    Icons.report_problem_rounded,
                    'البلاغات والشكاوى',
                    onTap: () =>
                        _openSection('البلاغات', ContactMessagesScreen()),
                  ),

                  _item(
                    Icons.settings_rounded,
                    'إعدادات النظام',
                    onTap: () =>
                        _openSection('الإعدادات', AdminDashboardScreen()),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            _item(
              Icons.logout_rounded,
              'تسجيل الخروج',
              color: Colors.redAccent,
              onTap: _logout,
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _adminProfile() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [secondary, primary],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(.25),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.16),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(.3)),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 31,
            ),
          ),

          const SizedBox(width: 13),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مدير النظام',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Administrator',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),

          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: Color(0xFF86EFAC),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 7),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFA1A1AA),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _item(
    IconData icon,
    String title, {
    required VoidCallback onTap,
    bool selected = false,
    Color? color,
  }) {
    final itemColor = color ?? (selected ? primary : dark);

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: selected ? primary.withOpacity(.09) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, size: 21, color: itemColor),
        title: Text(
          title,
          style: TextStyle(
            color: itemColor,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
          ),
        ),
        trailing: selected
            ? const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 12,
                color: primary,
              )
            : null,
      ),
    );
  }

  // =========================================================
  // DASHBOARD
  // =========================================================

  Widget _dashboard(AdminStats s) {
    
    final cards = [
      ['المستخدمون', s.usersCount, Icons.people_alt_rounded, primary],
      [
        'الرسائل',
        s.messagesCount,
        Icons.message_rounded,
        const Color(0xFF06B6D4),
      ],
      ['المحادثات', s.CategoriesCount, Icons.category, const Color(0xFFF59E0B)],
      [
        'العمال',
        s.workersCount,
        Icons.engineering_rounded,
        const Color(0xFF8B5CF6),
      ],
      [' الفئات', s.CategoriesCount, Icons.category, const Color(0xFF10B981)],
      [
        'أصحاب العمل',
        s.employersCount,
        Icons.business_rounded,
        const Color.fromARGB(255, 155, 135, 129),
      ],
    ];

    return RefreshIndicator(
      color: primary,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          _hero(),

          const SizedBox(height: 25),

          const Text(
            'نظرة عامة',
            style: TextStyle(
              color: dark,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'إحصائيات التطبيق في الوقت الحالي',
            style: TextStyle(color: grey, fontSize: 11),
          ),

          const SizedBox(height: 17),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.08,
            ),
            itemBuilder: (_, i) {
              final item = cards[i];

              return _card(
                item[0] as String,
                item[1] as int,
                item[2] as IconData,
                item[3] as Color,
              );
            },
          ),

          const SizedBox(height: 15),

          _total(s),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [secondary, primary],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(.25),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(left: -35, top: -50, child: _bubble(120)),
          Positioned(right: -40, bottom: -60, child: _bubble(140)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(height: 15),
              const Text(
                'مرحباً بك، مدير النظام 👋',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'راقب منصتك، المستخدمين، العمال\nوالرسائل من مكان واحد.',
                style: TextStyle(
                  color: Colors.white.withOpacity(.78),
                  height: 1.6,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bubble(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(.06),
      ),
    );
  }

  Widget _card(String title, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.035),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withOpacity(.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),

          const Spacer(),

          Text(
            title,
            style: const TextStyle(
              color: grey,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            '$count',
            style: const TextStyle(
              color: dark,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _total(AdminStats s) {
    final total =
        s.usersCount +
        s.messagesCount +
        s.conversationsCount +
        s.workersCount +
        s.CategoriesCount +
        s.employersCount;

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: primary.withOpacity(.10),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.insights_rounded, color: primary),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إجمالي البيانات',
                  style: TextStyle(
                    color: dark,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'مجموع البيانات الظاهرة في لوحة التحكم',
                  style: TextStyle(color: grey, fontSize: 10),
                ),
              ],
            ),
          ),
          Text(
            '$total',
            style: const TextStyle(
              color: primary,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _error(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 50,
            ),
            const SizedBox(height: 15),
            const Text(
              'تعذر تحميل البيانات',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: grey, fontSize: 11),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
