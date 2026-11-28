import 'dart:io';
import 'dart:ui';

import 'package:chatApp/services/screen/JobCategoriesScreen.dart';
import 'package:chatApp/services/screen/Auth/apis.dart';
import 'package:chatApp/services/widgets/userrole.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

// استيراد الحزم الإبداعية المطلوبة
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  UserRole _selectedRole = UserRole.worker;

  File? _selectedImageFile;

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  Position? _currentPosition;
  String? _currentAddress;
  bool _isFetchingLocation = false;

  final Color primaryColor = const Color(0xFF6366F1);
  final Color accentColor = const Color(0xFF4F46E5);
  final Color accentGold = const Color(0xFFF59E0B);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ============================================================
  // تحديد الموقع
  // ============================================================

  Future<void> _getLocation() async {
    setState(() => _isFetchingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw 'خدمة تحديد الموقع معطلة. يرجى تفعيلها من إعدادات الجهاز.';
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied) {
          throw 'تم رفض إذن الوصول للموقع.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'تم رفض إذن الموقع بشكل دائم. فعّل الموقع من إعدادات التطبيق.';
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      String address = 'الموقع الحالي';

      try {
        final List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          address = [place.locality, place.administrativeArea, place.country]
              .where((value) => value != null && value.trim().isNotEmpty)
              .join(', ');

          if (address.isEmpty) {
            address = 'الموقع الحالي';
          }
        }
      } catch (e) {
        debugPrint('Reverse Geocoding Error: $e');
        address = 'الموقع الحالي';
      }

      if (!mounted) return;

      setState(() {
        _currentPosition = position;
        _currentAddress = address;
      });

      _showToast('تم تحديد موقعك بنجاح', const Color(0xFF10B981));
    } catch (e) {
      debugPrint('Location Error: $e');
      if (!mounted) return;
      _showToast(e.toString(), const Color(0xFFEF4444));
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  // ============================================================
  // اختيار الصورة
  // ============================================================

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImageFile = File(pickedFile.path);
      });
    }
  }

  // ============================================================
  // الانتقال للخطوة التالية
  // ============================================================

  Future<void> _handleNextStep() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedImageFile == null) {
      _showToast('يرجى اختيار صورة شخصية', Colors.orange);
      return;
    }

    if (_currentPosition == null) {
      _showToast('يرجى تحديد الموقع', Colors.orange);
      return;
    }

    final userData = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      'phone': _phoneController.text.trim(),
      'profileImage': _selectedImageFile,
      'position': _currentPosition,
      'address': _currentAddress ?? '',
    };

    if (_selectedRole == UserRole.worker || _selectedRole == UserRole.teacher) {
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              JobCategoriesScreen(role: _selectedRole, userData: userData),
        ),
      );

      return;
    }

    await _performFinalSignUp(userData, null);
  }

  // ============================================================
  // التسجيل النهائي
  // ============================================================

  Future<void> _performFinalSignUp(
    Map<String, dynamic> userData,
    int? jobId,
  ) async {
    setState(() => _isLoading = true);

    try {
      final Position position = userData['position'] as Position;

      final bool success = await apiUser().regeisterApi(
        userData['name'],
        userData['email'],
        userData['password'],
        userData['phone'],
        userData['profileImage'],
        _selectedRole.name,
        jobId,
        position.latitude,
        position.longitude,
        userData['address'],
      );

      if (!mounted) return;

      if (success) {
        _showResultDialog('نجاح', 'تم إنشاء الحساب بنجاح', () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        });
      } else {
        _showResultDialog(
          'خطأ',
          'فشل إنشاء الحساب. يرجى المحاولة مرة أخرى.',
          () {
            Navigator.pop(context);
          },
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showResultDialog('خطأ', 'حدث خطأ أثناء إنشاء الحساب.', () {
        Navigator.pop(context);
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ============================================================
  // Snackbar
  // ============================================================

  void _showToast(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ============================================================
  // Dialog
  // ============================================================

  void _showResultDialog(String title, String content, VoidCallback onPressed) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Text(
          title,
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.w900,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          content,
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(
            color: const Color(0xFF475569),
            height: 1.6,
            fontSize: 13.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: onPressed,
            child: Text(
              'موافق',
              style: GoogleFonts.cairo(
                color: primaryColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // الصفحة بتصميم فاخر متكامل
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0F19), // خلفية داكنة فخمة وعميقة
        body: Stack(
          children: [
            // تدرجات ضوئية خلفية ساحرة (Ambient Glowing Blobs)
            Positioned(
              top: -100,
              left: -80,
              child: _buildGlowingBlob(320, primaryColor.withOpacity(0.35)),
            ),
            Positioned(
              bottom: -100,
              right: -80,
              child: _buildGlowingBlob(300, accentColor.withOpacity(0.3)),
            ),

            // تأثير غبار أو عزل زجاجي خفيف
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                child: Container(color: Colors.black.withOpacity(0.15)),
              ),
            ),

            SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // App Bar شفاف أنيق
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 10,
                                  sigmaY: 10,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  child: const Icon(
                                    Iconsax.arrow_right_3,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Text(
                              'الخطوة 1 من 2',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // العناوين الترحيبية الفخمة
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'انضم إلينا الآن',
                                      style: GoogleFonts.cairo(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'أنشئ حسابك واستمتع بأفضل تجربة مهنية',
                                      style: GoogleFonts.cairo(
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _buildImagePicker().animate().scale(
                                duration: 400.ms,
                                curve: Curves.easeOutBack,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // كرت النموذج الزجاجي المدمج
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.94),
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.8),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 40,
                                  offset: const Offset(0, 20),
                                ),
                              ],
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // اختيار نوع الحساب
                                  _buildRoleSelector(),
                                  const SizedBox(height: 20),

                                  // البيانات الأساسية
                                  _buildField(
                                    _nameController,
                                    'الاسم الكامل',
                                    Iconsax.user,
                                  ),
                                  const SizedBox(height: 16),

                                  _buildField(
                                    _emailController,
                                    'البريد الإلكتروني',
                                    Iconsax.sms,
                                    keyboard: TextInputType.emailAddress,
                                  ),
                                  const SizedBox(height: 16),

                                  _buildField(
                                    _passwordController,
                                    'كلمة المرور',
                                    Iconsax.lock,
                                    isPass: true,
                                  ),
                                  const SizedBox(height: 16),

                                  _buildField(
                                    _phoneController,
                                    'رقم الهاتف',
                                    Iconsax.call,
                                    keyboard: TextInputType.phone,
                                  ),
                                  const SizedBox(height: 20),

                                  // الموقع الجغرافي
                                  _buildLocationTile(),
                                  const SizedBox(height: 28),

                                  // زر المتابعة
                                  _buildSubmitButton(),
                                ],
                              ),
                            ),
                          ),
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
    );
  }

  Widget _buildGlowingBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  // ============================================================
  // حقل الإدخال
  // ============================================================

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isPass = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E293B),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: isPass && !_isPasswordVisible,
          keyboardType: keyboard,
          textAlign: TextAlign.right,
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'هذا الحقل مطلوب';
            }
            return null;
          },
          style: GoogleFonts.cairo(
            fontSize: 14,
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            hintText: 'أدخل $label',
            hintStyle: GoogleFonts.cairo(
              color: Colors.grey.shade400,
              fontSize: 13,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Icon(icon, color: primaryColor, size: 20),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 45),
            suffixIcon: isPass
                ? IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                      size: 20,
                      color: Colors.grey.shade500,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1.2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFEF4444),
                width: 1.2,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 16,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // الصورة الشخصية
  // ============================================================

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: _selectedImageFile != null
                    ? primaryColor
                    : Colors.white.withOpacity(0.3),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: _selectedImageFile != null
                  ? Image.file(_selectedImageFile!, fit: BoxFit.cover)
                  : Container(
                      color: const Color(0xFF1E293B),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Iconsax.camera,
                            size: 26,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'صورتك',
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          Positioned(
            bottom: -4,
            left: -4,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _selectedImageFile != null
                    ? const Color(0xFF10B981)
                    : accentGold,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                _selectedImageFile != null
                    ? Icons.check_rounded
                    : Icons.add_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // اختيار الدور
  // ============================================================

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Iconsax.judge, color: primaryColor, size: 18),
            const SizedBox(width: 8),
            Text(
              'سجل حسابك بصفتك',
              style: GoogleFonts.cairo(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildRoleCardItem(
              role: UserRole.worker,
              title: 'عامل',
              icon: Iconsax.user_tag,
            ),
            const SizedBox(width: 8),
            _buildRoleCardItem(
              role: UserRole.teacher,
              title: 'معلم',
              icon: Iconsax.teacher,
            ),
            const SizedBox(width: 8),
            _buildRoleCardItem(
              role: UserRole.employee,
              title: 'صاحب عمل',
              icon: Iconsax.briefcase,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRoleCardItem({
    required UserRole role,
    required String title,
    required IconData icon,
  }) {
    final bool isSelected = _selectedRole == role;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedRole = role;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor.withOpacity(0.08)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? primaryColor : const Color(0xFFE2E8F0),
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 21,
                color: isSelected ? primaryColor : const Color(0xFF64748B),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: GoogleFonts.cairo(
                  color: isSelected ? primaryColor : const Color(0xFF475569),
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // الموقع
  // ============================================================

  Widget _buildLocationTile() {
    return InkWell(
      onTap: _isFetchingLocation ? null : _getLocation,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _currentPosition != null
              ? const Color(0xFF10B981).withOpacity(0.06)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _currentPosition != null
                ? const Color(0xFF10B981).withOpacity(0.4)
                : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _currentPosition != null
                    ? const Color(0xFF10B981)
                    : primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _isFetchingLocation
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Iconsax.location, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentPosition != null
                        ? 'موقعك المسجل'
                        : 'تحديد الموقع الجغرافي',
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _currentPosition != null
                          ? const Color(0xFF10B981)
                          : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isFetchingLocation
                        ? 'جاري فحص الـ GPS...'
                        : (_currentAddress ??
                              'انقر لتحديد موقعك الحالي تلقائياً'),
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _currentPosition != null
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF475569),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                _currentPosition != null ? 'تغيير' : 'تحديد',
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // زر التالي
  // ============================================================

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [primaryColor, accentColor],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleNextStep,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'متابعة الخطوة التالية',
                    style: GoogleFonts.cairo(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Iconsax.arrow_left_2,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
      ),
    );
  }
}
