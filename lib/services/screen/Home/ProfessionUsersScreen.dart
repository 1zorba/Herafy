import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/services/screen/Auth/apis.dart';
import 'package:chatApp/services/screen/Home/profie_details.dart';
import 'package:chatApp/services/screen/Home/widgets/Is_snapshot_connectionState_In_professtion.dart';
import 'package:chatApp/services/screen/Home/widgets/buildEmptyOrErrorState.dart';

class ProfessionUsersScreen extends StatefulWidget {
  final int categoryId;
  final String professionTitle;
  final int currentUserId;

  const ProfessionUsersScreen({
    super.key,
    required this.categoryId,
    required this.professionTitle,
    required this.currentUserId,
  });

  @override
  State<ProfessionUsersScreen> createState() => _ProfessionUsersScreenState();
}

class _ProfessionUsersScreenState extends State<ProfessionUsersScreen> {
  late Future<List<dynamic>> _usersFuture;

  final Color bgDark = const Color(0xFF080C14);
  final Color cyanAccent = const Color(0xFF38BDF8);
  final Color purpleAccent = const Color(0xFFA855F7);
  final Color emeraldAccent = const Color(0xFF10B981);
  final Color amberAccent = const Color(0xFFFBBF24);

  @override
  void initState() {
    super.initState();
    _usersFuture = apiUser().getUsersByCategory(widget.categoryId);
  }

  void _reloadUsers() {
    setState(() {
      _usersFuture = apiUser().getUsersByCategory(widget.categoryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        body: Stack(
          children: [
            // هالات التوهج النيون المحيطية
            _ambientBackgroundGradients(),

            SafeArea(
              child: FutureBuilder<List<dynamic>>(
                future: _usersFuture,
                builder: (context, snapshot) {
                  return CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      _buildGlassAppBar(context),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Color(0xFF38BDF8),
                            ),
                          ),
                        )
                      else if (snapshot.hasError)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildErrorState(snapshot.error.toString()),
                        )
                      else if (!snapshot.hasData || snapshot.data!.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyState(
                            title: 'لا يوجد نتائج',
                            subtitle:
                                'لا يوجد ${widget.professionTitle} مسجلون متاحون حاليًا.',
                          ),
                        )
                      else
                        _buildUsersListSliver(snapshot.data!),
                    ],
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
  // Glass AppBar
  // ============================================================

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.pop(context),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    widget.professionTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'نخبة الحرفيين والفنيين المعتمدين',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            _glassIconButton(icon: Iconsax.refresh_2, onTap: _reloadUsers),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // قائمة الحرفيين (Sliver List)
  // ============================================================

  Widget _buildUsersListSliver(List<dynamic> rawData) {
    final users = rawData
        .where((user) => user is Map && user['id'] != widget.currentUserId)
        .toList();

    if (users.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _buildEmptyState(
          title: 'لا يوجد مهنيون آخرون',
          subtitle: 'لا يوجد ${widget.professionTitle} آخرون متاحون حاليًا.',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final user = users[index];
          if (user is! Map) return const SizedBox.shrink();

          final dynamic rawUserId = user['id'];
          int? userId;
          if (rawUserId is int) {
            userId = rawUserId;
          } else if (rawUserId != null) {
            userId = int.tryParse(rawUserId.toString());
          }

          final String? imageUrl = user['image_url']?.toString();
          final String? address = user['address']?.toString();
          final dynamic profileData = user['profile'];

          String skills = 'لا توجد مهارات محددة';
          String experience = '';

          if (profileData is Map) {
            final dynamic rawSkills = profileData['Skills'];
            final dynamic rawExperience = profileData['Experience'];

            if (rawSkills != null && rawSkills.toString().trim().isNotEmpty) {
              skills = rawSkills.toString().trim();
            }

            if (rawExperience != null &&
                rawExperience.toString().trim().isNotEmpty) {
              experience = rawExperience.toString().trim();
            }
          }

          final String name = user['name']?.toString() ?? 'اسم غير معروف';
          final String profession =
              user['profession']?.toString() ?? widget.professionTitle;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildWorkerGlassCard(
              context: context,
              userId: userId,
              name: name,
              profession: profession,
              imageUrl: imageUrl,
              address: address,
              skills: skills,
              experience: experience,
            ),
          );
        }, childCount: users.length),
      ),
    );
  }

  // ============================================================
  // كرت الحرفي الزجاجي المتطور (Worker Card)
  // ============================================================

  Widget _buildWorkerGlassCard({
    required BuildContext context,
    required int? userId,
    required String name,
    required String profession,
    required String? imageUrl,
    required String? address,
    required String skills,
    required String experience,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            splashColor: cyanAccent.withOpacity(0.12),
            highlightColor: cyanAccent.withOpacity(0.05),
            onTap: () {
              HapticFeedback.lightImpact();
              if (userId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfieDetails(workerId: userId),
                  ),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withOpacity(0.09),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // الصف العلوي: الصورة والاسم والتخصص وزر الاستعراض
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // صورة الحرفي مع إطار نيون وشارة متاح
                      Stack(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [cyanAccent, purpleAccent],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: cyanAccent.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child:
                                  (imageUrl != null &&
                                      imageUrl.trim().isNotEmpty)
                                  ? CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) => Container(
                                        color: Colors.white.withOpacity(0.05),
                                        child: Center(
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: cyanAccent,
                                            ),
                                          ),
                                        ),
                                      ),
                                      errorWidget: (_, __, ___) =>
                                          _buildFallbackAvatar(name),
                                    )
                                  : _buildFallbackAvatar(name),
                            ),
                          ),
                          Positioned(
                            bottom: 1,
                            right: 1,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: emeraldAccent,
                                shape: BoxShape.circle,
                                border: Border.all(color: bgDark, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 14),

                      // اسم الحرفي والمهنة والموقع
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Iconsax.verify,
                                  color: cyanAccent,
                                  size: 15,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cyanAccent.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: cyanAccent.withOpacity(0.25),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    profession,
                                    style: TextStyle(
                                      color: cyanAccent,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (address != null &&
                                address.trim().isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(
                                    Iconsax.location,
                                    size: 12,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      address.trim(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // زر السهم الزجاجي
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: Icon(
                          Iconsax.arrow_left_2,
                          size: 13,
                          color: cyanAccent,
                        ),
                      ),
                    ],
                  ),

                  // فاصل خفيف ناعم
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  // قسم المهارات المميزة
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.025),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: amberAccent.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Icon(
                            Iconsax.lamp_on,
                            size: 13,
                            color: amberAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'أبرز المهارات: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                    color: Colors.white,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                TextSpan(
                                  text: skills,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // سنوات الخبرة (إن وجدت)
                  if (experience.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Iconsax.briefcase, size: 13, color: cyanAccent),
                        const SizedBox(width: 6),
                        const Text(
                          'سنوات الخبرة: ',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            experience,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: cyanAccent,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildFallbackAvatar(String name) {
    final String firstLetter = name.trim().isNotEmpty
        ? name.trim().characters.first
        : 'ح';

    return Container(
      color: Colors.white.withOpacity(0.06),
      alignment: Alignment.center,
      child: Text(
        firstLetter,
        style: GoogleFonts.cairo(
          color: cyanAccent,
          fontSize: 20,
          fontWeight: FontWeight.w900,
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
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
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
                    'تعذر تحميل المتخصصين',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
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
                    onPressed: _reloadUsers,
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

  Widget _buildEmptyState({required String title, required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: cyanAccent.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: cyanAccent.withOpacity(0.28)),
                    ),
                    child: Icon(
                      Iconsax.user_search,
                      color: cyanAccent,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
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

  Widget _glassIconButton({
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
}
