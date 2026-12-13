// lib/screen/my_job_requests_screen.dart

import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/services/screen/Auth/apis.dart';
import 'package:chatApp/services/widgets/ipFun.dart';

class MyJobRequestsScreen extends StatefulWidget {
  const MyJobRequestsScreen({super.key});

  @override
  State<MyJobRequestsScreen> createState() => _MyJobRequestsScreenState();
}

class _MyJobRequestsScreenState extends State<MyJobRequestsScreen> {
  final String ip = ipClass().ip;

  static const Color bgDark = Color(0xFF080C14);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color purpleAccent = Color(0xFFA855F7);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color errorAccent = Color(0xFFF43F5E);
  static const Color amberAccent = Color(0xFFFBBF24);
  static const Color textMuted = Color(0xFF94A3B8);

  List<dynamic>? _requests;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final loadedRequests = await apiUser().getMyJobRequests();
      setState(() {
        _requests = loadedRequests;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _respondToRequest(int requestId, String status) async {
    HapticFeedback.lightImpact();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      _showAwesomeDialog(
        'خطأ في الجلسة',
        'جلسة المستخدم غير صالحة، يرجى إعادة تسجيل الدخول.',
        DialogType.error,
      );
      return;
    }

    final url = Uri.parse('$ip/api/job-requests/$requestId/respond');

    try {
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'status': status}),
      );

      if (response.statusCode == 200) {
        _showAwesomeDialog(
          'تم الرد',
          status == 'accepted'
              ? 'تم قبول طلب العمل بنجاح!'
              : 'تم رفض طلب العمل.',
          DialogType.success,
        );

        setState(() {
          _requests?.removeWhere((request) => request['id'] == requestId);
        });
      } else {
        String errorMsg = 'تعذر الرد على الطلب حالياً';
        try {
          final errorBody = json.decode(response.body);
          if (errorBody['message'] != null) {
            errorMsg = errorBody['message'];
          }
        } catch (_) {}
        _showAwesomeDialog('فشل الإجراء', errorMsg, DialogType.error);
      }
    } catch (e) {
      _showAwesomeDialog(
        'خطأ اتصال',
        'حدث خطأ في الاتصال بالخادم: $e',
        DialogType.error,
      );
    }
  }

  void _showAwesomeDialog(String title, String desc, DialogType dialogType) {
    if (!mounted) return;
    AwesomeDialog(
      context: context,
      dialogType: dialogType,
      animType: AnimType.scale,
      title: title,
      desc: desc,
      btnOkOnPress: () {},
      btnOkColor: dialogType == DialogType.success
          ? emeraldAccent
          : errorAccent,
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  _buildGlassAppBar(context),
                  if (_isLoading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: cyanAccent,
                        ),
                      ),
                    )
                  else if (_error != null)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildErrorState(),
                    )
                  else if (_requests == null || _requests!.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final request = _requests![index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child:
                                JobRequestCard(
                                      requestData: request,
                                      onRespond: (status) => _respondToRequest(
                                        request['id'],
                                        status,
                                      ),
                                    )
                                    .animate()
                                    .fadeIn(
                                      delay: (40 * index).ms,
                                      duration: 260.ms,
                                    )
                                    .slideY(begin: 0.04, end: 0),
                          );
                        }, childCount: _requests!.length),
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

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.maybePop(context),
            ),
            Column(
              children: [
                Text(
                  'طلبات العمل الواردة',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'عروض التوظيف والمهام الموجهة إليك',
                  style: GoogleFonts.cairo(
                    color: textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            _glassIconButton(icon: Iconsax.refresh_2, onTap: _loadRequests),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: cyanAccent.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: cyanAccent.withOpacity(0.28)),
                    ),
                    child: const Icon(
                      Iconsax.briefcase,
                      color: cyanAccent,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد طلبات عمل حالياً',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'عندما يرسل لك أحد أصحاب الأعمال أو العملاء طلباً جديداً، سيظهر هنا مباشرة لاتخاذ الإجراء المناسب.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: textMuted,
                      fontSize: 12,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: errorAccent.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: errorAccent.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: errorAccent.withOpacity(0.28)),
                    ),
                    child: const Icon(
                      Iconsax.warning_2,
                      color: errorAccent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'خطأ في تحميل الطلبات',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _error ?? 'تعذر الاتصال بالخادم، يرجى المحاولة لاحقاً',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: textMuted,
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _loadRequests,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: Text(
                      'إعادة المحاولة',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cyanAccent,
                      foregroundColor: bgDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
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

  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }

  Widget _ambientBackgroundGradients() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cyanAccent.withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 320,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: purpleAccent.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 10,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: emeraldAccent.withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// بطاقة طلب العمل العصرية الزجاجية (JobRequestCard)
// ============================================================

class JobRequestCard extends StatelessWidget {
  final Map<String, dynamic> requestData;
  final Function(String status) onRespond;

  const JobRequestCard({
    super.key,
    required this.requestData,
    required this.onRespond,
  });

  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color purpleAccent = Color(0xFFA855F7);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color errorAccent = Color(0xFFF43F5E);
  static const Color amberAccent = Color(0xFFFBBF24);
  static const Color textMuted = Color(0xFF94A3B8);

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return emeraldAccent;
      case 'rejected':
        return errorAccent;
      case 'pending':
      default:
        return amberAccent;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      case 'pending':
      default:
        return 'قيد الانتظار';
    }
  }

  @override
  Widget build(BuildContext context) {
    final employer = requestData['employer'];
    final status = requestData['status'] ?? 'pending';
    final statusColor = _getStatusColor(status);
    final isPending = status == 'pending';

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withOpacity(0.09),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.24),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // صورة صاحب العمل محاطة بإطار نيون متدرج
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [cyanAccent, purpleAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cyanAccent.withOpacity(0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: (employer != null && employer['image_url'] != null)
                          ? Image.network(
                              employer['image_url'],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _buildAvatarFallback(employer),
                            )
                          : _buildAvatarFallback(employer),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // اسم صاحب العمل وتفاصيل الطلب
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                employer?['name'] ?? 'صاحب عمل غير مسجل',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Iconsax.verify,
                              color: cyanAccent,
                              size: 14,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Iconsax.briefcase,
                              size: 13,
                              color: textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'طلب توظيف مباشر',
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                color: textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // شارة الحالة المشعة
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4.5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: statusColor.withOpacity(0.35),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withOpacity(0.6),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _getStatusText(status),
                          style: GoogleFonts.cairo(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // أزرار اتخاذ القرار التفاعلية (قبول / رفض)
              if (isPending) ...[
                const SizedBox(height: 14),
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    // زر قبول الطلب
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => onRespond('accepted'),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: emeraldAccent.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: emeraldAccent.withOpacity(0.35),
                                  width: 0.9,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Iconsax.tick_circle,
                                    color: emeraldAccent,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'قبول الطلب',
                                    style: GoogleFonts.cairo(
                                      color: emeraldAccent,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // زر رفض الطلب
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => onRespond('rejected'),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: errorAccent.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: errorAccent.withOpacity(0.3),
                                  width: 0.9,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Iconsax.close_circle,
                                    color: errorAccent,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'رفض الطلب',
                                    style: GoogleFonts.cairo(
                                      color: errorAccent,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarFallback(dynamic employer) {
    final String name = employer?['name']?.toString() ?? 'ح';
    final String initial = name.trim().isNotEmpty
        ? name.trim().characters.first
        : 'ح';

    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: GoogleFonts.cairo(
          color: cyanAccent,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
