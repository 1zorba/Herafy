import 'dart:ui';
import 'package:animations/animations.dart';
import 'package:chatApp/services/screen/Home/ProfessionUsersScreen.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/job_category.dart';

class JobCard extends StatelessWidget {
  final JobCategory jobCategory;
  final int index;

  const JobCard({
    super.key,
    required this.jobCategory,
    this.index = 0,
  });

  Future<int?> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 260 + (index * 40)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: OpenContainer(
        transitionType: ContainerTransitionType.fadeThrough,
        transitionDuration: const Duration(milliseconds: 400),
        closedElevation: 0,
        openElevation: 0,
        closedColor: Colors.transparent,
        openColor: const Color(0xFF080C14),
        closedBuilder: (context, openContainer) {
          return _buildCard(context, openContainer);
        },
        openBuilder: (context, _) {
          return FutureBuilder<int?>(
            future: _getCurrentUserId(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  backgroundColor: Color(0xFF080C14),
                  body: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Color(0xFF38BDF8),
                    ),
                  ),
                );
              }

              final currentUserId = snapshot.data;
              if (currentUserId == null) {
                return Scaffold(
                  backgroundColor: const Color(0xFF080C14),
                  appBar: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(Iconsax.arrow_right_3, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  body: const Center(
                    child: Text(
                      'تعذر تحديد الحساب الحالي',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }

              return ProfessionUsersScreen(
                categoryId: jobCategory.id,
                professionTitle: jobCategory.name,
                currentUserId: currentUserId,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCard(BuildContext context, VoidCallback openContainer) {
    final colors = _categoryColors(jobCategory.name);
    final icon = _categoryIcon(jobCategory.name);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.white.withOpacity(0.04),
          child: InkWell(
            onTap: openContainer,
            borderRadius: BorderRadius.circular(22),
            splashColor: colors.first.withOpacity(0.18),
            highlightColor: colors.first.withOpacity(0.08),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withOpacity(0.09),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // الجزء العلوي: الصورة أو الأيقونة مع التدرج الداكن
                  Expanded(
                    flex: 74,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildImage(colors),

                        // تدرج لوني سينمائي بلوري
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.25),
                                Colors.transparent,
                                const Color(0xFF080C14).withOpacity(0.85),
                              ],
                              stops: const [0.0, 0.4, 1.0],
                            ),
                          ),
                        ),

                        // شارة الحالة
                        Positioned(
                          top: 9,
                          right: 9,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.15),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF22C55E),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Text(
                                      'متاح',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // أيقونة المهنة الدلالية
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: colors.first.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: colors.first.withOpacity(0.4),
                              ),
                            ),
                            child: Icon(icon, color: colors.first, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // الجزء السفلي: عنوان الفئة وزر الاستعراض
                  Expanded(
                    flex: 26,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.02),
                        border: Border(
                          top: BorderSide(color: Colors.white.withOpacity(0.06)),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              jobCategory.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Iconsax.arrow_left_2,
                              size: 12,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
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

  Widget _buildImage(List<Color> colors) {
    if (jobCategory.imageUrl.trim().isEmpty) return _fallbackImage(colors);

    return Image.network(
      jobCategory.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallbackImage(colors),
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          color: Colors.white.withOpacity(0.02),
          alignment: Alignment.center,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: colors.first,
          ),
        );
      },
    );
  }

  Widget _fallbackImage(List<Color> colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.first.withOpacity(0.2),
            colors.last.withOpacity(0.08),
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Icon(
            _categoryIcon(jobCategory.name),
            size: 32,
            color: colors.first,
          ),
        ),
      ),
    );
  }

  List<Color> _categoryColors(String name) {
    final palettes = <List<Color>>[
      [const Color(0xFF38BDF8), const Color(0xFF0369A1)], // Sky Cyan
      [const Color(0xFFA855F7), const Color(0xFF581C87)], // Purple
      [const Color(0xFF34D399), const Color(0xFF065F46)], // Emerald
      [const Color(0xFFFBBF24), const Color(0xFF92400E)], // Amber
      [const Color(0xFFF43F5E), const Color(0xFF881337)], // Rose
      [const Color(0xFF818CF8), const Color(0xFF3730A3)], // Indigo
    ];
    final index = name.codeUnits.fold<int>(0, (sum, code) => sum + code) % palettes.length;
    return palettes[index];
  }

  IconData _categoryIcon(String name) {
    final value = name.toLowerCase();
    if (value.contains('نجار') || value.contains('خشب')) return Iconsax.brush_2;
    if (value.contains('كهرب')) return Iconsax.flash;
    if (value.contains('سباك') || value.contains('ماء')) return Iconsax.drop;
    if (value.contains('دهان') || value.contains('طلاء')) return Iconsax.colorfilter;
    if (value.contains('تنظيف')) return Iconsax.magic_star;
    if (value.contains('تصميم') || value.contains('مصمم')) return Iconsax.bezier;
    if (value.contains('برمج') || value.contains('تقني')) return Iconsax.code;
    if (value.contains('نقل') || value.contains('سائق')) return Iconsax.truck;
    if (value.contains('تعليم') || value.contains('معلم')) return Iconsax.teacher;
    return Iconsax.briefcase;
  }
}