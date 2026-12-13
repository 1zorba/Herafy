import 'dart:async';
import 'dart:convert';
import 'package:chatApp/services/screen/Auth/reset_password_screen.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:http/http.dart' as http;

// الحزم الإبداعية المطلوبة
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String email; // نستقبل البريد الإلكتروني من الشاشة السابقة

  const VerifyOtpScreen({super.key, required this.email});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final String ip = ipClass().ip;

  // --- متغيرات خاصة بمؤقت إعادة الإرسال ---
  bool _canResend = false;
  int _countdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer(); // بدء المؤقت عند فتح الشاشة
  }

  @override
  void dispose() {
    _timer?.cancel(); // إلغاء المؤقت عند إغلاق الشاشة لمنع تسرب الذاكرة
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _canResend = false;
    _countdown = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        _timer?.cancel();
      }
    });
  }

  Future<void> _handleVerifyOtp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    final url = Uri.parse('$ip/api/password/verify-otp');

    try {
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json'},
        body: {
          'email': widget.email,
          'otp': _otpController.text.trim(),
        },
      );

      if (!mounted) return;
      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // --- عند النجاح ---
        _showResultDialog(
          'نجاح',
          'تم التحقق من الكود بنجاح.',
          DialogType.success,
          onDismiss: () {
            // الانتقال إلى شاشة إدخال كلمة المرور الجديدة
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ResetPasswordScreen(
                  email: widget.email,
                  otp: _otpController.text.trim(),
                ),
              ),
            );
          },
        );
      } else {
        // --- عند الفشل (الكود خاطئ أو منتهي الصلاحية) ---
        _showResultDialog('خطأ', responseData['message'] ?? 'حدث خطأ', DialogType.error);
      }
    } catch (e) {
      _showResultDialog('خطأ فادح', 'فشل الاتصال بالخادم.', DialogType.error);
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  // --- دالة إعادة إرسال الكود ---
  Future<void> _handleResendOtp() async {
    if (!_canResend) return;

    final url = Uri.parse('$ip/api/password/send-otp');
    try {
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json'},
        body: {'email': widget.email},
      );

      if (response.statusCode == 200) {
        _showResultDialog('تم الإرسال', 'تم إرسال كود جديد بنجاح.', DialogType.info);
        _startTimer(); // إعادة تشغيل المؤقت
      } else {
        _showResultDialog('خطأ', 'فشل إرسال الكود الجديد.', DialogType.error);
      }
    } catch (e) {
      _showResultDialog('خطأ فادح', 'فشل الاتصال بالخادم.', DialogType.error);
    }
  }

  void _showResultDialog(String title, String desc, DialogType type, {VoidCallback? onDismiss}) {
    AwesomeDialog(
      context: context,
      dialogType: type,
      animType: AnimType.bottomSlide,
      title: title,
      desc: desc,
      titleTextStyle: GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF09090B),
      ),
      descTextStyle: GoogleFonts.cairo(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF71717A),
        height: 1.6,
      ),
      btnOkOnPress: () {},
      onDismissCallback: (_) {
        if (onDismiss != null) onDismiss();
      },
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA), // خلفية ناعمة بنمط Shadcn
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE4E4E7)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Color(0xFF09090B),
                ),
              ),
            ),
          ),
          title: Text(
            'التحقق من الكود',
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF09090B),
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // أيقونة بصريّة فخمة متناسقة
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.08),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: primaryColor.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Iconsax.shield_security,
                            size: 44,
                            color: primaryColor,
                          ),
                        ),
                      )
                          .animate()
                          .scale(duration: 400.ms, curve: Curves.easeOutBack)
                          .fadeIn(),

                      const SizedBox(height: 28),

                      Text(
                        'أدخل كود التحقق',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF09090B),
                          letterSpacing: -0.5,
                        ),
                      ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 8),

                      Text(
                        'لقد أرسلنا كودًا مكونًا من 6 أرقام إلى بريدك الإلكتروني:\n${widget.email}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          color: const Color(0xFF71717A), // Shadcn Muted Text
                          height: 1.6,
                        ),
                      ).animate().fadeIn(delay: 250.ms),

                      const SizedBox(height: 36),

                      // كرت الحقل الاحترافي
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(0xFFE4E4E7),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'كود التحقق (6 أرقام)',
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF09090B),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              maxLength: 6,
                              style: GoogleFonts.cairo(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 16,
                                color: const Color(0xFF09090B),
                              ),
                              decoration: InputDecoration(
                                counterText: '', // لإخفاء عداد الأحرف
                                hintText: '------',
                                hintStyle: GoogleFonts.cairo(
                                  color: const Color(0xFFA1A1AA),
                                  letterSpacing: 12,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF4F4F5),
                                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFE4E4E7), width: 1.2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: primaryColor, width: 2),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.2),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
                                ),
                                errorStyle: GoogleFonts.cairo(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFEF4444),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'الرجاء إدخال الكود.';
                                }
                                if (value.length != 6) {
                                  return 'يجب أن يتكون الكود من 6 أرقام.';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) {
                                if (!_isLoading) {
                                  _handleVerifyOtp();
                                }
                              },
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 350.ms)
                          .slideY(begin: 0.08, end: 0),

                      const SizedBox(height: 28),

                      // زر التحقق الأساسي
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleVerifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            disabledBackgroundColor: primaryColor.withOpacity(0.55),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            shadowColor: primaryColor.withOpacity(0.3),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Iconsax.verify,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'تحقق من الكود',
                                      style: GoogleFonts.cairo(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ).animate().fadeIn(delay: 450.ms),

                      const SizedBox(height: 20),

                      // قسم إعادة الإرسال
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'لم تستلم الكود؟',
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF71717A),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextButton(
                            onPressed: _canResend ? _handleResendOtp : null,
                            child: Text(
                              _canResend ? 'إعادة الإرسال' : 'إعادة الإرسال بعد $_countdown ث',
                              style: GoogleFonts.cairo(
                                color: _canResend ? primaryColor : const Color(0xFFA1A1AA),
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 550.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}