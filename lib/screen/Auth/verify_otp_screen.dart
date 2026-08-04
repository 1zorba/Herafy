// lib/screen/Auth/verify_otp_screen.dart

import 'dart:async';
import 'package:chatApp/screen/Auth/reset_password_screen.dart';
import 'package:chatApp/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
 
 class VerifyOtpScreen extends StatefulWidget {

  final String email; // نستقبل البريد الإلكتروني من الشاشة السابقة

  const VerifyOtpScreen({super.key, required this.email} );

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
    final url = Uri.parse('$ip/api/password/verify-otp' );

    try {
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json'},
        body: {
          'email': widget.email,
          'otp': _otpController.text.trim( ),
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

    // نفس منطق الإرسال في الشاشة السابقة
    final url = Uri.parse('$ip/api/password/send-otp' );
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
      btnOkOnPress: () {},
      onDismissCallback: (_) {
        if (onDismiss != null) onDismiss();
      },
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التحقق من الكود'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.password_rounded, size: 80, color: Theme.of(context).primaryColor.withOpacity(0.7)),
                const SizedBox(height: 20),
                const Text(
                  'أدخل كود التحقق',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'لقد أرسلنا كودًا مكونًا من 6 أرقام إلى بريدك الإلكتروني:\n${widget.email}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  style: const TextStyle(fontSize: 22, letterSpacing: 12),
                  decoration: InputDecoration(
                    labelText: 'الكود',
                    counterText: '', // لإخفاء عداد الأحرف
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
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
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleVerifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white))
                      : const Text('تحقق', style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('لم تستلم الكود؟'),
                    TextButton(
                      onPressed: _canResend ? _handleResendOtp : null,
                      child: Text(
                        _canResend ? 'إعادة الإرسال' : 'إعادة الإرسال بعد $_countdown ثانية',
                        style: TextStyle(color: _canResend ? Theme.of(context).primaryColor : Colors.grey),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
