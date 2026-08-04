// lib/screen/Auth/forgot_password_screen.dart

import 'package:chatApp/screen/Auth/apiLogin.dart';
import 'package:chatApp/screen/Auth/verify_otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// استيراد الشاشة التالية التي سنقوم بإنشائها
 

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key} );

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // مفتاح للتحقق من صحة الحقل
  bool _isLoading = false;

  // --- دالة إرسال طلب الكود إلى Laravel ---
  Future<void> _handleSendRequest() async {
    // التحقق من أن الحقل ليس فارغًا
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

     final url = Uri.parse('$ip/api/password/send-otp' );

    try {
      final response = await http.post(
        url,
        headers: {'Accept': 'application/json'},
        body: {'email': _emailController.text.trim( )},
      );

      if (!mounted) return; // تحقق من أن الويدجت لا يزال موجودًا

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // --- عند النجاح ---
        _showResultDialog(
          'تم الإرسال',
          'تم إرسال كود التحقق إلى بريدك الإلكتروني بنجاح.',
          DialogType.success,
          onDismiss: () {
            // الانتقال إلى شاشة إدخال الكود بعد إغلاق رسالة النجاح
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VerifyOtpScreen(email: _emailController.text.trim()),
              ),
            );
          },
        );
      } else {
        // --- عند الفشل (مثلاً، الإيميل غير موجود) ---
        _showResultDialog('خطأ', responseData['message'] ?? 'حدث خطأ غير متوقع', DialogType.error);
      }
    } catch (e) {
      // --- عند فشل الاتصال بالخادم ---
      _showResultDialog('خطأ فادح', 'فشل الاتصال بالخادم. يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.', DialogType.error);
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  // --- دالة لعرض رسائل التنبيه ---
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
        title: const Text('استعادة كلمة المرور'),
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
                Icon(Icons.email_outlined, size: 80, color: Theme.of(context).primaryColor.withOpacity(0.7)),
                const SizedBox(height: 20),
                const Text(
                  'إعادة تعيين كلمة المرور',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'أدخل بريدك الإلكتروني المسجل أدناه لتلقي كود التحقق.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    prefixIcon: const Icon(Icons.alternate_email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'حقل البريد الإلكتروني مطلوب.';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'الرجاء إدخال بريد إلكتروني صالح.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSendRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : const Text(
                          'إرسال الكود',
                          style: TextStyle(fontSize: 18, color: Colors.white),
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
