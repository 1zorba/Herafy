import 'dart:ui';
import 'package:chatApp/market/presentation/admin/analytics/analytics_screen.dart';
import 'package:chatApp/services/screen/Auth/login.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

// استيرادات المشروع
import 'package:chatApp/market/constance/colors.dart';
import 'package:chatApp/market/presentation/admin/add_category_screen.dart';
import 'package:chatApp/market/presentation/admin/category_screen.dart';
import 'package:chatApp/services/data/services/admin_service.dart';
import 'package:chatApp/services/models/admin/admin_stats.dart';
import 'package:chatApp/services/screen/admin/GetOther.dart';
import 'package:chatApp/services/screen/admin/GetTeachers.dart';
import 'package:chatApp/services/screen/admin/GetUsers.dart';
import 'package:chatApp/services/screen/admin/GetWorkers.dart';
import 'package:chatApp/services/screen/admin/JobFiltersScreen%20.dart';
import 'package:chatApp/services/screen/admin/categoreis.dart';
import 'package:chatApp/services/screen/admin/contact_messages_screen.dart';
import 'package:chatApp/services/screen/admin/create_job_category_screen.dart';
import 'package:chatApp/services/screen/admin/create_job_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminService service = AdminService();
  Future<AdminStats>? statsFuture;

  // بيانات حساب المشرف المسترجعة
  String _adminName = 'مدير النظام';
  String _adminEmail = 'admin@system.local';
  String? _adminImage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    // مفتاح التوكن الافتراضي
    final token = prefs.getString('token') ?? prefs.getString('توكين');

    // جلب بيانات المشرف المحفوظة
    setState(() {
      _adminName =
          prefs.getString('admin_name') ??
          prefs.getString('name') ??
          'محمد الشرعبي';
      _adminEmail =
          prefs.getString('admin_email') ??
          prefs.getString('email') ??
          'admin@hirafi.com';
      _adminImage =
          prefs.getString('admin_image') ??
          prefs.getString('image_url') ??
          prefs.getString('image');
    });

    if (token == null) return;

    AdminService.token = token;

    setState(() {
      statsFuture = service.getStats();
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('توكين');

    if (!mounted) return;

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Iconsax.logout, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text(
              'تم تسجيل الخروج بنجاح',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF090D16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _navigate(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _openDrawerPage(Widget screen) {
    Navigator.pop(context);
    _navigate(screen);
  }

  // =========================================================
  // نافذة تصميم تعديل البروفايل (Profile Edit Sheet UI)
  // =========================================================

  void _openEditProfileSheet() {
    final nameController = TextEditingController(text: _adminName);
    final emailController = TextEditingController(text: _adminEmail);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B111E).withOpacity(0.96),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'تعديل ملف المدير',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            InkWell(
                              onTap: () => Navigator.pop(ctx),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Iconsax.close_circle,
                                  size: 18,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: Stack(
                            children: [
                              _buildAvatarWidget(
                                size: 86,
                                imageUrl: _adminImage,
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF38BDF8),
                                        Color(0xFF0284C7),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF38BDF8,
                                        ).withOpacity(0.35),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Iconsax.camera,
                                    size: 16,
                                    color: Color(0xFF080C14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildSheetTextField(
                          controller: nameController,
                          label: 'الاسم الكامل',
                          icon: Iconsax.user,
                        ),
                        const SizedBox(height: 16),
                        _buildSheetTextField(
                          controller: emailController,
                          label: 'البريد الإلكتروني',
                          icon: Iconsax.sms,
                        ),
                        const SizedBox(height: 16),
                        _buildSheetTextField(
                          controller: TextEditingController(
                            text: '••••••••••••',
                          ),
                          label: 'كلمة المرور الجديدة',
                          icon: Iconsax.lock,
                          obscure: true,
                        ),
                        const SizedBox(height: 26),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () async {
                                final prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.setString(
                                  'admin_name',
                                  nameController.text.trim(),
                                );
                                await prefs.setString(
                                  'admin_email',
                                  emailController.text.trim(),
                                );

                                setState(() {
                                  _adminName = nameController.text.trim();
                                  _adminEmail = emailController.text.trim();
                                });

                                if (!mounted) return;
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'تم حفظ التعديلات بنجاح',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: const Color(0xFF10B981),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF38BDF8),
                                      Color(0xFF0284C7),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF38BDF8,
                                      ).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Iconsax.tick_circle,
                                      color: Color(0xFF080C14),
                                      size: 19,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'حفظ التغييرات',
                                      style: TextStyle(
                                        color: Color(0xFF080C14),
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSheetTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.09)),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            style: const TextStyle(color: Colors.white, fontSize: 13.5),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF38BDF8), size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // بناء الواجهة الرئيسية
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),
        drawer: _modernGlassDrawer(),
        body: Stack(
          children: [
            _ambientGradients(),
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
                    _glassHeader(),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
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
                              return _errorCard(snapshot.error.toString());
                            }

                            if (!snapshot.hasData) {
                              return const Center(
                                child: Text(
                                  'لا تتوفر إحصائيات',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              );
                            }

                            return _dashboardBody(snapshot.data!);
                          },
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 36)),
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
  // رأس الصفحة العائم
  // =========================================================

  Widget _glassHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Builder(
              builder: (ctx) => _iconGlassButton(
                icon: Iconsax.menu_1,
                onTap: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            InkWell(
              onTap: _openEditProfileSheet,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _adminName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Iconsax.edit_2,
                          size: 14,
                          color: Color(0xFF38BDF8),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _adminEmail,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _iconGlassButton(icon: Iconsax.refresh_2, onTap: _load),
          ],
        ),
      ),
    );
  }

  Widget _iconGlassButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // المحتوى والإحصائيات
  // =========================================================

  Widget _dashboardBody(AdminStats s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _systemPulseCard(s),
        const SizedBox(height: 24),
        _sectionLabel('الإجراءات السريعة'),
        const SizedBox(height: 12),
        _quickActionGrid(),
        const SizedBox(height: 26),
        _sectionLabel('المؤشرات الرئيسية (اضغط للانتقال)'),
        const SizedBox(height: 14),
        _statsGrid(s),
      ],
    );
  }

  Widget _sectionLabel(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 14,
          decoration: BoxDecoration(
            color: const Color(0xFF38BDF8),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _systemPulseCard(AdminStats s) {
    final total =
        s.usersCount +
        s.messagesCount +
        s.conversationsCount +
        s.workersCount +
        s.CategoriesCount +
        s.employersCount;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.08),
                Colors.white.withOpacity(0.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.14)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.activity,
                            color: Color(0xFF38BDF8),
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'النظام متصل ونشط',
                            style: TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'إجمالي مدخلات النظام',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF38BDF8).withOpacity(0.35),
                  ),
                ),
                child: const Icon(
                  Iconsax.chart_21,
                  color: Color(0xFF38BDF8),
                  size: 26,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActionGrid() {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Iconsax.briefcase,
            label: 'إنشاء مهنة',
            onTap: () => _navigate(CreateJobScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionButton(
            icon: Iconsax.folder_add,
            label: 'إضافة فئة',
            onTap: () => _navigate(AddCategoryScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionButton(
            icon: Iconsax.shop,
            label: 'فئات السوق',
            onTap: () => _navigate(CategoriesScreen()),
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

  Widget _statsGrid(AdminStats s) {
    final items = [
      {
        'title': 'المستخدمون',
        'count': s.usersCount,
        'icon': Iconsax.people,
        'glow': const Color(0xFF38BDF8),
        'target': Getusers(),
      },
      {
        'title': 'العمال',
        'count': s.workersCount,
        'icon': Iconsax.user_cirlce_add,
        'glow': const Color(0xFFA855F7),
        'target': Getworkers(),
      },
      {
        'title': 'أصحاب العمل',
        'count': s.employersCount,
        'icon': Iconsax.buildings,
        'glow': const Color(0xFF34D399),
        'target': GetOthers(),
      },
      {
        'title': 'المعلمون',
        'count': 0,
        'icon': Iconsax.teacher,
        'glow': const Color(0xFFFBBF24),
        'target': GetTeachers(),
      },
      {
        'title': 'البلاغات والرسائل',
        'count': s.messagesCount,
        'icon': Iconsax.message_question,
        'glow': const Color(0xFFF43F5E),
        'target': ContactMessagesScreen(),
      },
      {
        'title': 'الفئات والمهن',
        'count': s.CategoriesCount,
        'icon': Iconsax.category,
        'glow': const Color(0xFF818CF8),
        'target': JobCategoriesScreen(),
      },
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
      itemBuilder: (context, i) {
        final it = items[i];
        final glowColor = it['glow'] as Color;

        return ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _navigate(it['target'] as Widget),
                borderRadius: BorderRadius.circular(18),
                splashColor: glowColor.withOpacity(0.15),
                highlightColor: glowColor.withOpacity(0.08),
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: glowColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: glowColor.withOpacity(0.25),
                              ),
                            ),
                            child: Icon(
                              it['icon'] as IconData,
                              color: glowColor,
                              size: 19,
                            ),
                          ),
                          Icon(
                            Iconsax.arrow_circle_left,
                            size: 16,
                            color: Colors.white.withOpacity(0.25),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            it['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${it['count']}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // القائمة الجانبية المحسنة (Drawer مع أيقونات ملونة وخطوط بارزة)
  // =========================================================

  Widget _modernGlassDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF090E17).withOpacity(0.96),
      surfaceTintColor: Colors.transparent,
      width: 300,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: SafeArea(
          child: Column(
            children: [
              // بطاقة بيانات المشرف مع إمكانية الضغط للتعديل
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _openEditProfileSheet();
                },
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      _buildAvatarWidget(size: 48, imageUrl: _adminImage),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _adminName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Iconsax.edit_2,
                                  size: 13,
                                  color: Color(0xFF38BDF8),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _adminEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(color: Colors.white10, height: 1),

              // عناصر القائمة الجانبية مع ألوان وأيقونات واضحة
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  children: [
                    _drawerSectionHeader('الرئيسية'),
                    _drawerItem(
                      icon: Iconsax.element_4,
                      title: 'لوحة التحكم',
                      color: const Color(0xFF38BDF8),
                      selected: true,
                      onTap: () => Navigator.pop(context),
                    ),

                    const SizedBox(height: 10),
                    _drawerSectionHeader('إدارة المستخدمين'),
                    _drawerItem(
                      icon: Iconsax.people,
                      title: 'جميع المستخدمين',
                      color: const Color(0xFF38BDF8),
                      onTap: () => _openDrawerPage(Getusers()),
                    ),
                    _drawerItem(
                      icon: Iconsax.android,
                      title: 'التحليلات',
                      color: const Color(0xFF38BDF8),
                      onTap: () => _openDrawerPage(AnalyticsScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.user_cirlce_add,
                      title: 'جميع العمال',
                      color: const Color(0xFFA855F7),
                      onTap: () => _openDrawerPage(Getworkers()),
                    ),
                    _drawerItem(
                      icon: Iconsax.teacher,
                      title: 'جميع المعلمين',
                      color: const Color(0xFFFBBF24),
                      onTap: () => _openDrawerPage(GetTeachers()),
                    ),
                    _drawerItem(
                      icon: Iconsax.buildings,
                      title: 'أصحاب العمل',
                      color: const Color(0xFF34D399),
                      onTap: () => _openDrawerPage(GetOthers()),
                    ),

                    const SizedBox(height: 10),
                    _drawerSectionHeader('إدارة المهن '),
                    _drawerItem(
                      icon: Iconsax.briefcase,
                      title: 'إنشاء المهن',
                      color: const Color(0xFFFB7185),
                      onTap: () => _openDrawerPage(CreateJobScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.folder_add,
                      title: 'إنشاء فئات المهن',
                      color: const Color(0xFFF472B6),
                      onTap: () => _openDrawerPage(CreateJobCategoryScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.category,
                      title: 'عرض الفئات والمهن',
                      color: const Color(0xFF818CF8),
                      onTap: () => _openDrawerPage(JobCategoriesScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.filter,
                      title: 'تصفية المهن',
                      color: const Color(0xFF2DD4BF),
                      onTap: () => _openDrawerPage(JobFiltersScreen()),
                    ),
                    _drawerSectionHeader('إدارةالسوق'),

                    _drawerItem(
                      icon: Iconsax.shop,
                      title: 'فئات السوق',
                      color: const Color(0xFFF59E0B),
                      onTap: () => _openDrawerPage(CategoriesScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.box_add,
                      title: 'إضافة فئة للسوق',
                      color: const Color(0xFF10B981),
                      onTap: () => _openDrawerPage(AddCategoryScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.message_question,
                      title: 'البلاغات والشكاوى',
                      color: const Color(0xFFF43F5E),
                      onTap: () => _openDrawerPage(ContactMessagesScreen()),
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white10, height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: _drawerItem(
                  icon: Iconsax.logout,
                  title: 'تسجيل الخروج',
                  color: const Color(0xFFF43F5E),
                  onTap: () async {
                    _handleLogout();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: selected ? color.withOpacity(0.12) : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            splashColor: color.withOpacity(0.15),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(selected ? 0.25 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withOpacity(0.25)),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFFE2E8F0),
                        fontSize: 13.5,
                        fontWeight: selected
                            ? FontWeight.w900
                            : FontWeight.w700,
                      ),
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // ودجت عرض صورة الحساب (Avatar)
  // =========================================================

  Widget _buildAvatarWidget({required double size, String? imageUrl}) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF38BDF8),
            const Color(0xFFA855F7).withOpacity(0.7),
          ],
        ),
      ),
      child: ClipOval(
        child: imageUrl != null && imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _avatarFallback(size),
              )
            : _avatarFallback(size),
      ),
    );
  }

  Widget _avatarFallback(double size) {
    return Container(
      color: const Color(0xFF0F172A),
      child: Icon(
        Iconsax.user,
        color: const Color(0xFF38BDF8),
        size: size * 0.48,
      ),
    );
  }

  // =========================================================
  // هالات التوهج الخلفية
  // =========================================================

  Widget _ambientGradients() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 260,
              left: -70,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withOpacity(0.09),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 10,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF34D399).withOpacity(0.08),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorCard(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              const Icon(
                Iconsax.info_circle,
                color: Color(0xFFF43F5E),
                size: 36,
              ),
              const SizedBox(height: 10),
              const Text(
                'تعذر تحميل البيانات',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Iconsax.refresh, size: 16),
                label: const Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF38BDF8),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
