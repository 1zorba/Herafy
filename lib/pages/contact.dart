
import 'dart:convert';

import 'package:chatApp/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen>
    with SingleTickerProviderStateMixin {
  static const primary = Color(0xFF6366F1);
  static const secondary = Color(0xFF4F46E5);
  static const bg = Color(0xFFF7F7FC);
  static const dark = Color(0xFF18181B);
  static const grey = Color(0xFF71717A);

  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _subject = TextEditingController();
  final _message = TextEditingController();

  final String _baseUrl = ipClass().ip;

  bool _loading = false;

  late AnimationController _animation;

  @override
  void initState() {
    super.initState();

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _subject.dispose();
    _message.dispose();
    _animation.dispose();
    super.dispose();
  }

  Future<String?> _token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final token = await _token();

    if (token == null) {
      _error('يجب تسجيل الدخول أولاً لإرسال الرسالة.');
      return;
    }

    setState(() => _loading = true);

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/contact'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': _name.text.trim(),
          'email': _email.text.trim(),
          'subject': _subject.text.trim(),
          'message': _message.text.trim(),
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        _clear();

        showDialog(
          context: context,
          barrierColor: Colors.black.withOpacity(.45),
          builder: (_) => const _SuccessDialog(),
        );
      } else {
        String message = 'حدث خطأ أثناء إرسال الرسالة';

        try {
          final data = jsonDecode(response.body);
          message = data['message']?.toString() ?? message;
        } catch (_) {}

        _error(message);
      }
    } catch (_) {
      _error('تعذر الاتصال بالخادم. تأكد من اتصالك بالإنترنت.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _clear() {
    _name.clear();
    _email.clear();
    _subject.clear();
    _message.clear();
  }

  void _error(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: dark,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFF87171),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: _animation,
              curve: Curves.easeOut,
            ),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, .05),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animation,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _appBar(),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 35),
                    sliver: SliverToBoxAdapter(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _hero(),
                            const SizedBox(height: 18),
                            _miniCards(),
                            const SizedBox(height: 18),
                            _formCard(),
                            const SizedBox(height: 20),
                            _footer(),
                          ],
                        ),
                      ),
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
  // APP BAR
  // ============================================================

  Widget _appBar() {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      expandedHeight: 70,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 19,
          color: dark,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Row(
        children: [
          _IconBox(
            icon: Icons.support_agent_rounded,
            size: 42,
          ),
          SizedBox(width: 11),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مركز الدعم',
                style: TextStyle(
                  color: dark,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'نحن هنا من أجلك',
                style: TextStyle(
                  color: grey,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HERO
  // ============================================================

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [secondary, primary],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(.28),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -45,
            top: -55,
            child: _circle(140, .08),
          ),
          Positioned(
            right: -60,
            bottom: -70,
            child: _circle(170, .06),
          ),
          Positioned(
            right: 70,
            top: -25,
            child: _circle(55, .07),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.15),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: Colors.white.withOpacity(.18),
                  ),
                ),
                child: const Icon(
                  Icons.forum_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 21),
              const Text(
                'كيف يمكننا\nمساعدتك؟',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  height: 1.08,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'أخبرنا بما تحتاجه، وسيتولى فريقنا\nمساعدتك في أقرب وقت ممكن.',
                style: TextStyle(
                  color: Colors.white.withOpacity(.78),
                  height: 1.6,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.11),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: Colors.white.withOpacity(.13),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 15,
                      color: Color(0xFFFDE68A),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'دعم سريع وموثوق',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  // ============================================================
  // MINI CARDS
  // ============================================================

  Widget _miniCards() {
    final items = [
      (Icons.shield_outlined, 'آمن', 'بياناتك محمية'),
      (Icons.bolt_rounded, 'سريع', 'استجابة مميزة'),
      (Icons.headset_mic_outlined, 'دعم', 'فريق متخصص'),
    ];

    return Row(
      children: items.map((item) {
        final index = items.indexOf(item);

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 5,
              right: index == items.length - 1 ? 0 : 5,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFE8E8F0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.035),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(.09),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item.$1,
                      color: secondary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.$2,
                    style: const TextStyle(
                      color: dark,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.$3,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: grey,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // FORM CARD
  // ============================================================

  Widget _formCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0xFFE8E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.045),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primary.withOpacity(.14),
                      secondary.withOpacity(.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: secondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أرسل لنا رسالة',
                    style: TextStyle(
                      color: dark,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'سنعود إليك بأقرب وقت',
                    style: TextStyle(
                      color: grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          _field(
            controller: _name,
            label: 'الاسم الكامل',
            hint: 'اكتب اسمك هنا',
            icon: Icons.person_outline_rounded,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'الرجاء إدخال اسمك';
              }
              if (v.trim().length < 2) {
                return 'الاسم قصير جدًا';
              }
              return null;
            },
          ),

          _space(),

          _field(
            controller: _email,
            label: 'البريد الإلكتروني',
            hint: 'example@email.com',
            icon: Icons.alternate_email_rounded,
            keyboard: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'الرجاء إدخال بريدك الإلكتروني';
              }

              if (!RegExp(
                r'^[\w\.-]+@[\w\.-]+\.\w+$',
              ).hasMatch(v.trim())) {
                return 'صيغة البريد الإلكتروني غير صحيحة';
              }

              return null;
            },
          ),

          _space(),

          _field(
            controller: _subject,
            label: 'موضوع الرسالة',
            hint: 'ما الذي تريد الاستفسار عنه؟',
            icon: Icons.subject_rounded,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'الرجاء إدخال موضوع الرسالة';
              }
              return null;
            },
          ),

          _space(),

          _field(
            controller: _message,
            label: 'رسالتك',
            hint: 'اكتب تفاصيل رسالتك هنا...',
            icon: Icons.chat_bubble_outline_rounded,
            maxLines: 6,
            keyboard: TextInputType.multiline,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'الرجاء كتابة رسالتك';
              }
              if (v.trim().length < 10) {
                return 'اكتب تفاصيل أكثر عن طلبك';
              }
              return null;
            },
          ),

          const SizedBox(height: 23),
          _button(),
        ],
      ),
    );
  }

  Widget _space() => const SizedBox(height: 17);

  // ============================================================
  // FIELD
  // ============================================================

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF27272A),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboard,
          maxLines: maxLines,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            color: dark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintTextDirection: TextDirection.rtl,
            hintStyle: const TextStyle(
              color: Color(0xFFA1A1AA),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: const Color(0xFFFAFAFC),
            prefixIcon: Padding(
              padding: EdgeInsets.only(
                bottom: maxLines > 1 ? 72 : 0,
              ),
              child: Icon(
                icon,
                size: 19,
                color: const Color(0xFF85858F),
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            errorStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            border: _border(),
            enabledBorder: _border(),
            focusedBorder: _border(
              color: primary,
              width: 1.5,
            ),
            errorBorder: _border(
              color: const Color(0xFFEF4444),
            ),
            focusedErrorBorder: _border(
              color: const Color(0xFFEF4444),
              width: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border({
    Color color = const Color(0xFFE5E5ED),
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }

  // ============================================================
  // BUTTON
  // ============================================================

  Widget _button() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 57,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [secondary, primary],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(.28),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _loading ? null : _send,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _loading
                  ? const Row(
                      key: ValueKey('loading'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'جاري الإرسال...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    )
                  : const Row(
                      key: ValueKey('send'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                        SizedBox(width: 9),
                        Text(
                          'إرسال الرسالة',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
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
  // FOOTER
  // ============================================================

  Widget _footer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 14,
          color: primary.withOpacity(.65),
        ),
        const SizedBox(width: 6),
        const Text(
          'بياناتك آمنة ولن تستخدم إلا لمعالجة طلبك',
          style: TextStyle(
            color: grey,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ================================================================
// ICON BOX
// ================================================================

class _IconBox extends StatelessWidget {
  final IconData icon;
  final double size;

  const _IconBox({
    required this.icon,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6366F1),
            Color(0xFF4F46E5),
          ],
        ),
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: size * .52,
      ),
    );
  }
}

// ================================================================
// SUCCESS DIALOG
// ================================================================

class _SuccessDialog extends StatelessWidget {
  const _SuccessDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(27),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.15),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF6366F1).withOpacity(.14),
                    const Color(0xFF4F46E5).withOpacity(.08),
                  ],
                ),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF4F46E5),
                size: 42,
              ),
            ),
            const SizedBox(height: 21),
            const Text(
              'تم إرسال رسالتك ✨',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF18181B),
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'وصلت رسالتك بنجاح، وسيتواصل معك\nفريق الدعم في أقرب وقت ممكن.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF71717A),
                height: 1.6,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 23),
            SizedBox(
              width: double.infinity,
              height: 49,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF4F46E5),
                      Color(0xFF6366F1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(context),
                    child: const Center(
                      child: Text(
                        'رائع',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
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
}