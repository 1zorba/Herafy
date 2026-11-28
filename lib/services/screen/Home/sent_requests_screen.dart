// lib/services/screen/Home/sent_requests_screen.dart

import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:chatApp/services/screen/Home/widgets/get_tatues_color.dart';

class SentRequestsScreen extends StatefulWidget {
  const SentRequestsScreen({super.key});

  @override
  State<SentRequestsScreen> createState() => _SentRequestsScreenState();
}

class _SentRequestsScreenState extends State<SentRequestsScreen> {
  String ip = ipClass().ip;
  List<dynamic>? _sentRequests;
  bool _isLoading = true;
  String? _error;

  final Color bgDark = const Color(0xFF080C14);
  final Color cyanAccent = const Color(0xFF38BDF8);
  final Color purpleAccent = const Color(0xFFA855F7);
  final Color emeraldAccent = const Color(0xFF10B981);
  final Color amberAccent = const Color(0xFFFBBF24);
  final Color errorAccent = const Color(0xFFF43F5E);

  @override
  void initState() {
    super.initState();
    _loadSentRequests();
  }

  Future<void> _loadSentRequests() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      setState(() {
        _isLoading = false;
        _error = 'جلسة المستخدم غير صالحة، يرجى تسجيل الدخول مجدداً.';
      });
      return;
    }

    final url = Uri.parse('$ip/api/sent-job-requests');

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _sentRequests = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _error = 'فشل تحميل الطلبات (رمز الخطأ: ${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'حدث خطأ في الاتصال بالخادم: $e';
      });
    }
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
                    SliverFillRemaining(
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
                  else if (_sentRequests == null || _sentRequests!.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    )
                  else
                    _buildRequestsListSliver(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Glass AppBar
  // ============================================================

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.pop(context),
            ),
            const Column(
              children: [
                Text(
                  'طلباتي المرسلة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'متابعة حالة الطلبات الموجهة للحرفيين',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            _glassIconButton(icon: Iconsax.refresh_2, onTap: _loadSentRequests),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // قائمة الطلبات المرسلة (Sliver List)
  // ============================================================

  Widget _buildRequestsListSliver() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final request = _sentRequests![index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SentRequestCard(
              requestData: request,
              cyanAccent: cyanAccent,
            ),
          );
        }, childCount: _sentRequests!.length),
      ),
    );
  }

  // ============================================================
  // شاشات الحالة (فارغ وخطأ)
  // ============================================================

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
                border: Border.all(color: Colors.white.withOpacity(0.09)),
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
                    child: Icon(Iconsax.send_2, color: cyanAccent, size: 32),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'لم تقم بإرسال أي طلبات بعد',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'ستظهر هنا جميع طلبات العمل المباشرة التي ترسلها للحرفيين والمهنيين لمتابعة قبولها.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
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
                border: Border.all(color: Colors.white.withOpacity(0.09)),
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
                    child: Icon(
                      Iconsax.warning_2,
                      color: errorAccent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذر تحميل الطلبات',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _error ?? 'تعذر الاتصال بالخادم، يرجى المحاولة لاحقاً',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _loadSentRequests,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: const Text(
                      'إعادة المحاولة',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cyanAccent,
                      foregroundColor: const Color(0xFF080C14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
// بطاقة الطلب المرسل الزجاجية (SentRequestCard)
// ============================================================

class SentRequestCard extends StatelessWidget {
  final Map<String, dynamic> requestData;
  final Color cyanAccent;

  const SentRequestCard({
    super.key,
    required this.requestData,
    required this.cyanAccent,
  });

  @override
  Widget build(BuildContext context) {
    final worker = requestData['worker'];
    final status = requestData['status'] ?? 'pending';
    final statusColor = getStatusColor(status);
    final statusIcon = getStatusIcon(status);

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
                color: Colors.black.withOpacity(0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              // صورة العامل بهالة نيون دائرية
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [cyanAccent, const Color(0xFFA855F7)],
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
                  child: (worker != null && worker['image_url'] != null)
                      ? Image.network(
                          worker['image_url'],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _buildAvatarFallback(worker),
                        )
                      : _buildAvatarFallback(worker),
                ),
              ),

              const SizedBox(width: 14),

              // بيانات وتفاصيل الطلب المرسل
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'طلب إلى: ${worker?['name'] ?? 'عامل غير مسجل'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Iconsax.verify, color: cyanAccent, size: 14),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Iconsax.briefcase,
                          size: 13,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'المهنة: ${worker?['profession'] ?? 'غير محدد'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF94A3B8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // شارة حالة الطلب المضيئة (Status Badge)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: statusColor.withOpacity(0.32),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 5),
                    Text(
                      translateStatus(status),
                      style: TextStyle(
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
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.04, end: 0);
  }

  Widget _buildAvatarFallback(dynamic worker) {
    final String name = worker?['name']?.toString() ?? 'ح';
    final String initial = name.trim().isNotEmpty
        ? name.trim().characters.first
        : 'ح';

    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: cyanAccent,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
