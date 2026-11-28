import 'dart:ui';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:chatApp/services/firebase/services/notification_service.dart';
import 'package:chatApp/services/screen/Auth/apis.dart';
import 'package:chatApp/services/screen/Auth/forgot_password_screen.dart';
import 'package:chatApp/services/screen/Auth/register.dart';
import 'package:chatApp/services/screen/Home/HomeScreen.dart';
import 'package:chatApp/services/screen/Home/MainGatewayScreen.dart';
import 'package:chatApp/services/screen/admin/admin_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // ============================================================
  // Controllers
  // ============================================================

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // ============================================================
  // API
  // ============================================================

  final apiUser _api = apiUser();

  // ============================================================
  // State
  // ============================================================

  bool _isLoading = false;
  bool _obscurePassword = true;

  // ============================================================
  // Animation
  // ============================================================

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // ============================================================
  // Init
  // ============================================================

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  // ============================================================
  // Dispose
  // ============================================================

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // ============================================================
  // Login
  // ============================================================

  Future<void> _handleLogin() async {
    if (_isLoading) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty) {
      _showError('يرجى إدخال البريد الإلكتروني.');
      return;
    }

    if (password.isEmpty) {
      _showError('يرجى إدخال كلمة المرور.');
      return;
    }

    HapticFeedback.lightImpact();

    setState(() {
      _isLoading = true;
    });

    try {
      final Map<String, dynamic>? loginData = await _api.loginApi(
        email,
        password,
      );

      if (loginData == null) {
        throw Exception('كلمة المرور أو البريد الإلكتروني غير صحيحة.');
      }

      final dynamic tokenValue = loginData['token'];

      if (tokenValue == null || tokenValue.toString().trim().isEmpty) {
        throw Exception('لم يتم استلام رمز المصادقة من الخادم.');
      }

      final String token = tokenValue.toString();

      final dynamic userValue = loginData['user'];

      if (userValue == null || userValue is! Map) {
        throw Exception('بيانات المستخدم غير موجودة في استجابة تسجيل الدخول.');
      }

      final Map<String, dynamic> user = Map<String, dynamic>.from(userValue);

      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await prefs.setString('token', token);

      if (user['id'] != null) {
        final dynamic userIdValue = user['id'];
        final int? userId = int.tryParse(userIdValue.toString());
        if (userId != null) {
          await prefs.setInt('user_id', userId);
        }
      }

      final String? userRole = user['role']?.toString();
      if (userRole != null && userRole.isNotEmpty) {
        await prefs.setString('user_role', userRole);
      }

      try {
        await NotificationService().initialize(userAuthToken: token);
        debugPrint('✅ Notification Service initialized successfully.');
      } catch (e) {
        debugPrint('⚠️ Notification initialization failed: $e');
      }

      if (!mounted) {
        return;
      }

      await _showLoginSuccess(userRole: userRole);
    } catch (e) {
      debugPrint('❌ Login Error: $e');
      if (!mounted) {
        return;
      }
      _showError(_getLoginErrorMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // Dialogs & Notifications
  // ============================================================

  Future<void> _showLoginSuccess({required String? userRole}) async {
    await AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: 'تم تسجيل الدخول بنجاح',
      desc: 'مرحبًا بك من جديد في منصة حرفي.',
      btnOkText: 'متابعة',
      btnOkColor: const Color(0xFF10B981),
      btnOkOnPress: () {
        _navigateAfterLogin(userRole);
      },
    ).show();
  }

  void _navigateAfterLogin(String? userRole) {
    if (!mounted) {
      return;
    }

    if (userRole == 'admin') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        (route) => false,
      );
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainGatewayScreen()),
      (route) => false,
    );
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: 'تعذر تسجيل الدخول',
      desc: message,
      btnOkText: 'حسنًا',
      btnOkColor: const Color(0xFFF43F5E),
      btnOkOnPress: () {},
    ).show();
  }

  String _getLoginErrorMessage(Object error) {
    final String message = error.toString();

    if (message.contains('SocketException') ||
        message.contains('Failed host lookup') ||
        message.contains('Connection refused')) {
      return 'تعذر الاتصال بالخادم. تأكد من اتصال هاتفك بالإنترنت.';
    }

    if (message.contains('401')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    }

    if (message.contains('500')) {
      return 'حدث خطأ داخلي في الخادم. يرجى المحاولة لاحقًا.';
    }

    return message.replaceFirst('Exception: ', '').trim().isEmpty
        ? 'حدث خطأ أثناء تسجيل الدخول.'
        : message.replaceFirst('Exception: ', '').trim();
  }

  void _openForgotPassword() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
    );
  }

  void _openRegister() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
    );
  }

  // ============================================================
  // UI Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF070B12),
        body: Stack(
          children: [
            // خلفيات النيون البلورية المحيطية
            _ambientBackgroundGradients(),

            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 24,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 28,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.035),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.09),
                                  width: 1.1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.35),
                                    blurRadius: 28,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // الشعار الدائري الأيقوني لمنصة حرفي
                                  _buildBrandLogoSection(),

                                  const SizedBox(height: 28),

                                  // حقل البريد الإلكتروني
                                  _buildInputField(
                                    controller: _emailController,
                                    hint: 'البريد الإلكتروني',
                                    icon: Iconsax.sms,
                                    keyboardType: TextInputType.emailAddress,
                                  ),

                                  const SizedBox(height: 14),

                                  // حقل كلمة المرور
                                  _buildInputField(
                                    controller: _passwordController,
                                    hint: 'كلمة المرور',
                                    icon: Iconsax.lock,
                                    obscureText: _obscurePassword,
                                    suffixIcon: IconButton(
                                      splashRadius: 18,
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Iconsax.eye_slash
                                            : Iconsax.eye,
                                        color: const Color(0xFF94A3B8),
                                        size: 19,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  // رابط نسيت كلمة المرور
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      onPressed: _openForgotPassword,
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'نسيت كلمة المرور؟',
                                        style: TextStyle(
                                          color: Color(0xFF38BDF8),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // زر تسجيل الدخول المتوهج
                                  _buildSubmitButton(),

                                  const SizedBox(height: 22),

                                  // خط فاصل ناعم
                                  Container(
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

                                  const SizedBox(height: 18),

                                  // رابط إنشاء حساب جديد
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'ليس لديك حساب بعد؟',
                                        style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      InkWell(
                                        onTap: _openRegister,
                                        borderRadius: BorderRadius.circular(6),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 2,
                                          ),
                                          child: Text(
                                            'إنشاء حساب جديد',
                                            style: TextStyle(
                                              color: Color(0xFF10B981),
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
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
    );
  }

  // ============================================================
  // قسم الشعار والعناوين
  // ============================================================

  Widget _buildBrandLogoSection() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // هالة ضوئية خلف الشعار
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF38BDF8).withOpacity(0.32),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // إطار زجاجي نيون للشعار
            ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF38BDF8),
                        Color(0xFFA855F7),
                        Color(0xFF0284C7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withOpacity(0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'images/logo/logo3.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF0F172A),
                        child: const Icon(
                          Iconsax.user_octagon,
                          color: Color(0xFF38BDF8),
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'مرحبًا بعودتك',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'سجّل دخولك لمتابعة أعمالك في منصة حرفي',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // حقل إدخال زجاجي مقروء (Input Field)
  // ============================================================

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.09), width: 1.0),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF38BDF8), size: 19),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // زر تسجيل الدخول
  // ============================================================

  Widget _buildSubmitButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _handleLogin,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isLoading
                    ? [
                        const Color(0xFF38BDF8).withOpacity(0.4),
                        const Color(0xFF0284C7).withOpacity(0.4),
                      ]
                    : const [Color(0xFF38BDF8), Color(0xFF0284C7)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: _isLoading
                  ? []
                  : [
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withOpacity(0.3),
                        blurRadius: 18,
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
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Iconsax.login_1,
                          color: Color(0xFF070B12),
                          size: 19,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'تسجيل الدخول',
                          style: TextStyle(
                            color: Color(0xFF070B12),
                            fontSize: 15,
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

  // ============================================================
  // خلفية النيون الزجاجية (Ambient Glowing Background)
  // ============================================================

  Widget _ambientBackgroundGradients() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -70,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF10B981).withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              top: 280,
              left: 20,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withOpacity(0.06),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
