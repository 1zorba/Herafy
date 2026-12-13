// lib/screen/chat_screen.dart
import 'dart:async';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:chatApp/services/data/services/chat_service.dart';
import 'package:chatApp/services/models/chat_message.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
  
class ChatScreen extends StatefulWidget {
  final int receiverId;
  final String receiverName;
  final String? receiverImageUrl;

  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
    this.receiverImageUrl,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _isLoadingMessages = true;
  int? _currentUserId;
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late final String _baseUrl;
  late final ChatService _chatService;
  // ----------------------------------------------------
  // بيانات المستلم (Receiver Data) - يتم جلبها من API
  // ----------------------------------------------------
  String? _receiverPhone;
  String? _receiverImageUrl;
  late String _receiverName;
  bool _isReceiverLoading = true;
  bool _isTyping = false; // وضع ليلي مع حفظ الحالة
  bool _isDarkMode = false;

  @override
 void initState() {
  super.initState();

  _baseUrl = ipClass().ip;
  _chatService = ChatService(baseUrl: _baseUrl);

  _receiverName = widget.receiverName;
  _receiverImageUrl = _parseImageUrl(widget.receiverImageUrl);

  _messageController.addListener(_onTextMessageChanged);

  _loadDarkMode();
  _initializeChat();
}

  @override
  void dispose() {
    _timer?.cancel();
    _messageController.removeListener(_onTextMessageChanged);
    _messageController.dispose();
    _scrollController.dispose();
    _audioPlayer.dispose();
    _chatService.dispose();
    super.dispose();
  }

  void _onTextMessageChanged() {
    final textHasContent = _messageController.text.trim().isNotEmpty;
    if (textHasContent != _isTyping) {
      setState(() => _isTyping = textHasContent);
    }
  }

  /// تحويل أي مسار صورة (سواء كان نسبيًا أم رابطًا كاملاً) إلى URL صالح
  String? _parseImageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;
    final cleanUrl = rawUrl.trim();
    if (cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')) {
      return cleanUrl;
    }
    if (cleanUrl.startsWith('/')) {
      return '$_baseUrl$cleanUrl';
    }
    return '$_baseUrl/$cleanUrl';
  }

  Future _initializeChat() async {
    await Future.wait([
      _loadCurrentUserId(),
      _fetchReceiverDetails(),
    ]);
    await _fetchMessages();

    if (!mounted) return;
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _fetchMessages(isAutoRefresh: true);
      }
    });
  }

  /// جلب بيانات المستخدم الحالي من خلال ChatService.
  Future _loadCurrentUserId() async {
    try {
      final userId = await _chatService.getCurrentUserId();
      if (mounted && userId != null) {
        setState(() => _currentUserId = userId);
      }
    } catch (e) {
      debugPrint('Failed to load current user ID: $e');
    }
  }

  /// جلب بيانات المستلم من خلال ChatService.
  Future _fetchReceiverDetails() async {
    if (!mounted) return;
    setState(() => _isReceiverLoading = true);

    try {
      final userData =
          await _chatService.getReceiverDetails(widget.receiverId);

      if (userData != null && mounted) {
        setState(() {
          _receiverName =
              userData['name'] ?? userData['username'] ?? widget.receiverName;
          _receiverPhone = userData['phone'] ??
              userData['phone_number'] ??
              userData['mobile'];

          final rawImg = userData['profile_image'] ??
              userData['avatar'] ??
              userData['image'] ??
              userData['photo'];

          if (rawImg != null) {
            _receiverImageUrl = _parseImageUrl(rawImg.toString());
          }
        });
      }
    } catch (e) {
      debugPrint('Failed to load receiver details: $e');
    } finally {
      if (mounted) {
        setState(() => _isReceiverLoading = false);
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// جلب قائمة الرسائل من خلال ChatService.
  Future _fetchMessages({bool isAutoRefresh = false}) async {
    if (!isAutoRefresh && mounted) {
      setState(() => _isLoadingMessages = true);
    }

    final int oldMessageCount = _messages.length;

    if (_currentUserId == null) {
      if (mounted && !isAutoRefresh) {
        setState(() => _isLoadingMessages = false);
      }
      return;
    }

    try {
      final fetchedMessages =
          await _chatService.getMessages(widget.receiverId);

      if (!mounted) return;

      final hasNewMessageFromReceiver = isAutoRefresh &&
          fetchedMessages.length > oldMessageCount &&
          fetchedMessages.isNotEmpty &&
          fetchedMessages.last.senderId == widget.receiverId;

      setState(() {
        _messages = fetchedMessages;
        if (!isAutoRefresh) _isLoadingMessages = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

      if (hasNewMessageFromReceiver) {
        _playAudioSound('sound/new-notification-024-370048.mp3');
      }
    } catch (e) {
      debugPrint('Error fetching messages: $e');
      if (mounted && !isAutoRefresh) {
        setState(() => _isLoadingMessages = false);
      }
    }
  }

  /// تشغيل الأصوات بأمان
  Future _playAudioSound(String assetPath) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (e) {
      debugPrint("Audio play error: $e");
    }
  }

  /// إرسال رسالة
  Future _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;
    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تعذر تحديد هويتك، يرجى إعادة تسجيل الدخول',
            style: GoogleFonts.cairo(),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // تشغيل صوت الإرسال
    _playAudioSound('sound/new-notification-024-370048.mp3');

    // إدراج رسالة مؤقتة محلياً مع حالة "قيد الإرسال"
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final tempMessage = ChatMessage(
      id: tempId,
      senderId: _currentUserId!,
      receiverId: widget.receiverId,
      content: content,
      createdAt: DateTime.now(),
      status: MessageStatus.sending,
    );

    setState(() {
      _messages.add(tempMessage);
      _messageController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    try {
      final sent = await _chatService.sendMessage(
        receiverId: widget.receiverId,
        content: content,
      );

      if (sent) {
        await _fetchMessages(isAutoRefresh: true);
      } else {
        _markMessageAsFailed(tempId);
      }
    } catch (e) {
      debugPrint('Error sending message: $e');
      _markMessageAsFailed(tempId);
    }
  }

  void _markMessageAsFailed(int tempId) {
    if (!mounted) return;
    setState(() {
      final index = _messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(
          status: MessageStatus.failed,
        );
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'فشل إرسال الرسالة، تحقق من الاتصال',
          style: GoogleFonts.cairo(),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFFEF4444),
      ),
    );
  }

  /// دالة الاتصال الهاتفي بـ Dialer
  Future _openDialer(String? number) async {
    HapticFeedback.mediumImpact();
    final phone = number?.trim();
    if (phone == null || phone.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Iconsax.info_circle, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  'رقم الهاتف غير متوفر لهذا المستخدم',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFE11D48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      }
      return;
    }

    // تنظيف الرقم لضمان فتح لوحة الاتصال مباشرة
    final cleanNumber = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri callUri = Uri(scheme: 'tel', path: cleanNumber);

    try {
      final bool launched = await launchUrl(
        callUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        await launchUrl(callUri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("Call error: $e");
      try {
        await launchUrl(callUri);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'تعذر فتح لوحة الاتصال للرقم $cleanNumber',
                style: GoogleFonts.cairo(),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  /// تحميل/حفظ الوضع الليلي عبر SharedPreferences
  Future _loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool('chat_dark_mode') ?? false;
    if (mounted) {
      setState(() => _isDarkMode = saved);
    }
  }

  Future _toggleDarkMode() async {
    HapticFeedback.lightImpact();
    setState(() => _isDarkMode = !_isDarkMode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('chat_dark_mode', _isDarkMode);
  }

  /// تنسيق الوقت إلى العربية (مثال: 07:42 م)
  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    int hour = local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'م' : 'ص';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    final hourStr = hour.toString().padLeft(2, '0');
    return '$hourStr:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = _isDarkMode
        ? const Color(0xFF6366F1)
        : const Color(0xFF4F46E5);
    final scaffoldBg = _isDarkMode
        ? const Color(0xFF090D16)
        : const Color(0xFFF8FAFC);
    final cardBg = _isDarkMode ? const Color(0xFF131B2E) : Colors.white;
    final textColor = _isDarkMode ? Colors.white : const Color(0xFF0F172A);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: scaffoldBg,
        appBar: _buildAppBar(primaryColor, cardBg, textColor),
        body: Container(
          decoration: BoxDecoration(
            color: scaffoldBg,
            image: DecorationImage(
              image: const AssetImage('images/admin.png'),
              fit: BoxFit.cover,
              opacity: _isDarkMode ? 0.02 : 0.035,
              onError: (_, __) {},
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: _isLoadingMessages
                    ? _buildShimmerLoading()
                    : _messages.isEmpty
                    ? _buildEmptyState(primaryColor)
                    : ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isMe = message.senderId == _currentUserId;
                          return _buildAnimatedMessageBubble(
                            message,
                            isMe,
                            primaryColor,
                            cardBg,
                          );
                        },
                      ),
              ),
              _buildMessageInput(cardBg, primaryColor, textColor),
            ],
          ),
        ),
      ),
    );
  }

  /// AppBar متطور وبألوان ناعمة ومتجاوبة
  PreferredSizeWidget _buildAppBar(
    Color primaryColor,
    Color cardBg,
    Color textColor,
  ) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 1.5,
      backgroundColor: cardBg,
      surfaceTintColor: Colors.transparent,
      leadingWidth: 46,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: 8),
        child: IconButton(
          icon: Icon(
            Icons.arrow_forward_ios_rounded,
            color: textColor,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      titleSpacing: 6,
      title: Row(
        children: [
          _buildAvatarWidget(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _receiverName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified_rounded,
                      color: Color(0xFF3B82F6),
                      size: 15,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: _isReceiverLoading
                            ? Colors.amber
                            : const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.4),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isReceiverLoading ? 'جاري التحقق...' : 'متصل الآن',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: _isReceiverLoading
                            ? Colors.amber
                            : const Color(0xFF10B981),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // زر الاتصال الفوري المباشر
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.25),
            ),
          ),
          child: IconButton(
            tooltip: _receiverPhone != null
                ? 'اتصال بـ $_receiverName'
                : 'رقم الهاتف غير متوفر',
            icon: Icon(
              Iconsax.call,
              color: _receiverPhone != null
                  ? const Color(0xFF10B981)
                  : Colors.grey.withValues(alpha: 0.5),
              size: 20,
            ),
            onPressed: () => _openDialer(_receiverPhone),
          ),
        ),
        const SizedBox(width: 8), // زر تبديل الوضع الليلي
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: _isDarkMode
                ? Colors.amber.withValues(alpha: 0.12)
                : primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            tooltip: _isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
            icon: Icon(
              _isDarkMode ? Iconsax.sun_1 : Iconsax.moon,
              color: _isDarkMode ? Colors.amber : primaryColor,
              size: 20,
            ),
            onPressed: _toggleDarkMode,
          ),
        ),
        const SizedBox(width: 12),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: _isDarkMode
              ? const Color(0xFF1E293B)
              : const Color(0xFFE2E8F0),
          height: 1,
        ),
      ),
    );
  }

  /// بناء صورة Avatar احترافية مع معالجة الأخطاء والتحميل
  Widget _buildAvatarWidget() {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF10B981), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: _isDarkMode
                ? const Color(0xFF1E293B)
                : const Color(0xFFEEF2FF),
            child: ClipOval(
              child: _receiverImageUrl != null
                  ? Image.network(
                      _receiverImageUrl!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          _buildFallbackAvatarIcon(),
                    )
                  : _buildFallbackAvatarIcon(),
            ),
          ),
        ),
        Positioned(
          bottom: 1,
          left: 1,
          child: Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
              border: Border.all(
                color: _isDarkMode ? const Color(0xFF131B2E) : Colors.white,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackAvatarIcon() {
    final firstLetter = _receiverName.isNotEmpty
        ? _receiverName.trim().characters.first
        : 'ح';
    return Container(
      color: _isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFEEF2FF),
      alignment: Alignment.center,
      child: Text(
        firstLetter,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w900,
          color: _isDarkMode ? Colors.white : const Color(0xFF4F46E5),
          fontSize: 16,
        ),
      ),
    );
  }

  /// فقاعة الرسالة المصممة بأسلوب عصري وأنيميشن دخول
  Widget _buildAnimatedMessageBubble(
    ChatMessage message,
    bool isMe,
    Color primaryColor,
    Color cardBg,
  ) {
    final otherBgColor = _isDarkMode ? const Color(0xFF172033) : Colors.white;
    final otherTextColor = _isDarkMode
        ? const Color(0xFFF1F5F9)
        : const Color(0xFF0F172A);
    return Align(
      alignment: isMe ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: isMe ? primaryColor : otherBgColor,
          gradient: isMe
              ? LinearGradient(
                  colors: [
                    primaryColor,
                    _isDarkMode
                        ? const Color(0xFF4F46E5)
                        : const Color(0xFF4338CA),
                  ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                )
              : null,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 4 : 20),
            bottomRight: Radius.circular(isMe ? 20 : 4),
          ),
          border: Border.all(
            color: isMe
                ? Colors.transparent
                : (_isDarkMode
                      ? const Color(0xFF26334D)
                      : const Color(0xFFE2E8F0)),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isMe
                  ? primaryColor.withValues(alpha: 0.22)
                  : Colors.black.withValues(alpha: _isDarkMode ? 0.2 : 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            // نص الرسالة
            Text(
              message.content,
              style: GoogleFonts.cairo(
                color: isMe ? Colors.white : otherTextColor,
                fontSize: 14.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),

            // الوقت وحالة الإرسال
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: isMe
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.end,
              children: [
                Text(
                  _formatTime(message.createdAt),
                  style: GoogleFonts.cairo(
                    color: isMe
                        ? Colors.white.withValues(alpha: 0.75)
                        : const Color(0xFF94A3B8),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  _buildMessageStatusIcon(message.status),
                ],
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.06, end: 0);
  }

  /// أيقونة حالة الرسالة (قيد الإرسال / تم الإرسال / فشل)
  Widget _buildMessageStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 10,
          height: 10,
          child: CircularProgressIndicator(
            strokeWidth: 1.4,
            color: Colors.white70,
          ),
        );
      case MessageStatus.failed:
        return const Icon(
          Icons.error_outline_rounded,
          size: 13,
          color: Color(0xFFFCA5A5),
        );
      case MessageStatus.sent:
      default:
        return const Icon(
          Icons.done_all_rounded,
          size: 14,
          color: Colors.white,
        );
    }
  }

  /// مربع كتابة الرسائل (Floating rounded bar)
  Widget _buildMessageInput(Color cardBg, Color primaryColor, Color textColor) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(
          top: BorderSide(
            color: _isDarkMode
                ? const Color(0xFF1E293B)
                : const Color(0xFFE2E8F0),
          ),
        ),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -4),
            blurRadius: 16,
            color: Colors.black.withValues(alpha: _isDarkMode ? 0.25 : 0.03),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _isDarkMode
                    ? const Color(0xFF090D16)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _isDarkMode
                      ? const Color(0xFF26334D)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: TextField(
                controller: _messageController,
                style: GoogleFonts.cairo(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                minLines: 1,
                maxLines: 4,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'اكتب رسالتك لـ $_receiverName...',
                  hintStyle: GoogleFonts.cairo(
                    color: const Color(0xFF94A3B8),
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onSubmitted: (value) {
                  _sendMessage();
                },
              ),
            ),
          ),
          const SizedBox(width: 8), // زر الإرسال المتفاعل
          GestureDetector(
            onTap: _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isTyping
                      ? [primaryColor, const Color(0xFF4338CA)]
                      : [
                          primaryColor.withValues(alpha: 0.8),
                          primaryColor.withValues(alpha: 0.95),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Iconsax.send_1, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  /// شاشات التمهيد والتحميل
  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) {
        final isMe = index % 2 == 0;
        return Align(
          alignment: isMe ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            width:
                MediaQuery.of(context).size.width * (0.45 + (index % 3) * 0.12),
            height: 52,
            decoration: BoxDecoration(
              color: _isDarkMode
                  ? const Color(0xFF1E293B).withValues(alpha: 0.6)
                  : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        );
      },
    );
  }

  /// واجهة عند عدم وجود رسائل
  Widget _buildEmptyState(Color primaryColor) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.message_text_1,
                size: 54,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'ابدأ المحادثة الآن 👋',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _isDarkMode ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'أرسل أول رسالة وابدأ الحديث مع $_receiverName واستفسر عن طلبك',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                color: const Color(0xFF64748B),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            if (_receiverPhone != null)
              OutlinedButton.icon(
                onPressed: () => _openDialer(_receiverPhone),
                icon: const Icon(Iconsax.call, size: 16),
                label: Text(
                  'أو الاتصال المباشر بهاتف الفني',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF10B981),
                  side: const BorderSide(color: Color(0xFF10B981)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
