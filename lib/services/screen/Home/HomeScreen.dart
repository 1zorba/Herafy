import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chatApp/market/presentation/home/screens/types/market_home_screen.dart';
import 'package:chatApp/market/presentation/home/screens/listings/create_listing_screen.dart';
import 'package:chatApp/services/data/jobs_data.dart';
import 'package:chatApp/services/models/job_category.dart';
import 'package:chatApp/services/pages/aboutUs.dart';
import 'package:chatApp/services/pages/contact.dart';
import 'package:chatApp/services/pages/help.dart';
import 'package:chatApp/services/screen/Auth/clients/profile.dart';
import 'package:chatApp/services/screen/Auth/login.dart';
import 'package:chatApp/services/screen/Home/ProfessionUsersScreen.dart';
import 'package:chatApp/services/screen/Home/conversations_screen.dart';
import 'package:chatApp/services/screen/Home/my_job_requests_screen.dart..dart';
import 'package:chatApp/services/screen/Home/sent_requests_screen.dart';
import 'package:chatApp/services/screen/Home/widgets/custom_bottom_nav.dart';
import 'package:chatApp/services/widgets/job_grid.dart';

class JobListingsScreen extends StatefulWidget {
  const JobListingsScreen({super.key});

  @override
  State<JobListingsScreen> createState() => _JobListingsScreenState();
}

class _JobListingsScreenState extends State<JobListingsScreen> {
  int _currentIndex = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // خيار نمط العرض: إما بطاقات (شبكة) أو قائمة طولية كاملة
  bool _isGridView = true;

  List<JobCategory> _jobCategories = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<JobCategory> get _filteredJobs {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _jobCategories;
    return _jobCategories
        .where((job) => job.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadJobCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadJobCategories() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final jobs = await getJobCategories();
      if (!mounted) return;
      setState(() {
        _jobCategories = jobs;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<int?> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  void _openProfessionScreen(JobCategory jobCategory) async {
    HapticFeedback.lightImpact();
    final currentUserId = await _getCurrentUserId();
    if (!mounted) return;

    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Iconsax.info_circle, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('يرجى تسجيل الدخول أولاً لتصفح المتخصصين'),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFF43F5E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfessionUsersScreen(
          categoryId: jobCategory.id,
          professionTitle: jobCategory.name,
          currentUserId: currentUserId,
        ),
      ),
    );
  }

  void _openMarket() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MarketCategoriesScreen()),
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

  void _openPage(Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),
        drawer: _buildDrawer(),
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: NestedScrollView(
                physics: const BouncingScrollPhysics(),
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    _buildSliverHeader(),
                    SliverToBoxAdapter(child: _buildInteractiveHeroBanner()),
                    SliverToBoxAdapter(child: _buildSectionHeading()),
                  ];
                },
                body: _buildJobsContent(),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  // ============================================================
  // Glass Sliver Header with Integrated Search
  // ============================================================

  Widget _buildSliverHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
        child: Column(
          children: [
            Row(
              children: [
                Builder(
                  builder: (context) => _glassCircleButton(
                    icon: Iconsax.menu_1,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Scaffold.of(context).openDrawer();
                    },
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'منصة حرفي الموحدة',
                            style: TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Iconsax.verify,
                            color: Color(0xFF38BDF8),
                            size: 14,
                          ),
                        ],
                      ),
                      Text(
                        'استكشف وتواصل مع المهنيين',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                _glassCircleButton(
                  icon: Iconsax.notification,
                  onTap: () {},
                  badge: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildModernSearchBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildModernSearchBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.09)),
          ),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(
              fontSize: 13.5,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: 'ابحث عن نجار، سباك، كهربائي، مهندس...',
              hintStyle: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12.5,
              ),
              prefixIcon: const Icon(
                Iconsax.search_normal_1,
                color: Color(0xFF38BDF8),
                size: 19,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Iconsax.close_circle,
                        size: 18,
                        color: Color(0xFF94A3B8),
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Promotional Glass Banner (Market Preview)
  // ============================================================

  Widget _buildInteractiveHeroBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF38BDF8).withOpacity(0.12),
                  Colors.white.withOpacity(0.02),
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF38BDF8).withOpacity(0.28),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF38BDF8).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF38BDF8).withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Iconsax.shop,
                    color: Color(0xFF38BDF8),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سوق حرفي المفتوح (الحراج)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'بيع، اشترِ، وتصفح أحدث عروض ومعدات الفنيين',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _openMarket,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'تصفح',
                          style: TextStyle(
                            color: Color(0xFF080C14),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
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
    );
  }

  // ============================================================
  // Section Heading مع زر التبديل بين Grid و List
  // ============================================================

  Widget _buildSectionHeading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 15,
            decoration: BoxDecoration(
              color: const Color(0xFF38BDF8),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'جميع التخصصات المهنية',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const Spacer(),

          // زر التبديل بين نمط البطاقات ونمط القائمة
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.09)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildViewToggleOption(
                      icon: Iconsax.grid_1,
                      isSelected: _isGridView,
                      tooltip: 'عرض كشبكة بطاقات',
                      onTap: () {
                        if (!_isGridView) {
                          HapticFeedback.selectionClick();
                          setState(() => _isGridView = true);
                        }
                      },
                    ),
                    const SizedBox(width: 3),
                    _buildViewToggleOption(
                      icon: Iconsax.row_vertical,
                      isSelected: !_isGridView,
                      tooltip: 'عرض كقائمة كاملة',
                      onTap: () {
                        if (_isGridView) {
                          HapticFeedback.selectionClick();
                          setState(() => _isGridView = false);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          if (!_isLoading && _jobCategories.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Text(
                '${_filteredJobs.length} تخصص',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF38BDF8),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildViewToggleOption({
    required IconData icon,
    required bool isSelected,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF38BDF8) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF38BDF8).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Icon(
            icon,
            size: 16,
            color: isSelected
                ? const Color(0xFF070B12)
                : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Jobs Content Handlers (عرض كروت أو قائمة)
  // ============================================================

  Widget _buildJobsContent() {
    if (_isLoading) {
      return const _StatePanel(
        icon: Iconsax.timer_1,
        title: 'نجهز قائمة التخصصات',
        subtitle: 'لحظات وسنكون جاهزين لعرض أمهر الحرفيين',
        loading: true,
      );
    }

    if (_errorMessage != null) {
      return _StatePanel(
        icon: Iconsax.wifi_square,
        title: 'تعذر الاتصال بالخادم',
        subtitle: 'تحقق من اتصال هاتفك بالإنترنت ثم أعد المحاولة',
        actionLabel: 'إعادة المحاولة',
        onAction: _loadJobCategories,
        color: const Color(0xFFF43F5E),
      );
    }

    if (_jobCategories.isEmpty) {
      return _StatePanel(
        icon: Iconsax.folder_cross,
        title: 'لا توجد مهن مسجلة',
        subtitle: 'سيتم إضافة مهن وتخصصات جديدة قريباً',
        actionLabel: 'تحديث القائمة',
        onAction: _loadJobCategories,
      );
    }

    if (_filteredJobs.isEmpty) {
      return _StatePanel(
        icon: Iconsax.search_status,
        title: 'لم يتم العثور على نتائج',
        subtitle: 'تأكد من كتابة اسم المهنة بشكل صحيح أو تصفح الكل',
        actionLabel: 'مسح البحث',
        onAction: () {
          _searchController.clear();
          setState(() => _searchQuery = '');
        },
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF38BDF8),
      backgroundColor: const Color(0xFF0F172A),
      strokeWidth: 2.2,
      onRefresh: _loadJobCategories,
      child: _isGridView
          ? JobGrid(jobCategories: _filteredJobs)
          : _buildFullJobsListView(),
    );
  }

  // ============================================================
  // نمط العرض كقائمة كاملة (Full List Mode)
  // ============================================================

  Widget _buildFullJobsListView() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
      itemCount: _filteredJobs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final job = _filteredJobs[index];
        return _JobCategoryListTile(
          category: job,
          index: index,
          onTap: () => _openProfessionScreen(job),
        );
      },
    );
  }

  // ============================================================
  // Bottom Navigation
  // ============================================================

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF080C14).withOpacity(0.95),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: SafeArea(
        top: false,
        child: CustomBottomNav(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() => _currentIndex = index);
            if (index == 1) _openMarket();
          },
        ),
      ),
    );
  }

  // ============================================================
  // Modern Glass Drawer
  // ============================================================

  Widget _buildDrawer() {
    return Drawer(
      width: 295,
      backgroundColor: const Color(0xFF0B111E).withOpacity(0.96),
      surfaceTintColor: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: SafeArea(
          child: FutureBuilder<String?>(
            future: SharedPreferences.getInstance().then(
              (prefs) => prefs.getString('user_role'),
            ),
            builder: (context, snapshot) {
              final userRole = snapshot.data;
              return Column(
                children: [
                  _buildDrawerHeaderModern(),
                  const Divider(color: Colors.white10, height: 1),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        const _DrawerCategoryTitle(
                          title: 'لوحة التحكم والحساب',
                        ),
                        _DrawerActionItem(
                          icon: Iconsax.user_edit,
                          title: 'الملف الشخصي',
                          subtitle: 'بيانات الحساب الشخصية',
                          accentColor: const Color(0xFF38BDF8),
                          onTap: () => _openPage(ProfileScreen()),
                        ),
                        if (snapshot.connectionState == ConnectionState.waiting)
                          const _DrawerLoadingItem()
                        else if (userRole == 'worker' || userRole == 'teacher')
                          _DrawerActionItem(
                            icon: Iconsax.direct_inbox,
                            title: 'طلبات العمل الواردة',
                            subtitle: 'مراجعة وقبول طلبات العملاء',
                            accentColor: const Color(0xFF10B981),
                            onTap: () => _openPage(const MyJobRequestsScreen()),
                          )
                        else if (userRole == 'employee')
                          _DrawerActionItem(
                            icon: Iconsax.direct_send,
                            title: 'طلباتي المرسلة',
                            subtitle: 'متابعة الطلبات المفتوحة',
                            accentColor: const Color(0xFFFBBF24),
                            onTap: () => _openPage(const SentRequestsScreen()),
                          ),
                        _DrawerActionItem(
                          icon: Iconsax.messages_2,
                          title: 'صندوق المحادثات',
                          subtitle: 'الدردشة الفورية مع المهنيين',
                          accentColor: const Color(0xFF818CF8),
                          onTap: () => _openPage(ConversationsScreen()),
                        ),
                        const _DrawerCategoryTitle(title: 'السوق والخدمات'),
                        _DrawerActionItem(
                          icon: Iconsax.shop_add,
                          title: 'إضافة إعلان في الحراج',
                          subtitle: 'اعرض سلعك ومنتجاتك المهنية',
                          accentColor: const Color(0xFF2DD4BF),
                          onTap: () => _openPage(CreateListingScreen()),
                        ),
                        const _DrawerCategoryTitle(title: 'الدعم والمساعدة'),
                        _DrawerActionItem(
                          icon: Iconsax.call_calling,
                          title: 'تواصل معنا',
                          subtitle: 'مركز الدعم والملاحظات',
                          accentColor: const Color(0xFF0D9488),
                          onTap: () => _openPage(ContactUsScreen()),
                        ),
                        _DrawerActionItem(
                          icon: Iconsax.info_circle,
                          title: 'عن التطبيق',
                          subtitle: 'رؤية المنصة والترخيص',
                          accentColor: const Color(0xFFA855F7),
                          onTap: () => _openPage(const AboutScreen()),
                        ),
                        _DrawerActionItem(
                          icon: Iconsax.message_question,
                          title: 'الأسئلة الشائعة',
                          subtitle: 'مركز المساعدة السريع',
                          accentColor: const Color(0xFFF59E0B),
                          onTap: () => _openPage(const HelpScreen()),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white10, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: _DrawerActionItem(
                      icon: Iconsax.logout,
                      title: 'تسجيل الخروج',
                      subtitle: 'إنهاء الجلسة الحالية',
                      accentColor: const Color(0xFFF43F5E),
                      isDestructive: true,
                      onTap: _handleLogout,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerHeaderModern() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
            ),
            child: const ClipOval(
              child: Image(
                image: AssetImage('images/logo/logo3.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'منصة حرفي',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'المنصة الشاملة للفنيين والحرفيين',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    bool badge = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              if (badge)
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF38BDF8),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ambientBackgroundGradients() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 300,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 10,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF34D399).withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// عنصر القائمة الطولية الزجاجي (Full List Item Component)
// ============================================================

class _JobCategoryListTile extends StatelessWidget {
  final JobCategory category;
  final int index;
  final VoidCallback onTap;

  const _JobCategoryListTile({
    required this.category,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getCategoryPalette(category.name);

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 220 + (index * 35)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              splashColor: colors.first.withOpacity(0.12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.035),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Row(
                  children: [
                    // أيقونة / صورة الفئة
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: colors.first.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colors.first.withOpacity(0.3),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: category.imageUrl.isNotEmpty
                          ? Image.network(
                              category.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                _getCategoryIcon(category.name),
                                color: colors.first,
                                size: 24,
                              ),
                            )
                          : Icon(
                              _getCategoryIcon(category.name),
                              color: colors.first,
                              size: 24,
                            ),
                    ),

                    const SizedBox(width: 14),

                    // تفاصيل المهنة
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  category.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.first.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '#${category.id}',
                                  style: TextStyle(
                                    color: colors.first,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF22C55E),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'حرفيون متاحون للحجز المباشر',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // زر الاستعراض
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'تصفح',
                            style: TextStyle(
                              color: colors.first,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Iconsax.arrow_left_2,
                            size: 11,
                            color: colors.first,
                          ),
                        ],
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
  }

  List<Color> _getCategoryPalette(String name) {
    final palettes = <List<Color>>[
      [const Color(0xFF38BDF8), const Color(0xFF0369A1)],
      [const Color(0xFFA855F7), const Color(0xFF581C87)],
      [const Color(0xFF34D399), const Color(0xFF065F46)],
      [const Color(0xFFFBBF24), const Color(0xFF92400E)],
      [const Color(0xFFF43F5E), const Color(0xFF881337)],
      [const Color(0xFF818CF8), const Color(0xFF3730A3)],
    ];
    final index =
        name.codeUnits.fold<int>(0, (sum, code) => sum + code) %
        palettes.length;
    return palettes[index];
  }

  IconData _getCategoryIcon(String name) {
    final value = name.toLowerCase();
    if (value.contains('نجار') || value.contains('خشب')) return Iconsax.brush_2;
    if (value.contains('كهرب')) return Iconsax.flash;
    if (value.contains('سباك') || value.contains('ماء')) return Iconsax.drop;
    if (value.contains('دهان') || value.contains('طلاء'))
      return Iconsax.colorfilter;
    if (value.contains('تنظيف')) return Iconsax.magic_star;
    if (value.contains('تصميم') || value.contains('مصمم'))
      return Iconsax.bezier;
    if (value.contains('برمج') || value.contains('تقني')) return Iconsax.code;
    if (value.contains('نقل') || value.contains('سائق')) return Iconsax.truck;
    if (value.contains('تعليم') || value.contains('معلم'))
      return Iconsax.teacher;
    return Iconsax.briefcase;
  }
}

// ============================================================
// Drawer Helper Components
// ============================================================

class _DrawerCategoryTitle extends StatelessWidget {
  final String title;

  const _DrawerCategoryTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF64748B),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DrawerActionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isDestructive;

  const _DrawerActionItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            borderRadius: BorderRadius.circular(14),
            splashColor: accentColor.withOpacity(0.12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: accentColor.withOpacity(0.25)),
                    ),
                    child: Icon(icon, color: accentColor, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isDestructive ? accentColor : Colors.white,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Iconsax.arrow_left_2,
                    size: 13,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerLoadingItem extends StatelessWidget {
  const _DrawerLoadingItem();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF38BDF8),
            ),
          ),
          SizedBox(width: 12),
          Text(
            'جاري التحقق من الصلاحيات...',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _StatePanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color color;
  final bool loading;

  const _StatePanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.color = const Color(0xFF38BDF8),
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: color.withOpacity(0.28)),
                    ),
                    child: loading
                        ? Padding(
                            padding: const EdgeInsets.all(18),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: color,
                            ),
                          )
                        : Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                      height: 1.5,
                    ),
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: onAction,
                      icon: const Icon(Iconsax.refresh, size: 16),
                      label: Text(
                        actionLabel!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: const Color(0xFF080C14),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
