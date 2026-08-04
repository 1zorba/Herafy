// lib/screen/chat_screen.dart

import 'dart:async';
import 'dart:convert';
import 'package:chatApp/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';

/// حالة إرسال الرسالة للمؤشر (قيد الإرسال / تم / فشل)
enum MessageStatus { sending, sent, failed }

/// موديل الرسالة
class ChatMessage {
  final int id;
  final int senderId;
  final int receiverId;
  final String content;
  final DateTime createdAt;
  final MessageStatus status;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.createdAt,
    this.status = MessageStatus.sent,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      senderId: json['sender_id'] is int ? json['sender_id'] : int.parse(json['sender_id'].toString()),
      receiverId: json['receiver_id'] is int ? json['receiver_id'] : int.parse(json['receiver_id'].toString()),
      content: json['content'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      status: MessageStatus.sent,
    );
  }

  ChatMessage copyWith({
    int? id,
    int? senderId,
    int? receiverId,
    String? content,
    DateTime? createdAt,
    MessageStatus? status,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}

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

  // ----------------------------------------------------
  // بيانات المستلم (Receiver Data) - يتم جلبها من API
  // ----------------------------------------------------
  String? _receiverPhone;
  String? _receiverImageUrl;
  late String _receiverName;
  bool _isReceiverLoading = true;
  bool _isTyping = false;

  // وضع ليلي مع حفظ الحالة
  bool _isDarkMode = false;

  /// رابط Endpoint لجلب بيانات المستخدم المستلم برقم ID
  /// يمكن تعديله بسهولة من هنا إذا كان مسار الباك إند مختلفًا (مثلاً: '$_baseUrl/api/user/${widget.receiverId}')
  String get _receiverUserApiUrl => '$_baseUrl/api/users/${widget.receiverId}';

  @override
  void initState() {
    super.initState();
    _baseUrl = ipClass().ip;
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

  Future<void> _initializeChat() async {
    await Future.wait([
      _loadCurrentUserId(),
      _fetchReceiverDetails(),
    ]);
    await _fetchMessages();

    // التحديث التلقائي الدوري كل 3 ثوانٍ
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _fetchMessages(isAutoRefresh: true);
      }
    });
  }

  /// جلب بيانات المستخدم الحالي للحفاظ على _currentUserId
  Future<void> _loadCurrentUserId() async {
    final token = await _getToken();
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/user'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);
        if (mounted) {
          setState(() {
            _currentUserId = userData['id'];
          });
        }
      }
    } catch (e) {
      debugPrint("Failed to load current user ID: $e");
    }
  }

  /// جلب بيانات الشخص الآخر (المستلم) من API اعتمادًا على receiverId
  Future<void> _fetchReceiverDetails() async {
    if (!mounted) return;
    setState(() => _isReceiverLoading = true);

    final token = await _getToken();
    if (token == null) {
      if (mounted) setState(() => _isReceiverLoading = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(_receiverUserApiUrl),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userData = data is Map<String, dynamic>
            ? (data['data'] ?? data['user'] ?? data)
            : data;

        if (userData is Map<String, dynamic> && mounted) {
          setState(() {
            _receiverName = userData['name'] ?? userData['username'] ?? widget.receiverName;
            _receiverPhone = userData['phone'] ?? userData['phone_number'] ?? userData['mobile'];

            final rawImg = userData['profile_image'] ?? userData['avatar'] ?? userData['image'] ?? userData['photo'];
            if (rawImg != null) {
              _receiverImageUrl = _parseImageUrl(rawImg.toString());
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Failed to load receiver details: $e");
    } finally {
      if (mounted) {
        setState(() => _isReceiverLoading = false);
      }
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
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

  /// جلب قائمة الرسائل
  Future<void> _fetchMessages({bool isAutoRefresh = false}) async {
    if (!isAutoRefresh && mounted) {
      setState(() => _isLoadingMessages = true);
    }

    final int oldMessageCount = _messages.length;
    final token = await _getToken();

    if (token == null || _currentUserId == null) {
      if (mounted && !isAutoRefresh) setState(() => _isLoadingMessages = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/chat/${widget.receiverId}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final fetchedMessages = data.map((json) => ChatMessage.fromJson(json)).toList();

        if (mounted) {
          final hasNewMessageFromReceiver = isAutoRefresh &&
              fetchedMessages.length > oldMessageCount &&
              fetchedMessages.last.senderId == widget.receiverId;

          setState(() {
            _messages = fetchedMessages;
            if (!isAutoRefresh) _isLoadingMessages = false;
          });

          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _scrollToBottom(),
          );

          // تشغيل الصوت فقط في حالة وصول رسالة جديدة من الطرف الآخر
          if (hasNewMessageFromReceiver) {
            _playAudioSound('sound/new-notification-024-370048.mp3');
          }
        }
      } else {
        if (mounted && !isAutoRefresh) setState(() => _isLoadingMessages = false);
      }
    } catch (e) {
      debugPrint("Error fetching messages: $e");
      if (mounted && !isAutoRefresh) setState(() => _isLoadingMessages = false);
    }
  }

  /// تشغيل الأصوات بأمان
  Future<void> _playAudioSound(String assetPath) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (e) {
      debugPrint("Audio play error: $e");
    }
  }

  /// إرسال رسالة
  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحديد هويتك، يرجى إعادة تسجيل الدخول')),
      );
      return;
    }

    final token = await _getToken();
    if (token == null) return;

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
      final response = await http.post(
        Uri.parse('$_baseUrl/api/chat/send'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'receiver_id': widget.receiverId,
          'content': content,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        await _fetchMessages(isAutoRefresh: true);
      } else {
        debugPrint("Failed to send message: ${response.body}");
        _markMessageAsFailed(tempId);
      }
    } catch (e) {
      debugPrint("Error sending message: $e");
      _markMessageAsFailed(tempId);
    }
  }

  void _markMessageAsFailed(int tempId) {
    if (!mounted) return;
    setState(() {
      final index = _messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(status: MessageStatus.failed);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('فشل إرسال الرسالة، تحقق من الاتصال'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// دالة الاتصال الهاتفي بـ Dialer
  Future<void> _openDialer(String? number) async {
    if (number == null || number.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رقم الهاتف غير متوفر لهذا المستخدم'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final Uri callUri = Uri(scheme: 'tel', path: number.trim());

    try {
      if (await canLaunchUrl(callUri)) {
        await launchUrl(callUri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تعذر فتح لوحة الاتصال للرقم $number')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء محاولة الاتصال')),
        );
      }
    }
  }

  /// تحميل/حفظ الوضع الليلي عبر SharedPreferences
  Future<void> _loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool('chat_dark_mode') ?? false;
    if (mounted) {
      setState(() => _isDarkMode = saved);
    }
  }

  Future<void> _toggleDarkMode() async {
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
    final primaryColor = _isDarkMode ? const Color(0xFF0D9488) : const Color(0xFF075E54);
    final scaffoldBg = _isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final cardBg = _isDarkMode ? const Color(0xFF1E293B) : Colors.white;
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
              image: const AssetImage('assets/images/admin.png'),
              fit: BoxFit.cover,
              opacity: _isDarkMode ? 0.03 : 0.05,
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
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message = _messages[index];
                              final isMe = message.senderId == _currentUserId;
                              return _buildAnimatedMessageBubble(message, isMe, primaryColor, cardBg);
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
  PreferredSizeWidget _buildAppBar(Color primaryColor, Color cardBg, Color textColor) {
    return AppBar(
      elevation: 2,
      shadowColor: Colors.black12,
      backgroundColor: cardBg,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: textColor),
      titleSpacing: 0,
      title: Row(
        children: [
          _buildAvatarWidget(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _receiverName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isReceiverLoading ? 'جاري التحميل...' : 'متصل الآن',
                  style: TextStyle(
                    fontSize: 12,
                    color: _isReceiverLoading
                        ? Colors.grey
                        : (_isDarkMode ? Colors.tealAccent : primaryColor),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: _receiverPhone != null ? 'اتصال بـ $_receiverName' : 'رقم الهاتف غير متوفر',
          icon: Icon(
            Icons.phone_rounded,
            color: _receiverPhone != null
                ? primaryColor
                : Colors.grey.withOpacity(0.5),
          ),
          onPressed: _receiverPhone != null ? () => _openDialer(_receiverPhone) : null,
        ),
        IconButton(
          tooltip: _isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
            child: Icon(
              _isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              key: ValueKey(_isDarkMode),
              color: _isDarkMode ? Colors.amber : Colors.indigo,
            ),
          ),
          onPressed: _toggleDarkMode,
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  /// بناء صورة Avatar احترافية مع معالجة الأخطاء والتحميل
  Widget _buildAvatarWidget() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: _isDarkMode ? Colors.teal.shade700 : Colors.teal.shade300,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: 20,
        backgroundColor: _isDarkMode ? const Color(0xFF334155) : Colors.teal.shade50,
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
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => _buildFallbackAvatarIcon(),
                )
              : _buildFallbackAvatarIcon(),
        ),
      ),
    );
  }

  Widget _buildFallbackAvatarIcon() {
    return Container(
      color: _isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      alignment: Alignment.center,
      child: Text(
        _receiverName.isNotEmpty ? _receiverName.trim()[0].toUpperCase() : '?',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: _isDarkMode ? Colors.white : Colors.teal.shade800,
          fontSize: 16,
        ),
      ),
    );
  }

  /// فقاعة الرسالة المصممة بأسلوب عصري وأنيميشن دخول
  Widget _buildAnimatedMessageBubble(ChatMessage message, bool isMe, Color primaryColor, Color cardBg) {
    final bubbleColor = isMe
        ? primaryColor
        : (_isDarkMode ? const Color(0xFF1E293B) : Colors.white);

    final textColor = isMe
        ? Colors.white
        : (_isDarkMode ? Colors.white : const Color(0xFF0F172A));

    final timeColor = isMe
        ? Colors.white.withOpacity(0.8)
        : (_isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600);

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 250),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.95 + (0.05 * value),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Align(
        alignment: isMe ? Alignment.centerLeft : Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isMe ? 2 : 18),
              bottomRight: Radius.circular(isMe ? 18 : 2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Wrap(
            alignment: WrapAlignment.end,
            // cross: WrapCrossAlignment.bottom,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                message.content,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatTime(message.createdAt),
                    style: TextStyle(
                      color: timeColor,
                      fontSize: 10,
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
      ),
    );
  }

  /// أيقونة حالة الرسالة (قيد الإرسال / تم الإرسال / فشل)
  Widget _buildMessageStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 10,
          height: 10,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: Colors.white70,
          ),
        );
      case MessageStatus.failed:
        return const Icon(
          Icons.error_outline_rounded,
          size: 13,
          color: Colors.redAccent,
        );
      case MessageStatus.sent:
      default:
        return const Icon(
          Icons.done_all_rounded,
          size: 14,
          color: Colors.white70,
        );
    }
  }

  /// مربع كتابة الرسائل (Floating rounded bar)
  Widget _buildMessageInput(Color cardBg, Color primaryColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -2),
            blurRadius: 8,
            color: Colors.black.withOpacity(_isDarkMode ? 0.3 : 0.05),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: _isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: TextStyle(color: textColor, fontSize: 15),
                        minLines: 1,
                        maxLines: 4,
                        textDirection: TextDirection.rtl,
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالتك...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: _isTyping ? primaryColor : Colors.teal.shade700,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    _isTyping ? Icons.send_rounded : Icons.send_outlined,
                    key: ValueKey(_isTyping),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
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
            width: MediaQuery.of(context).size.width * (0.4 + (index % 3) * 0.15),
            height: 48,
            decoration: BoxDecoration(
              color: _isDarkMode ? const Color(0xFF1E293B) : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 64,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'ابدأ المحادثة 👋',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _isDarkMode ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'أرسل أول رسالة وابدأ الحديث مع $_receiverName',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}