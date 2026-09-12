import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:chatApp/screen/Home/constance/colors.dart';
import 'package:chatApp/screen/Home/widgets/custom_bottom_nav.dart';
import 'package:chatApp/screen/Auth/login.dart';
import 'package:chatApp/screen/Home/modelslider.dart';
import 'package:chatApp/screen/Auth/clients/profile.dart';
import 'package:chatApp/screen/Home/my_job_requests_screen.dart..dart';
import 'package:chatApp/pages/aboutUs.dart';
import 'package:chatApp/pages/contact.dart';
import 'package:chatApp/screen/Home/conversations_screen.dart';
import 'package:chatApp/pages/help.dart';

import 'package:chatApp/screen/Home/sent_requests_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/job_category.dart';
import '../../data/jobs_data.dart';
import '../../widgets/job_grid.dart';

class JobListingsScreen extends StatefulWidget {
  const JobListingsScreen({Key? key}) : super(key: key);

  @override
  State<JobListingsScreen> createState() => _JobListingsScreenState();
}

class _JobListingsScreenState extends State<JobListingsScreen> {
  int _currentIndex = 0;
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  // البيانات القادمة من API

  List<JobCategory> _jobCategories = [];

  bool _isLoading = true;
  String? _errorMessage;

  // ============================================================
  // تصفية المهن حسب البحث
  // ============================================================

  List<JobCategory> get _filteredJobs {
    if (_searchQuery.trim().isEmpty) {
      return _jobCategories;
    }

    final query = _searchQuery.toLowerCase().trim();

    return _jobCategories.where((job) {
      return job.name.toLowerCase().contains(query);
    }).toList();
  }

  // ============================================================
  // جلب المهن من API
  // ============================================================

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

  // ============================================================
  // تسجيل الخروج
  // ============================================================

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  // ============================================================
  // initState
  // ============================================================

  @override
  void initState() {
    super.initState();

    // جلب البيانات بمجرد فتح الصفحة
    _loadJobCategories();
  }

  // ============================================================
  // dispose
  // ============================================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // القائمة الجانبية
      // ========================================================
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: FutureBuilder<String?>(
          future: SharedPreferences.getInstance().then(
            (prefs) => prefs.getString('user_role'),
          ),
          builder: (context, snapshot) {
            final userRole = snapshot.data;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                // ------------------------------------------------
                // Header
                // ------------------------------------------------
                Container(
                  padding: const EdgeInsets.only(
                    top: 50,
                    bottom: 24,
                    left: 20,
                    right: 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: accentCyan, width: 2),
                        ),
                        child: const CircleAvatar(
                          radius: 38,
                          backgroundImage: AssetImage('images/logo/logo3.jpg'),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        "تطبيق حرفي",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        "أهلاً بك في منصتك الخدمية",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ------------------------------------------------
                // الملف الشخصي
                // ------------------------------------------------
                _buildDrawerItem(
                  icon: Icons.person_outline_rounded,
                  title: 'الملف الشخصي',
                  iconColor: primaryColor,
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileScreen()),
                    );
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 16),
                ),

                // ------------------------------------------------
                // حسب نوع المستخدم
                // ------------------------------------------------
                if (snapshot.connectionState == ConnectionState.waiting)
                  const ListTile(
                    leading: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    title: Text('جاري تحميل القائمة...'),
                  )
                else if (userRole == 'worker' || userRole == 'teacher')
                  _buildDrawerItem(
                    icon: Icons.move_to_inbox_rounded,
                    title: 'طلبات العمل الواردة',
                    iconColor: Colors.green,
                    onTap: () {
                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyJobRequestsScreen(),
                        ),
                      );
                    },
                  )
                else if (userRole == 'employee')
                  _buildDrawerItem(
                    icon: Icons.outbox_rounded,
                    title: 'طلباتي المرسلة',
                    iconColor: Colors.amber.shade700,
                    onTap: () {
                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SentRequestsScreen(),
                        ),
                      );
                    },
                  ),

                // ------------------------------------------------
                // المحادثات
                // ------------------------------------------------
                _buildDrawerItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'محادثاتي',
                  iconColor: Colors.blue,
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ConversationsScreen(),
                      ),
                    );
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 16),
                ),

                // ------------------------------------------------
                // تواصل معنا
                // ------------------------------------------------
                _buildDrawerItem(
                  icon: Icons.contact_mail_outlined,
                  title: 'تواصل معنا',
                  iconColor: Colors.teal,
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ContactUsScreen(),
                      ),
                    );
                  },
                ),

                // ------------------------------------------------
                // عن التطبيق
                // ------------------------------------------------
                _buildDrawerItem(
                  icon: Icons.info_outline_rounded,
                  title: 'عن التطبيق',
                  iconColor: Colors.indigo,
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AboutScreen()),
                    );
                  },
                ),

                // ------------------------------------------------
                // مساعدة
                // ------------------------------------------------
                _buildDrawerItem(
                  icon: Icons.help_outline_rounded,
                  title: 'مساعدة',
                  iconColor: Colors.purple,
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => HelpScreen()),
                    );
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 16),
                ),

                // ------------------------------------------------
                // تسجيل الخروج
                // ------------------------------------------------
                _buildDrawerItem(
                  icon: Icons.logout_rounded,
                  title: 'تسجيل الخروج',
                  iconColor: Colors.redAccent,
                  textColor: Colors.redAccent,
                  onTap: _handleLogout,
                ),

                const SizedBox(height: 20),
              ],
            );
          },
        ),
      ),

      // ========================================================
      // AppBar
      // ========================================================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        centerTitle: true,

        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        title: const Text(
          'قائمة المهن',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),

        // ======================================================
        // Search
        // ======================================================
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70.0),

          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),

            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: TextField(
                controller: _searchController,

                decoration: InputDecoration(
                  hintText: 'ابحث عن مهنة...',

                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),

                  prefixIcon: Icon(Icons.search_rounded, color: primaryColor),

                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.cancel_rounded,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            _searchController.clear();

                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),

                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
          ),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // ----------------------------------------------------
          // عنوان القسم
          // ----------------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 4.0,
            ),

            child: Row(
              children: [
                Icon(Icons.stars_rounded, color: primaryColor, size: 22),

                const SizedBox(width: 8),

                const Text(
                  'المهن الأكثر طلباً',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ----------------------------------------------------
          // السلايدر
          // ----------------------------------------------------
          CarouselSlider(
            items: [
              ModernCard(
                'zorba',
                imagePath: 'images/workers/Management.jpg',
                title: 'سائق',
              ),

              ModernCard(
                'zorba',
                imagePath: 'images/workers/Writer.jpg',
                title: 'محاسب',
              ),

              ModernCard(
                'zorba',
                imagePath: 'images/workers/Accountant.jpg',
                title: 'كاتب',
              ),
            ],

            options: CarouselOptions(
              height: 110,
              aspectRatio: 16 / 9,
              viewportFraction: 0.82,
              initialPage: 0,
              enableInfiniteScroll: true,
              reverse: false,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              autoPlayCurve: Curves.fastOutSlowIn,
              enlargeCenterPage: true,
              enlargeFactor: 0.22,
              scrollDirection: Axis.horizontal,
            ),
          ),

          const SizedBox(height: 16),

          // ====================================================
          // منطقة المهن
          // ====================================================
          Expanded(child: _buildJobsSection()),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,

        onTap: (index) async {
          setState(() {
            _currentIndex = index;
          });

          if (index == 0) {
            return;
          }

          if (index == 1) {
            final prefs = await SharedPreferences.getInstance();
            final userRole = prefs.getString('user_role');

            if (!mounted) return;

            if (userRole == 'worker' || userRole == 'teacher') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyJobRequestsScreen()),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SentRequestsScreen()),
              );
            }
          }

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ConversationsScreen()),
            );
          }

          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfileScreen()),
            );
          }
        },
      ),
    );
  }

  // ============================================================
  // بناء منطقة المهن
  // ============================================================

  Widget _buildJobsSection() {
    // ----------------------------------------------------------
    // Loading
    // ----------------------------------------------------------

    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 42,
              height: 42,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 14),

            Text(
              'جاري تحميل المهن...',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    // ----------------------------------------------------------
    // Error
    // ----------------------------------------------------------

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                width: 80,
                height: 80,

                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.cloud_off_rounded,
                  color: Colors.redAccent,
                  size: 40,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'تعذر تحميل المهن',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'حدث خطأ أثناء الاتصال بالخادم.\n'
                'تأكد من الإنترنت وحاول مرة أخرى.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, height: 1.5),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _loadJobCategories,

                icon: const Icon(Icons.refresh_rounded),

                label: const Text('إعادة المحاولة'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,

                  elevation: 0,

                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 13,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ----------------------------------------------------------
    // لا توجد بيانات
    // ----------------------------------------------------------

    if (_jobCategories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              Icons.work_off_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 14),

            const Text(
              'لا توجد مهن حالياً',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: _loadJobCategories,

              icon: const Icon(Icons.refresh_rounded),

              label: const Text('تحديث'),

              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: BorderSide(color: primaryColor),
              ),
            ),
          ],
        ),
      );
    }

    // ----------------------------------------------------------
    // لا توجد نتائج بحث
    // ----------------------------------------------------------

    if (_filteredJobs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              Icons.search_off_rounded,
              size: 60,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 14),

            const Text(
              'لا توجد نتائج',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              'لم نجد مهنة تطابق "$_searchQuery"',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    // ----------------------------------------------------------
    // عرض المهن
    // ----------------------------------------------------------

    return RefreshIndicator(
      color: primaryColor,

      onRefresh: _loadJobCategories,

      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),

        child: JobGrid(jobCategories: _filteredJobs),
      ),
    );
  }

  // ============================================================
  // Drawer Item
  // ============================================================
}



Widget _buildDrawerItem({
  required IconData icon,
  required String title,
  required Color iconColor,
  required VoidCallback onTap,
  Color textColor = const Color(0xFF334155),
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),

    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

      leading: Container(
        padding: const EdgeInsets.all(8),

        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),

        child: Icon(icon, color: iconColor, size: 22),
      ),

      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),

      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: Colors.grey,
      ),

      onTap: onTap,
    ),
  );
}
