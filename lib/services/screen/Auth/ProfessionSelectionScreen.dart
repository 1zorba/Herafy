import 'dart:ui';
import 'package:chatApp/services/data/services/BaseUrl.dart';
import 'package:flutter/material.dart';
import 'package:chatApp/services/models/profession.dart';
import 'package:chatApp/services/widgets/userrole.dart';
import 'apis.dart';
import 'package:geolocator/geolocator.dart';

// الحزم الإبداعية المطلوبة
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ProfessionSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final UserRole role;

  final int categoryId;
  final String categoryName;

  const ProfessionSelectionScreen({
    super.key,
    required this.userData,
    required this.role,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ProfessionSelectionScreen> createState() =>
      _ProfessionSelectionScreenState();
}

class _ProfessionSelectionScreenState extends State<ProfessionSelectionScreen> {
  final Baseurl _apiBaes = Baseurl();
  final apiUser _api = apiUser();

  Profession? _selectedProfession;

  bool _isLoading = true;
  bool _isSubmitting = false;

  List<Profession> _professions = [];

  String? _errorMessage;

  final Color primaryColor = const Color(0xFF6366F1); // Indigo
  final Color accentCyan = const Color(0xFF38BDF8); // Cyan Glow

  @override
  void initState() {
    super.initState();
    _loadProfessions();
  }

  Future<void> _loadProfessions() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      print(
        'Loading professions for category: '
        '${widget.categoryId}',
      );

      final List<Profession> professions = await _apiBaes.getJobsByCategory(
        widget.categoryId,
      );

      if (!mounted) return;

      setState(() {
        _professions = professions;
        _isLoading = false;
      });

      print(
        'Professions loaded: '
        '${professions.length}',
      );
    } catch (e) {
      print('ERROR LOADING PROFESSIONS: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _submitFinalData() async {
    if (_selectedProfession == null) {
      _showCustomSnackBar('يرجى اختيار الوظيفة لإكمال التسجيل', isError: true);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final Position position = widget.userData['position'];

      final String address = widget.userData['address'] ?? '';
      final bool success = await _api.regeisterApi(
        widget.userData['name'],
        widget.userData['email'],
        widget.userData['password'],
        widget.userData['phone'],
        widget.userData['profileImage'],
        widget.role.name,
        _selectedProfession!.id,
        position.latitude,
        position.longitude,
        address,
      );

      if (!mounted) return;

      if (success) {
        _showResultDialog('نجاح', 'تم إنشاء الحساب بنجاح!', () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }, isError: false);
      } else {
        _showResultDialog(
          'خطأ',
          'فشل إنشاء الحساب. يرجى المحاولة مرة أخرى.',
          () {
            Navigator.pop(context);
          },
          isError: true,
        );
      }
    } catch (e) {
      print('REGISTER ERROR: $e');

      if (!mounted) return;

      _showResultDialog('خطأ', 'حدث خطأ أثناء إنشاء الحساب.', () {
        Navigator.pop(context);
      }, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showCustomSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Iconsax.danger : Iconsax.info_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? const Color(0xFFEF4444)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showResultDialog(
    String title,
    String content,
    VoidCallback onPressed, {
    required bool isError,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isError
                      ? Colors.red.withOpacity(0.1)
                      : primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isError ? Iconsax.close_circle : Iconsax.tick_circle,
                  color: isError ? const Color(0xFFEF4444) : primaryColor,
                  size: 42,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  color: Colors.grey.shade600,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isError
                        ? const Color(0xFFEF4444)
                        : primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'موافق',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // نافذة قائمة الوظائف المنبثقة (Modal BottomSheet List) الفاخرة
  void _openProfessionsBottomSheet() {
    if (_professions.isEmpty) {
      _showCustomSnackBar('لا توجد وظائف متاحة حالياً', isError: true);
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F172A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // مؤشر السحب العلوي
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'اختر الوظيفة المطلوبة',
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _professions.length,
                  itemBuilder: (context, index) {
                    final profession = _professions[index];
                    final bool isSelected =
                        _selectedProfession?.id == profession.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedProfession = profession;
                        });
                        Navigator.pop(context); // إغلاق القائمة عند الاختيار
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? accentCyan.withOpacity(0.2)
                              : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? accentCyan
                                : Colors.white.withOpacity(0.12),
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Iconsax.verify : Iconsax.briefcase,
                              color: isSelected ? accentCyan : Colors.white70,
                              size: 20,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                profession.name,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.cairo(
                                  fontSize: 14.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w900
                                      : FontWeight.w700,
                                  color: isSelected ? accentCyan : Colors.white,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF38BDF8),
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: (40 * index).ms);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0F19), // خلفية داكنة ملكية عميقة
        body: Stack(
          children: <Widget>[
            // تدرجات ضوئية خلفية ساحرة
            Positioned(
              top: -80,
              right: -50,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withOpacity(0.25),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentCyan.withOpacity(0.15),
                ),
              ),
            ),

            // طبقة عزل زجاجية خفيفة
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                child: Container(color: Colors.black.withOpacity(0.1)),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // App Bar شفاف أنيق
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: const Icon(
                              Iconsax.arrow_right_3,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          'اختيار الوظيفة',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      children: [
                        // الأيقونة المتوهجة العلوية
                        Center(
                              child: Container(
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [primaryColor, accentCyan],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryColor.withOpacity(0.4),
                                      blurRadius: 30,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Iconsax.briefcase,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              ),
                            )
                            .animate()
                            .scale(duration: 500.ms, curve: Curves.easeOutBack)
                            .fadeIn(),

                        const SizedBox(height: 24),

                        Text(
                          'مرحباً بك، ${widget.userData['name']} 👋',
                          style: GoogleFonts.cairo(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                          textAlign: TextAlign.center,
                        ).animate().fadeIn(delay: 150.ms),

                        const SizedBox(height: 6),

                        Text(
                          'الفئة المختارة: ${widget.categoryName}',
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            color: accentCyan,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ).animate().fadeIn(delay: 200.ms),

                        const SizedBox(height: 36),

                        // صندوق اختيار الوظيفة (زر القائمة المنسدلة الفاخر)
                        Text(
                          'حدد وظيفتك الأساسية',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 10),

                        GestureDetector(
                              onTap: _isLoading
                                  ? null
                                  : _openProfessionsBottomSheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 18,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _selectedProfession != null
                                        ? accentCyan
                                        : Colors.white.withOpacity(0.2),
                                    width: _selectedProfession != null
                                        ? 2
                                        : 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 15,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Iconsax.task_square,
                                      color: accentCyan,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        _selectedProfession != null
                                            ? _selectedProfession!.name
                                            : (_isLoading
                                                  ? 'جاري تحميل الوظائف...'
                                                  : 'انقر لاختيار الوظيفة من القائمة'),
                                        style: GoogleFonts.cairo(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: _selectedProfession != null
                                              ? Colors.white
                                              : Colors.white60,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_drop_down_rounded,
                                      color: accentCyan,
                                      size: 28,
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .animate()
                            .fadeIn(delay: 250.ms)
                            .slideY(begin: 0.1, end: 0),

                        const SizedBox(height: 40),

                        // زر إتمام التسجيل النهائي
                        Container(
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              colors: [primaryColor, accentCyan],
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.45),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: (_isLoading || _isSubmitting)
                                ? null
                                : _submitFinalData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'إتمام التسجيل الآن',
                                        style: GoogleFonts.cairo(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Iconsax.tick_circle,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                          ),
                        ).animate().fadeIn(delay: 350.ms),

                        const SizedBox(height: 14),

                        Center(
                          child: TextButton(
                            onPressed: _isSubmitting
                                ? null
                                : () => Navigator.pop(context),
                            child: Text(
                              'العودة إلى الفئات السابقة',
                              style: GoogleFonts.cairo(
                                color: Colors.white.withOpacity(0.7),
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                      ],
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
}
