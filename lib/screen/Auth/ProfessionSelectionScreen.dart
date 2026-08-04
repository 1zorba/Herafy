import 'package:chatApp/models/profession.dart';
import 'package:chatApp/widgets/userrole.dart';
import 'package:flutter/material.dart';
import 'apiLogin.dart';
import 'package:geolocator/geolocator.dart';

class ProfessionSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final UserRole role;

  const ProfessionSelectionScreen({
    super.key,
    required this.userData,
    required this.role,
  });

  @override
  _ProfessionSelectionScreenState createState() =>
      _ProfessionSelectionScreenState();
}

class _ProfessionSelectionScreenState extends State<ProfessionSelectionScreen> {
  Profession? _selectedProfession;
  bool _isLoading = false;

  // تعريف الألوان المتناسقة مع واجهة قائمة المهن
  final Color primaryColor = const Color(0xFF6366F1); // Indigo
  final Color accentColor = const Color(0xFFF8FAFC); // Light Background

  final Map<UserRole, List<Profession>> _professions = {
    UserRole.teacher: [
      Profession(name: 'مدرس رياضيات', query: 'مدرس رياضيات'),
      Profession(name: 'مدرس لغة إنجليزية', query: 'مدرس لغة إنجليزية'),
      Profession(name: 'مدرب رياضة', query: 'مدرب رياضة'),
      Profession(name: 'محاضر جامعي', query: 'محاضر جامعي'),
      Profession(name: 'كاتب', query: 'كاتب'),
      Profession(name: 'مترجم', query: 'مترجم'),
    ],
    UserRole.worker: [
      Profession(name: 'نجار', query: 'نجار'),
      Profession(name: 'كهربائي', query: 'كهربائي'),
      Profession(name: 'سباك', query: 'سباك'),
      Profession(name: 'طباخ', query: 'طباخ'),
      Profession(name: 'ميكانيكي', query: 'ميكانيكي'),
      Profession(name: 'حارس أمن', query: 'حارس امن'),
      Profession(name: 'مندوب توصيل', query: 'مندوب توصيل'),
      Profession(name: 'مربية أطفال', query: 'مربية اطفال'),
      Profession(name: 'سكرتير', query: 'سكرتير'),
      Profession(name: 'سائق', query: 'سائق'),
      Profession(name: 'عامل', query: 'عامل'),
    ],
  };

  Future<void> _submitFinalData() async {
    if (_selectedProfession == null) {
      _showCustomSnackBar('يرجى اختيار مهنة لإكمال التسجيل');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final Position position = widget.userData['position'];
      final String address = widget.userData['address'];

      bool success = await apiUser().regeisterApi(
        widget.userData['name'],
        widget.userData['email'],
        widget.userData['password'],
        widget.userData['phone'],
        widget.userData['profileImage'],
        widget.role.name,
        _selectedProfession!.query,
        position.latitude,
        position.longitude,
        address,
      );

      if (mounted) {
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
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showCustomSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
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
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isError
                    ? Colors.red.withOpacity(0.1)
                    : Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: isError
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF10B981),
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isError
                      ? const Color(0xFFEF4444)
                      : primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'موافق',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Profession> professionList = _professions[widget.role] ?? [];

    return Scaffold(
      backgroundColor: accentColor,
      appBar: AppBar(
        title: const Text(
          'إكمال البيانات',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 32.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // رأس الصفحة البصري الاحترافي
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryColor.withOpacity(0.08),
                      ),
                    ),
                    Container(
                      width: 85,
                      height: 85,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [primaryColor, primaryColor.withOpacity(0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.work_history_rounded,
                        size: 42,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // نصوص ترحيبية بتنسيق مميز
                Text(
                  'مرحباً بك، ${widget.userData['name']} 👋',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'ساعدنا في معرفة تخصصك لنتمكن من عرض خدماتك بشكل صحيح للعملاء',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // بطاقة اختيار المهنة المصممة بعناية
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withOpacity(0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.badge_outlined,
                            size: 20,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "اختر مهنتك الأساسية",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<Profession>(
                        value: _selectedProfession,
                        hint: Text(
                          'اضغط للاختيار من القائمة...',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                        ),
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: primaryColor,
                          size: 26,
                        ),
                        items: professionList.map((Profession profession) {
                          return DropdownMenuItem<Profession>(
                            value: profession,
                            child: Text(
                              profession.name,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF1E293B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) =>
                            setState(() => _selectedProfession = newValue),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          prefixIcon: Icon(
                            Icons.work_outline_rounded,
                            color: Colors.grey[500],
                            size: 20,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: primaryColor,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // زر الحفظ النهائي
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitFinalData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: primaryColor.withOpacity(0.6),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'إتمام التسجيل الآن',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 20,
                    ),
                  ),
                  child: Text(
                    "رجوع للخطوة السابقة",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
}
