// lib/profile_screen.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/services/screen/Auth/apis.dart';
import 'package:chatApp/services/screen/Auth/clients/editProfile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _userProfileFuture;

  // لوحة ألوان الهوية الزجاجية الداكنة الموحدة
  final Color bgDark = const Color(0xFF080C14);
  final Color cyanAccent = const Color(0xFF38BDF8);
  final Color purpleAccent = const Color(0xFFA855F7);
  final Color emeraldAccent = const Color(0xFF10B981);
  final Color amberAccent = const Color(0xFFFBBF24);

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
      throw Exception('لم يتم العثور على رمز مصادقة صالح.');
    }

    try {
      final userData = await apiUser().getUserProfile(token);
      return userData;
    } catch (e) {
      debugPrint("--- فشلت عملية getUserProfile: $e");
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        floatingActionButton: _buildEditFab(),
        body: Stack(
          children: [
            // هالات التوهج النيون المحيطية الخلفية
            _ambientBackgroundGradients(),

            SafeArea(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _userProfileFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: cyanAccent,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildErrorState(snapshot.error.toString());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return _buildEmptyState();
                  }

                  final userData = snapshot.data!;
                  final profileData =
                      userData['profile'] as Map<String, dynamic>?;

                  return RefreshIndicator(
                    color: cyanAccent,
                    backgroundColor: const Color(0xFF0F172A),
                    onRefresh: () async => _reloadData(),
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        _buildGlassAppBar(context),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Column(
                              children: [
                                const SizedBox(height: 10),
                                _buildProfileHeroCard(userData),
                                const SizedBox(height: 16),
                                _buildAccountDetailsCard(userData),
                                const SizedBox(height: 16),

                                // المهارات والخبرات والتقييم في حال توفرها
                                if (profileData != null) ...[
                                  _buildCustomGlassSection(
                                    icon: Iconsax.lamp_on,
                                    title: 'المهارات والكفاءات',
                                    content:
                                        profileData['Skills'] ??
                                        'لم تتم إضافة أي مهارات مسجلة بعد.',
                                    accentColor: amberAccent,
                                  ),
                                  const SizedBox(height: 14),
                                  _buildCustomGlassSection(
                                    icon: Iconsax.cpu,
                                    title: 'الخبرات والمهام السابقة',
                                    content:
                                        profileData['Experience'] ??
                                        'لم يتم تدوين خبرات تشغيلية سابقة.',
                                    accentColor: cyanAccent,
                                  ),
                                  const SizedBox(height: 14),
                                  _buildRatingGlassCard(
                                    rating:
                                        (profileData['Rating'] as num?)
                                            ?.toDouble() ??
                                        0.0,
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                const SizedBox(
                                  height: 100,
                                ), // مساحة للأكشن بار السفلي
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Glass Custom Sliver AppBar
  // ============================================================

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassCircleButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.maybePop(context),
            ),
            const Column(
              children: [
                Text(
                  'الملف الشخصي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'بيانات الحساب والهوية المهنية',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            _glassCircleButton(icon: Iconsax.refresh_2, onTap: _reloadData),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Hero Profile Header (الكرت الزجاجي الرئيسي للهوية)
  // ============================================================

  Widget _buildProfileHeroCard(Map<String, dynamic> userData) {
    String? imageUrl = userData['image_url'];

    if (imageUrl == null || imageUrl.isEmpty) {
      final imagePath = userData['image'];
      if (imagePath != null && imagePath.isNotEmpty) {
        imageUrl =
            "https://harajbackend-production.up.railway.app/storage/$imagePath";
      }
    }

    final roleTitle = _translateRole(userData['role'] ?? '');

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.09)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // هالة الصورة الدائرية المحمية
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          cyanAccent.withOpacity(0.35),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [cyanAccent, purpleAccent, emeraldAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cyanAccent.withOpacity(0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 46,
                      backgroundColor: const Color(0xFF0F172A),
                      backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                          ? NetworkImage(imageUrl)
                          : null,
                      child: (imageUrl == null || imageUrl.isEmpty)
                          ? Icon(Iconsax.user, size: 44, color: cyanAccent)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // اسم المستخدم
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    userData['name'] ?? 'مستخدم منصة حرفي',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Iconsax.verify, color: cyanAccent, size: 16),
                ],
              ),

              const SizedBox(height: 8),

              // شارة الرتبة / الدور (Pill Badge)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: cyanAccent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: cyanAccent.withOpacity(0.3),
                    width: 0.9,
                  ),
                ),
                child: Text(
                  roleTitle,
                  style: TextStyle(
                    color: cyanAccent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0);
  }

  // ============================================================
  // كرت بيانات الحساب الأساسية
  // ============================================================

  Widget _buildAccountDetailsCard(Map<String, dynamic> userData) {
    return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.035),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                children: [
                  _buildInfoRow(
                    icon: Iconsax.sms,
                    title: 'البريد الإلكتروني',
                    value: userData['email'] ?? 'غير متوفر',
                    accentColor: cyanAccent,
                  ),
                  _buildGlassDivider(),
                  _buildInfoRow(
                    icon: Iconsax.call,
                    title: 'رقم الهاتف',
                    value: userData['phone']?.toString() ?? 'غير مسجل',
                    accentColor: emeraldAccent,
                  ),
                  _buildGlassDivider(),
                  _buildInfoRow(
                    icon: Iconsax.shield_security,
                    title: 'نوع الصلاحية',
                    value: _translateRole(userData['role'] ?? ''),
                    accentColor: purpleAccent,
                  ),
                  if (userData['profession'] != null &&
                      userData['profession'].toString().trim().isNotEmpty) ...[
                    _buildGlassDivider(),
                    _buildInfoRow(
                      icon: Iconsax.briefcase,
                      title: 'التخصص المهني',
                      value: userData['profession'],
                      accentColor: amberAccent,
                    ),
                  ],
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 150.ms, duration: 350.ms)
        .slideY(begin: 0.05, end: 0);
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
    required Color accentColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: accentColor.withOpacity(0.24)),
            ),
            child: Icon(icon, color: accentColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // كروت المهارات والخبرات
  // ============================================================

  Widget _buildCustomGlassSection({
    required IconData icon,
    required String title,
    required String content,
    required Color accentColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: accentColor.withOpacity(0.25)),
                    ),
                    child: Icon(icon, color: accentColor, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                content,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF94A3B8),
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // كرت التقييم الزجاجي
  // ============================================================

  Widget _buildRatingGlassCard({required double rating}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: amberAccent.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: amberAccent.withOpacity(0.28)),
                    ),
                    child: Icon(Iconsax.star_1, color: amberAccent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'التقييم العام للمهني',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'معدل رضا العملاء الموثق',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: amberAccent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: amberAccent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star_rounded, color: amberAccent, size: 17),
                    const SizedBox(width: 4),
                    Text(
                      rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: amberAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // الزر العائم (FAB) لتعديل الملف الشخصي
  // ============================================================

  Widget _buildEditFab() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            HapticFeedback.lightImpact();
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
              debugPrint("تعذر الانتقال للتعديل: $e");
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cyanAccent, const Color(0xFF0284C7)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: cyanAccent.withOpacity(0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Iconsax.edit_2, color: Color(0xFF080C14), size: 19),
                SizedBox(width: 8),
                Text(
                  'تعديل الملف',
                  style: TextStyle(
                    color: Color(0xFF080C14),
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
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
  // شاشات الحالة (فارغ وخطأ)
  // ============================================================

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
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
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF43F5E).withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF43F5E).withOpacity(0.28),
                      ),
                    ),
                    child: const Icon(
                      Iconsax.warning_2,
                      color: Color(0xFFF43F5E),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذر جلب بيانات الحساب',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _reloadData,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: const Text(
                      'إعادة المحاولة',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cyanAccent,
                      foregroundColor: const Color(0xFF080C14),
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
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'لا توجد بيانات متاحة لهذا الملف.',
        style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _glassCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.white.withOpacity(0.06),
      indent: 64,
      endIndent: 16,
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
                  color: cyanAccent.withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 320,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: purpleAccent.withOpacity(0.08),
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
                  color: emeraldAccent.withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _translateRole(String role) {
    switch (role) {
      case 'worker':
        return 'حرفي / فني معتمد';
      case 'teacher':
        return 'معلم / مدرب';
      case 'employee':
        return 'عميل / صاحب عمل';
      default:
        return role;
    }
  }
}
