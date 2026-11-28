// lib/services/screen/Home/conversations_screen.dart

import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chatApp/services/screen/Home/chat_screen.dart';
import 'package:chatApp/services/widgets/ipFun.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final String ip = ipClass().ip;
  List<dynamic> _conversations = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const Color bgDark = Color(0xFF080C14);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color purpleAccent = Color(0xFFA855F7);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color errorAccent = Color(0xFFF43F5E);
  static const Color textMuted = Color(0xFF94A3B8);

  @override
  void initState() {
    super.initState();
    _fetchConversations();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _fetchConversations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final token = await _getToken();
    if (token == null) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            "لم يتم العثور على رمز المصادقة. يرجى إعادة تسجيل الدخول.";
        _isLoading = false;
      });
      return;
    }

    try {
      final url = Uri.parse('$ip/api/chat/conversations');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _conversations = data;
          _isLoading = false;
        });
      } else {
        String msg = "فشل تحميل المحادثات (رمز الخطأ: ${response.statusCode})";
        try {
          final errorData = json.decode(response.body);
          if (errorData['message'] != null) {
            msg = errorData['message'];
          }
        } catch (_) {}
        setState(() {
          _errorMessage = msg;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = "حدث خطأ أثناء الاتصال بالخادم: ${e.toString()}";
        _isLoading = false;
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
              child: RefreshIndicator(
                onRefresh: _fetchConversations,
                color: cyanAccent,
                backgroundColor: const Color(0xFF0F172A),
                strokeWidth: 2.2,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    _buildGlassAppBar(),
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
                    else if (_errorMessage != null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildErrorState(),
                      )
                    else if (_conversations.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildEmptyState(),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final conversation = _conversations[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildConversationTile(
                                conversation,
                                index,
                              ),
                            );
                          }, childCount: _conversations.length),
                        ),
                      ),
                  ],
                ),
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

  Widget _buildGlassAppBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: cyanAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cyanAccent.withOpacity(0.28)),
              ),
              child: const Icon(
                Iconsax.messages_1,
                color: cyanAccent,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'محادثاتي',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'تواصل مباشر وفوري مع الفنيين والعملاء',
                    style: GoogleFonts.cairo(
                      color: textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            _glassIconButton(
              icon: Iconsax.refresh_2,
              onTap: () {
                HapticFeedback.lightImpact();
                _fetchConversations();
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Conversation Tile (Glassmorphic Card)
  // ============================================================

  Widget _buildConversationTile(dynamic conversation, int index) {
    final partnerName = conversation['name'] ?? 'مستخدم غير معروف';
    final partnerId = conversation['id'];
    final partnerImage = conversation['profile_image'];
    final unreadCount = conversation['unread_count'] ?? 0;
    final lastMessage = conversation['last_message'] ?? '';
    final hasUnread = unreadCount > 0;

    return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                splashColor: cyanAccent.withOpacity(0.12),
                highlightColor: cyanAccent.withOpacity(0.04),
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (partnerId == null) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        receiverId: partnerId,
                        receiverName: partnerName,
                        receiverImageUrl:
                            partnerImage != null &&
                                partnerImage.toString().trim().isNotEmpty
                            ? '$ip/storage/$partnerImage'
                            : null,
                      ),
                    ),
                  ).then((_) => _fetchConversations());
                },
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: hasUnread
                        ? cyanAccent.withOpacity(0.05)
                        : Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: hasUnread
                          ? cyanAccent.withOpacity(0.35)
                          : Colors.white.withOpacity(0.08),
                      width: hasUnread ? 1.2 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.24),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // صورة الطرف الآخر مع مؤشر نيون للمحادثات غير المقروءة
                      Stack(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: hasUnread
                                    ? [cyanAccent, purpleAccent]
                                    : [
                                        Colors.white.withOpacity(0.15),
                                        Colors.white.withOpacity(0.05),
                                      ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: hasUnread
                                  ? [
                                      BoxShadow(
                                        color: cyanAccent.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: ClipOval(
                              child:
                                  (partnerImage != null &&
                                      partnerImage.toString().trim().isNotEmpty)
                                  ? Image.network(
                                      '$ip/storage/$partnerImage',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _buildAvatarFallback(partnerName),
                                    )
                                  : _buildAvatarFallback(partnerName),
                            ),
                          ),
                          Positioned(
                            bottom: 1,
                            right: 1,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: emeraldAccent,
                                shape: BoxShape.circle,
                                border: Border.all(color: bgDark, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 14),

                      // تفاصيل المحادثة (الاسم وآخر رسالة)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    partnerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      fontWeight: hasUnread
                                          ? FontWeight.w900
                                          : FontWeight.w700,
                                      fontSize: 14.5,
                                      color: Colors.white,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                                if (hasUnread) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [cyanAccent, Color(0xFF0284C7)],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: cyanAccent.withOpacity(0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      unreadCount.toString(),
                                      style: GoogleFonts.cairo(
                                        color: const Color(0xFF080C14),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lastMessage.isNotEmpty
                                  ? lastMessage
                                  : 'اضغط لبدء المحادثة المباشرة...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                color: hasUnread
                                    ? const Color(0xFFE2E8F0)
                                    : textMuted,
                                fontWeight: hasUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // مؤشر السهم الزجاجي
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.07),
                          ),
                        ),
                        child: const Icon(
                          Iconsax.arrow_left_2,
                          color: textMuted,
                          size: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: (35 * index).ms, duration: 250.ms)
        .slideY(begin: 0.04, end: 0);
  }

  Widget _buildAvatarFallback(String name) {
    final char = name.isNotEmpty ? name.characters.first : 'ح';
    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: Text(
        char,
        style: GoogleFonts.cairo(
          color: cyanAccent,
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
      ),
    );
  }

  // ============================================================
  // Empty & Error States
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
                      Iconsax.message_text_1,
                      color: cyanAccent,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد محادثات حتى الآن',
                    style: GoogleFonts.cairo(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'عندما تبدأ بالتواصل مع المهنيين أو العملاء ستظهر كافة الرسائل والمحادثات المباشرة هنا.',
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
                    'تعذر تحميل المحادثات',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _errorMessage ??
                        'حدث خطأ في الاتصال بالخادم، يرجى المحاولة لاحقاً.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: textMuted,
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _fetchConversations,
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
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
