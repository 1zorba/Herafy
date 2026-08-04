// lib/profile_screen.dart

import 'dart:convert';
import 'package:chatApp/screen/Auth/apiLogin.dart';
import 'package:chatApp/screen/clients/editProfile.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _userProfileFuture;

  // لوحة الألوان الموحدة للتطبيق
  final Color primaryColor = const Color(0xFF6366F1); // Indigo Primary
  final Color secondaryColor = const Color(0xFF4F46E5); // Deep Indigo
  final Color accentCyan = const Color(0xFF38BDF8); // Electric Cyan
  final Color backgroundColor = const Color(0xFFF8FAFC); // Soft background

  @override
  void initState() {
    super.initState();
    _userProfileFuture = _fetchUserProfile();
  }

  void _reloadData() {
    setState(() {
      _userProfileFuture = _fetchUserProfile();
    });
  }

  Future<Map<String, dynamic>> _fetchUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null) {
      throw Exception('لم يتم العثور على توكن مصادقة.');
    }

    try {
      final userData = await apiUser().getUserProfile(token);
      return userData;
    } catch (e) {
      print("--- فشلت عملية getUserProfile. الخطأ هو: $e");
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'الملف الشخصي',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: primaryColor,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            colors: [primaryColor, secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
           onPressed: () async {
            try {
              final data = await _userProfileFuture;
              if (mounted) {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        EditProfileScreen(currentProfileData: data),
                  ),
                );
                if (result == true) {
                  _reloadData();
                }
              }
            } catch (e) {
              print(
                "لا يمكن الانتقال للتعديل بسبب خطأ في جلب البيانات الأولية: $e",
              );
            }
          },
          icon: const Icon(Icons.edit_rounded, color: Colors.white),
          label: const Text(
            'تعديل الملف',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _userProfileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'حدث خطأ: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _reloadData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد بيانات متاحة.'));
          }

          final userData = snapshot.data!;

          print("--- BUILDER: البيانات التي وصلت ---");
          JsonEncoder encoder = const JsonEncoder.withIndent('  ');
          print(encoder.convert(userData));
          print("---------------------------------");

          // استخراج بيانات البروفايل بأمان
          final profileData = userData['profile'] as Map<String, dynamic>?;

          print("--- BUILDER: هل profileData فارغ؟ ---");
          print(
            profileData == null ? "نعم، فارغ (null)" : "لا، يحتوي على بيانات",
          );
          print("---------------------------------");

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: () async => _reloadData(),
            child: ListView(
              padding: const EdgeInsets.all(0),
              physics: const BouncingScrollPhysics(),
              children: [
                _buildProfileHeader(userData),
                const SizedBox(height: 20),

                // قسم البيانات الأساسية
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildInfoTile(
                          Icons.email_outlined,
                          'البريد الإلكتروني',
                          userData['email'] ?? 'غير متوفر',
                        ),
                        _buildDivider(),
                        _buildInfoTile(
                          Icons.phone_outlined,
                          'رقم الهاتف',
                          userData['phone']?.toString() ?? 'غير متوفر',
                        ),
                        _buildDivider(),
                        _buildInfoTile(
                          Icons.badge_outlined,
                          'الدور',
                          _translateRole(userData['role'] ?? ''),
                        ),
                        if (userData['profession'] != null &&
                            userData['profession'].isNotEmpty) ...[
                          _buildDivider(),
                          _buildInfoTile(
                            Icons.construction_outlined,
                            'المهنة',
                            userData['profession'],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // التحقق مما إذا كان المستخدم لديه ملف شخصي
                if (profileData != null) ...[
                  _buildProfileCard(
                    icon: Icons.lightbulb_outline_rounded,
                    title: 'المهارات',
                    content: profileData['Skills'] ?? 'لم تتم إضافة أي مهارات.',
                    accentColor: Colors.amber.shade700,
                  ),

                  _buildProfileCard(
                    icon: Icons.timeline_rounded,
                    title: 'الخبرة',
                    content:
                        profileData['Experience'] ?? 'لم تتم إضافة أي خبرة.',
                    accentColor: Colors.blue.shade600,
                  ),

                  _buildRatingCard(
                    rating: (profileData['Rating'] as num?)?.toDouble() ?? 0.0,
                  ),
                ] else ...[
                  _buildEmptyProfileMessage(),
                ],

                const SizedBox(height: 90),
              ],
            ),
          );
        },
      ),
    );
  }

  // ودجت فاصل خطي أنيق
  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.shade100,
      indent: 60,
      endIndent: 20,
    );
  }

  // هيدر البروفايل المحسّن
  Widget _buildProfileHeader(Map<String, dynamic> userData) {
    String? imageUrl = userData['image_url'];

    if (imageUrl == null || imageUrl.isEmpty) {
      final imagePath = userData['image'];
      if (imagePath != null && imagePath.isNotEmpty) {
        imageUrl =
            "https://harajbackend-production.up.railway.app/storage/$imagePath";
      }
    }

    debugPrint("📌 رابط الصورة المستخدم: $imageUrl", wrapWidth: 1024);

    final roleTitle = _translateRole(userData['role'] ?? '');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 30),
        child: Column(
          children: [
            // صورة المستخدم محاطة بهالة ضوئية
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [accentCyan, Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 54,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 51,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                      ? NetworkImage(imageUrl)
                      : null,
                  onBackgroundImageError: (_, __) {
                    debugPrint("❌ خطأ في تحميل الصورة: $imageUrl");
                  },
                  child: (imageUrl == null || imageUrl.isEmpty)
                      ? Icon(
                          Icons.person_rounded,
                          size: 60,
                          color: primaryColor,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // اسم المستخدم
            Text(
              userData['name'] ?? 'اسم المستخدم',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),

            // شارة الدور (Role Badge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Text(
                roleTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ودجت أسطر المعلومات المخصصة
  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: primaryColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _translateRole(String role) {
    switch (role) {
      case 'worker':
        return 'عامل';
      case 'teacher':
        return 'معلم';
      case 'employee':
        return 'صاحب عمل';
      default:
        return role;
    }
  }

  // ودجت كروت المهارات والخبرات
  Widget _buildProfileCard({
    required IconData icon,
    required String title,
    required String content,
    required Color accentColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              content.isEmpty ? 'لم تتم إضافة أي محتوى.' : content,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade700,
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ودجت كرت التقييم العام المحسّن
  Widget _buildRatingCard({required double rating}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Colors.amber,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'التقييم العام',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 6),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: Colors.amber,
                    size: 22,
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // رسالة البروفايل غير المكتمل
  Widget _buildEmptyProfileMessage() {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryColor.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Icon(Icons.assignment_ind_outlined, color: primaryColor, size: 48),
          const SizedBox(height: 12),
          const Text(
            'ملفك الشخصي غير مكتمل',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'اضغط على زر "تعديل الملف" لإنشاء ملفك وإضافة مهاراتك وخبراتك ليراك العملاء.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
