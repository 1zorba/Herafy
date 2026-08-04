import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:chatApp/screen/Auth/login.dart';
import 'package:chatApp/screen/Home/modelslider.dart';
import 'package:chatApp/screen/clients/profile.dart';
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
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // ألوان وتدرجات متناسقة مع الهوية الجديدة
  final Color primaryColor = const Color(0xFF6366F1); // Indigo Primary
  final Color secondaryColor = const Color(0xFF4F46E5); // Deep Indigo
  final Color accentCyan = const Color(0xFF38BDF8); // Electric Cyan
  final Color backgroundColor = const Color(
    0xFFF8FAFC,
  ); // Slate Soft background

  List<JobCategory> get _filteredJobs {
    if (_searchQuery.isEmpty) {
      return allJobCategories;
    }
    return allJobCategories
        .where(
          (job) => job.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // --- القائمة الجانبية المحسنة ---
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
                // هيدر القائمة الجانبية المتدرج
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

                // عناصر القائمة الجانبية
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

                // التحقق من نوع المستخدم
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

      // --- شريط التطبيق المتدرج مع شريط البحث ---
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

      // --- جسم الصفحة الرئيسية ---
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // عنوان القسم المميز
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

          // سلايدر المهن المميزة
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
              height: 175,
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

          // شبكة المهن المفصلة
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: JobGrid(jobCategories: _filteredJobs),
            ),
          ),
        ],
      ),
    );
  }

  // ودجت مساعد لبناء عناصر القائمة الجانبية بشكل أنيق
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
}
