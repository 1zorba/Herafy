import 'dart:io';

import 'package:chatApp/screen/Auth/JobCategoriesScreen.dart';
import 'package:chatApp/screen/Auth/apis.dart';
import 'package:chatApp/widgets/userrole.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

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
  final Color backgroundColor = const Color(0xFFF8FAFC);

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
        throw 'خدمة تحديد الموقع معطلة.';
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

      // محاولة الحصول على العنوان، لكن لا نوقف العملية إذا فشلت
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

        // الموقع نفسه صحيح، فقط العنوان لم يتم تحديده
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

    // ============================================================
    // العامل والمعلم
    // ينتقلان أولاً إلى اختيار الفئة
    // ============================================================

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

    // ============================================================
    // صاحب العمل
    // لا يحتاج إلى فئة أو وظيفة
    // ============================================================

    await _performFinalSignUp(userData, null);
  }

  // ============================================================
  // التسجيل النهائي
  // profession هنا أصبح job_id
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
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          title,
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(content, textAlign: TextAlign.right),
        actions: [
          TextButton(
            onPressed: onPressed,
            child: Text(
              'موافق',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // الصفحة
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primaryColor,
              primaryColor.withOpacity(0.85),
              backgroundColor,
            ],
            stops: const [0.0, 0.35, 0.75],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      'انضم إلينا',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'قم بإنشاء حسابك الجديد بسهولة',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildImagePicker(),

                          const SizedBox(height: 24),

                          _buildField(
                            _nameController,
                            'الاسم الكامل',
                            Icons.person_outline_rounded,
                          ),

                          const SizedBox(height: 16),

                          _buildField(
                            _emailController,
                            'البريد الإلكتروني',
                            Icons.alternate_email_rounded,
                            keyboard: TextInputType.emailAddress,
                          ),

                          const SizedBox(height: 16),

                          _buildField(
                            _passwordController,
                            'كلمة المرور',
                            Icons.lock_outline_rounded,
                            isPass: true,
                          ),

                          const SizedBox(height: 16),

                          _buildField(
                            _phoneController,
                            'رقم الهاتف',
                            Icons.phone_android_rounded,
                            keyboard: TextInputType.phone,
                          ),

                          const SizedBox(height: 24),

                          _buildRoleSelector(),

                          const SizedBox(height: 20),

                          _buildLocationTile(),

                          const SizedBox(height: 28),

                          _buildSubmitButton(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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
    return TextFormField(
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
      style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
        prefixIcon: isPass
            ? IconButton(
                icon: Icon(
                  _isPasswordVisible
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  size: 20,
                  color: Colors.grey[500],
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              )
            : null,
        suffixIcon: Icon(icon, color: primaryColor, size: 20),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 18,
        ),
      ),
    );
  }

  // ============================================================
  // الصورة الشخصية
  // ============================================================

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: primaryColor.withOpacity(0.3),
                width: 2.5,
              ),
            ),
            child: CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFFF1F5F9),
              backgroundImage: _selectedImageFile != null
                  ? FileImage(_selectedImageFile!)
                  : null,
              child: _selectedImageFile == null
                  ? Icon(
                      Icons.add_a_photo_rounded,
                      size: 30,
                      color: primaryColor,
                    )
                  : null,
            ),
          ),

          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _selectedImageFile != null
                    ? const Color(0xFF10B981)
                    : primaryColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                _selectedImageFile != null
                    ? Icons.check_rounded
                    : Icons.camera_alt_rounded,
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
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'من أنت؟',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.badge_rounded, size: 18, color: primaryColor),
          ],
        ),

        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _buildRoleItem(UserRole.employee, 'صاحب عمل'),
              _buildRoleItem(UserRole.teacher, 'معلم'),
              _buildRoleItem(UserRole.worker, 'عامل'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoleItem(UserRole role, String label) {
    final bool isSelected = _selectedRole == role;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRole = role;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF64748B),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // الموقع
  // ============================================================

  Widget _buildLocationTile() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isFetchingLocation ? null : _getLocation,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _currentPosition != null
                ? const Color(0xFF10B981).withOpacity(0.06)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _currentPosition != null
                  ? const Color(0xFF10B981).withOpacity(0.4)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            children: [
              if (_isFetchingLocation)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primaryColor,
                  ),
                )
              else
                Icon(
                  _currentPosition != null
                      ? Icons.check_circle_rounded
                      : Icons.my_location_rounded,
                  color: _currentPosition != null
                      ? const Color(0xFF10B981)
                      : primaryColor,
                  size: 22,
                ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  _isFetchingLocation
                      ? 'جاري تحديد الموقع...'
                      : (_currentAddress ?? 'اضغط لتحديد موقعك الحالي'),
                  style: TextStyle(
                    color: _currentPosition != null
                        ? const Color(0xFF0F172A)
                        : Colors.grey[600],
                    fontSize: 13,
                    fontWeight: _currentPosition != null
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // زر التالي
  // ============================================================

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleNextStep,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
          shadowColor: primaryColor.withOpacity(0.4),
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
            : const Text(
                'التالي',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}
