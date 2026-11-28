import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:chatApp/services/screen/Auth/apis.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';

// ============================================================
// RESET PASSWORD SCREEN
// ============================================================

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<ResetPasswordScreen> createState() {
    return _ResetPasswordScreenState();
  }
}

// ============================================================
// STATE
// ============================================================

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // ==========================================================
  // FORM KEY
  // ==========================================================

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ==========================================================
  // STATES
  // ==========================================================

  bool _isLoading = false;

  bool _isPasswordVisible = false;

  bool _isConfirmPasswordVisible = false;

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _passwordController.dispose();

    _confirmPasswordController.dispose();

    super.dispose();
  }

  // ==========================================================
  // RESET PASSWORD
  // ==========================================================

  Future<void> _handleResetPassword() async {
    // --------------------------------------------------------
    // Validate form
    // --------------------------------------------------------

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // --------------------------------------------------------
    // Prevent duplicate requests
    // --------------------------------------------------------

    if (_isLoading) {
      return;
    }

    // --------------------------------------------------------
    // Hide keyboard
    // --------------------------------------------------------

    FocusScope.of(context).unfocus();

    // --------------------------------------------------------
    // Start loading
    // --------------------------------------------------------

    setState(() {
      _isLoading = true;
    });

    // --------------------------------------------------------
    // API URL
    // --------------------------------------------------------

    final Uri url = Uri.parse('$ip/api/password/reset-with-otp');

    try {
      // ------------------------------------------------------
      // Send request
      // ------------------------------------------------------

      final http.Response response = await http.post(
        url,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'email': widget.email.trim(),
          'otp': widget.otp.trim(),
          'password': _passwordController.text,
          'password_confirmation': _confirmPasswordController.text,
        },
      );

      // ------------------------------------------------------
      // Check mounted
      // ------------------------------------------------------

      if (!mounted) {
        return;
      }

      // ------------------------------------------------------
      // Read response safely
      // ------------------------------------------------------

      Map<String, dynamic> responseData = {};

      try {
        final dynamic decodedResponse = json.decode(response.body);

        if (decodedResponse is Map<String, dynamic>) {
          responseData = decodedResponse;
        }
      } catch (_) {
        responseData = {};
      }

      // ------------------------------------------------------
      // Extract message safely
      // ------------------------------------------------------

      final dynamic serverMessage = responseData['message'];

      final String message =
          serverMessage is String && serverMessage.trim().isNotEmpty
              ? serverMessage
              : 'حدث خطأ غير متوقع، حاول مرة أخرى.';

      // ======================================================
      // SUCCESS
      // ======================================================

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _showResultDialog(
          title: 'تم بنجاح',
          description:
              'تم تغيير كلمة المرور بنجاح. '
              'يمكنك الآن تسجيل الدخول باستخدام كلمة المرور الجديدة.',
          type: DialogType.success,
          onDismiss: () {
            if (!mounted) {
              return;
            }

            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        );
      }
      // ======================================================
      // VALIDATION ERROR
      // ======================================================
      else if (response.statusCode == 422) {
        _showResultDialog(
          title: 'بيانات غير صحيحة',
          description: message,
          type: DialogType.warning,
        );
      }
      // ======================================================
      // UNAUTHORIZED / INVALID OTP
      // ======================================================
      else if (response.statusCode == 401 || response.statusCode == 403) {
        _showResultDialog(
          title: 'رمز التحقق غير صالح',
          description: message.isNotEmpty
              ? message
              : 'رمز التحقق منتهي الصلاحية أو غير صحيح.',
          type: DialogType.error,
        );
      }
      // ======================================================
      // SERVER ERROR
      // ======================================================
      else if (response.statusCode >= 500) {
        _showResultDialog(
          title: 'خطأ في الخادم',
          description: 'حدث خطأ في الخادم. حاول مرة أخرى لاحقًا.',
          type: DialogType.error,
        );
      }
      // ======================================================
      // OTHER ERRORS
      // ======================================================
      else {
        _showResultDialog(
          title: 'تعذر تغيير كلمة المرور',
          description: message,
          type: DialogType.error,
        );
      }
    }
    // ========================================================
    // CONNECTION ERROR
    // ========================================================
    catch (_) {
      if (!mounted) {
        return;
      }

      _showResultDialog(
        title: 'فشل الاتصال',
        description:
            'تعذر الاتصال بالخادم. '
            'تأكد من اتصال الإنترنت وحاول مرة أخرى.',
        type: DialogType.error,
      );
    }
    // ========================================================
    // STOP LOADING
    // ========================================================
    finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // RESULT DIALOG
  // ============================================================

  void _showResultDialog({
    required String title,
    required String description,
    required DialogType type,
    VoidCallback? onDismiss,
  }) {
    if (!mounted) {
      return;
    }

    AwesomeDialog(
      context: context,
      dialogType: type,
      animType: AnimType.bottomSlide,
      dismissOnTouchOutside: false,
      dismissOnBackKeyPress: false,
      title: title,
      desc: description,
      titleTextStyle: GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF0F172A),
      ),
      descTextStyle: GoogleFonts.cairo(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF64748B),
        height: 1.8,
      ),
      btnOkText: 'حسنًا',
      btnOkColor: Theme.of(context).primaryColor,
      buttonsTextStyle: GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      btnOkOnPress: () {},
      onDismissCallback: (_) {
        if (onDismiss != null) {
          onDismiss();
        }
      },
    ).show();
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    required bool isVisible,
    required VoidCallback onVisibilityPressed,
  }) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.cairo(
        color: const Color(0xFFA1A1AA),
        fontSize: 13,
        letterSpacing: 2,
      ),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Icon(prefixIcon, color: primaryColor, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 45),
      suffixIcon: IconButton(
        onPressed: onVisibilityPressed,
        icon: Icon(
          isVisible ? Iconsax.eye : Iconsax.eye_slash,
          color: const Color(0xFF71717A),
          size: 20,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
    );
  }

  // ============================================================
  // PASSWORD VALIDATION
  // ============================================================

  String? _validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'حقل كلمة المرور مطلوب.';
    }

    if (value.length < 8) {
      return 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.';
    }

    if (!RegExp(r'[A-Za-z]').hasMatch(value)) {
      return 'يجب أن تحتوي كلمة المرور على حرف واحد على الأقل.';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'يجب أن تحتوي كلمة المرور على رقم واحد على الأقل.';
    }

    return null;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA), // Shadcn light slate background
        // ======================================================
        // APP BAR
        // ======================================================
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: InkWell(
              onTap: () {
                if (_isLoading) {
                  return;
                }
                Navigator.maybePop(context);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE4E4E7)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Color(0xFF09090B),
                  size: 16,
                ),
              ),
            ),
          ),
          title: Text(
            'تعيين كلمة مرور جديدة',
            style: GoogleFonts.cairo(
              color: const Color(0xFF09090B),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),

        // ======================================================
        // BODY
        // ======================================================
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ==================================================
                      // LOCK ICON (Shadcn Clean Design Box)
                      // ==================================================
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: primaryColor.withValues(alpha: 0.2),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Iconsax.lock_1,
                            size: 40,
                            color: primaryColor,
                          ),
                        ),
                      )
                          .animate()
                          .scale(duration: 450.ms, curve: Curves.easeOutBack)
                          .fadeIn(),

                      const SizedBox(height: 24),

                      // ==================================================
                      // TITLE
                      // ==================================================
                      Text(
                        'كلمة مرور جديدة',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF09090B),
                          letterSpacing: -0.5,
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 150.ms)
                          .slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 8),

                      // ==================================================
                      // DESCRIPTION
                      // ==================================================
                      Text(
                        'أدخل كلمة مرور قوية وآمنة لحسابك.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF71717A),
                          height: 1.6,
                        ),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 32),

                      // ==================================================
                      // FORM CARD (Shadcn Clean Border Container)
                      // ==================================================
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
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ==========================================
                            // PASSWORD LABEL
                            // ==========================================
                            Text(
                              'كلمة المرور الجديدة',
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF09090B),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // ==========================================
                            // PASSWORD FIELD
                            // ==========================================
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [
                                AutofillHints.newPassword,
                              ],
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF09090B),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(
                                hintText: '••••••••',
                                prefixIcon: Iconsax.key,
                                isVisible: _isPasswordVisible,
                                onVisibilityPressed: () {
                                  setState(() {
                                    _isPasswordVisible =
                                        !_isPasswordVisible;
                                  });
                                },
                              ),
                              validator: _validatePassword,
                            ),

                            const SizedBox(height: 20),

                            // ==========================================
                            // CONFIRM PASSWORD LABEL
                            // ==========================================
                            Text(
                              'تأكيد كلمة المرور',
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF09090B),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // ==========================================
                            // CONFIRM PASSWORD FIELD
                            // ==========================================
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: !_isConfirmPasswordVisible,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [
                                AutofillHints.newPassword,
                              ],
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF09090B),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(
                                hintText: '••••••••',
                                prefixIcon: Iconsax.lock,
                                isVisible: _isConfirmPasswordVisible,
                                onVisibilityPressed: () {
                                  setState(() {
                                    _isConfirmPasswordVisible =
                                        !_isConfirmPasswordVisible;
                                  });
                                },
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'الرجاء تأكيد كلمة المرور.';
                                }

                                if (value != _passwordController.text) {
                                  return 'كلمتا المرور غير متطابقتين.';
                                }

                                return null;
                              },
                              onFieldSubmitted: (_) {
                                if (!_isLoading) {
                                  _handleResetPassword();
                                }
                              },
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 250.ms)
                          .slideY(begin: 0.08, end: 0),

                      const SizedBox(height: 32),

                      // ==================================================
                      // SUBMIT BUTTON (Shadcn Primary Button)
                      // ==================================================
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleResetPassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            disabledBackgroundColor: primaryColor.withValues(
                              alpha: 0.55,
                            ),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            shadowColor: primaryColor.withValues(alpha: 0.3),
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
                                      Iconsax.tick_circle,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'حفظ كلمة المرور',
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
                      ).animate().fadeIn(delay: 350.ms),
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