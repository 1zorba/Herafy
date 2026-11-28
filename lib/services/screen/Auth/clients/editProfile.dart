// lib/screens/edit_profile_screen.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/services/screen/Auth/apis.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> currentProfileData;

  const EditProfileScreen({super.key, required this.currentProfileData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _skillsController = TextEditingController();
  final _experienceController = TextEditingController();
  final _api = apiUser();
  bool _isLoading = false;

  // الحد الأقصى للأحرف لمنع خطأ قاعدة البيانات
  static const int maxSkillsLength = 250;
  static const int maxExperienceLength = 250;

  final Color bgDark = const Color(0xFF080C14);
  final Color cyanAccent = const Color(0xFF38BDF8);
  final Color amberAccent = const Color(0xFFFBBF24);
  final Color emeraldAccent = const Color(0xFF10B981);
  final Color errorAccent = const Color(0xFFF43F5E);

  @override
  void initState() {
    super.initState();
    _skillsController.text =
        widget.currentProfileData['profile']?['Skills'] ?? '';
    _experienceController.text =
        widget.currentProfileData['profile']?['Experience'] ?? '';

    // الاستماع للتغييرات لتحديث عداد الأحرف فورياً
    _skillsController.addListener(() => setState(() {}));
    _experienceController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _skillsController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _showNotice(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Iconsax.info_circle : Iconsax.tick_circle,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: isError ? errorAccent : const Color(0xFF0F172A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isError ? errorAccent : cyanAccent.withOpacity(0.3),
            ),
          ),
        ),
      );
  }

  Future<void> _saveProfile() async {
    final skillsText = _skillsController.text.trim();
    final experienceText = _experienceController.text.trim();

    // التحقق من طول النص قبل إرسال الطلب
    if (skillsText.length > maxSkillsLength) {
      HapticFeedback.heavyImpact();
      _showNotice(
        'نص المهارات طويل جداً (${skillsText.length} حرف). الحد الأقصى هو $maxSkillsLength حرفاً لتجنب الأخطاء.',
      );
      return;
    }

    if (experienceText.length > maxExperienceLength) {
      HapticFeedback.heavyImpact();
      _showNotice(
        'نص الخبرة طويل جداً (${experienceText.length} حرف). الحد الأقصى هو $maxExperienceLength حرفاً لتجنب الأخطاء.',
      );
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      if (mounted) {
        _showNotice('لم يتم العثور على رمز تسجيل الدخول.');
      }
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final success = await _api.createOrUpdateProfile(
      token: token,
      skills: skillsText,
      experience: experienceText,
      rating: 0,
    );

    if (mounted) {
      if (success) {
        _showNotice('تم حفظ وتحديث البيانات بنجاح!', isError: false);
        Navigator.pop(context, true);
      } else {
        _showNotice('تعذر حفظ البيانات، تأكد من الاتصال وأعد المحاولة.');
      }
    }

    setState(() {
      _isLoading = false;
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
            _ambientBackgroundGradients(),
            SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildGlassAppBar(context),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildIntroNoticeCard(),
                          const SizedBox(height: 18),
                          _buildFormGlassContainer(),
                          const SizedBox(height: 36),
                        ],
                      ),
                    ),
                  ),
                ],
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
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.pop(context),
            ),
            const Column(
              children: [
                Text(
                  'تعديل الملف الشخصي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'تحديث بيانات الكفاءة والخبرة',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 42),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroNoticeCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cyanAccent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cyanAccent.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: cyanAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(Iconsax.info_circle, color: cyanAccent, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'اختصر مهاراتك وخبراتك (بحد أقصى 250 حرفاً لكل حقل) لتظهر واضحة ومنسقة للعملاء.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFCBD5E1),
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildFormGlassContainer() {
    final skillsLength = _skillsController.text.length;
    final experienceLength = _experienceController.text.length;

    final isSkillsExceeded = skillsLength > maxSkillsLength;
    final isExperienceExceeded = experienceLength > maxExperienceLength;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // حقل المهارات
              _buildSectionLabel(
                icon: Iconsax.lamp_on,
                title: 'المهارات والكفاءات',
                color: amberAccent,
                currentLength: skillsLength,
                maxLength: maxSkillsLength,
                isExceeded: isSkillsExceeded,
              ),
              const SizedBox(height: 8),
              _buildCustomTextArea(
                controller: _skillsController,
                hintText:
                    'مثال: أعمال النجارة المعمارية، فك وتركيب المطابخ، أعمال الصيانة الدورية...',
                isExceeded: isSkillsExceeded,
              ),
              if (isSkillsExceeded)
                _buildWarningText(
                  'تجاوزت الحد المسموح بـ ${skillsLength - maxSkillsLength} حرفاً. يرجى تقليص النص.',
                ),

              const SizedBox(height: 22),

              // حقل الخبرة
              _buildSectionLabel(
                icon: Iconsax.cpu,
                title: 'الخبرة العملية',
                color: cyanAccent,
                currentLength: experienceLength,
                maxLength: maxExperienceLength,
                isExceeded: isExperienceExceeded,
              ),
              const SizedBox(height: 8),
              _buildCustomTextArea(
                controller: _experienceController,
                hintText:
                    'مثال: خبرة 6 سنوات مع مقاولات كبرى في صيانة وتجهيز الوحدات...',
                isExceeded: isExperienceExceeded,
              ),
              if (isExperienceExceeded)
                _buildWarningText(
                  'تجاوزت الحد المسموح بـ ${experienceLength - maxExperienceLength} حرفاً. يرجى تقليص النص.',
                ),

              const SizedBox(height: 28),

              // زر الحفظ
              _buildSubmitButton(
                hasError: isSkillsExceeded || isExperienceExceeded,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 150.ms, duration: 350.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildSectionLabel({
    required IconData icon,
    required String title,
    required Color color,
    required int currentLength,
    required int maxLength,
    required bool isExceeded,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: color.withOpacity(0.25)),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
        // عداد الأحرف الحي
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isExceeded
                ? errorAccent.withOpacity(0.15)
                : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isExceeded
                  ? errorAccent.withOpacity(0.4)
                  : Colors.white.withOpacity(0.08),
            ),
          ),
          child: Text(
            '$currentLength / $maxLength',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: isExceeded ? errorAccent : const Color(0xFF94A3B8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomTextArea({
    required TextEditingController controller,
    required String hintText,
    required bool isExceeded,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExceeded
              ? errorAccent.withOpacity(0.6)
              : Colors.white.withOpacity(0.08),
          width: isExceeded ? 1.4 : 1.0,
        ),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: 4,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          height: 1.45,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 12,
            height: 1.4,
            fontWeight: FontWeight.w500,
          ),
          contentPadding: const EdgeInsets.all(14),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildWarningText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, right: 4),
      child: Row(
        children: [
          Icon(Iconsax.danger, color: errorAccent, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: errorAccent,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton({required bool hasError}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading
              ? null
              : () {
                  if (hasError) {
                    HapticFeedback.heavyImpact();
                    _showNotice('يرجى تقليص النصوص الطويلة أولاً قبل الحفظ.');
                  } else {
                    _saveProfile();
                  }
                },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: hasError
                    ? [Colors.grey.shade700, Colors.grey.shade800]
                    : _isLoading
                    ? [
                        cyanAccent.withOpacity(0.4),
                        const Color(0xFF0284C7).withOpacity(0.4),
                      ]
                    : [cyanAccent, const Color(0xFF0284C7)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: hasError || _isLoading
                  ? []
                  : [
                      BoxShadow(
                        color: cyanAccent.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 5),
                      ),
                    ],
            ),
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Color(0xFF070B12),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          hasError
                              ? Iconsax.info_circle
                              : Iconsax.document_upload,
                          color: hasError
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF070B12),
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasError ? 'النص طويل جداً' : 'حفظ التغييرات',
                          style: TextStyle(
                            color: hasError
                                ? const Color(0xFFCBD5E1)
                                : const Color(0xFF070B12),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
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
          onTap: onTap,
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
