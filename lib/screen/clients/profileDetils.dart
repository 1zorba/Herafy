import 'package:chatApp/screen/Home/chat_screen.dart';
import 'package:chatApp/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;

class WorkerProfileScreen extends StatefulWidget {
  final int workerId;

  const WorkerProfileScreen({super.key, required this.workerId});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  String ip = ipClass().ip;

  Map<String, dynamic>? _workerData;
  bool _isLoading = true;
  String _errorMessage = '';
  bool _isSendingRequest = false;

  // الألوان الموحدة للتطبيق
  final Color primaryColor = const Color(0xFF6366F1); // Indigo Primary
  final Color secondaryColor = const Color(0xFF4F46E5); // Deep Indigo
  final Color accentColor = const Color(0xFF06B6D4); // Cyan Accent
  final Color backgroundColor = const Color(0xFFF8FAFC); // Soft background

  @override
  void initState() {
    super.initState();
    _fetchWorkerData();
  }

  // دالة جلب بيانات العامل ---
  Future<void> _fetchWorkerData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'خطأ: جلسة المستخدم غير صالحة.';
      });
      return;
    }

    final url = Uri.parse('$ip/api/user/${widget.workerId}');

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          _workerData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'فشل تحميل بيانات العامل (كود: ${response.statusCode})';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'خطأ في الاتصال بالخادم: $e';
      });
    }
  }

  // --- دالة إرسال طلب العمل (النسخة الكاملة) ---
  Future<void> _sendJobRequest() async {
    setState(() {
      _isSendingRequest = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      _showAwesomeDialog(
        'خطأ',
        'جلسة المستخدم غير صالحة. يرجى تسجيل الدخول مرة أخرى.',
        DialogType.error,
      );
      setState(() => _isSendingRequest = false);
      return;
    }

    final workerName = _workerData?['name'] ?? 'العامل';
    final url = Uri.parse('$ip/api/job-request/${widget.workerId}');

    try {
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 201) {
        _showAwesomeDialog(
          'نجاح',
          'تم إرسال طلب العمل إلى $workerName بنجاح!',
          DialogType.success,
        );
      } else {
        try {
          final errorBody = json.decode(response.body);
          print('STATUS CODE: ${response.statusCode}');
          print('RESPONSE BODY: ${response.body}');

          _showAwesomeDialog('خطأ', '''
${errorBody['message'] ?? 'خطأ غير معروف'}

السطر: ${errorBody['line'] ?? 'غير معروف'}
''', DialogType.error);
        } catch (e) {
          _showAwesomeDialog(
            'خطأ',
            'فشل إرسال الطلب (كود: ${response.statusCode})',
            DialogType.error,
          );
        }
      }
    } catch (e) {
      _showAwesomeDialog('خطأ', 'فشل الاتصال بالخادم: $e', DialogType.error);
    }

    if (mounted) {
      setState(() {
        _isSendingRequest = false;
      });
    }
  }

  // --- دالة عرض رسائل التنبيه ---
  void _showAwesomeDialog(String title, String desc, DialogType dialogType) {
    if (!mounted) return;
    AwesomeDialog(
      context: context,
      dialogType: dialogType,
      animType: AnimType.bottomSlide,
      title: title,
      desc: desc,
      btnOkOnPress: () {},
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          _workerData?['name'] ?? 'ملف العامل',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: primaryColor));
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.redAccent,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                style: const TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchWorkerData,
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: const Text(
                  'إعادة المحاولة',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_workerData == null) {
      return const Center(
        child: Text(
          'لا توجد بيانات لهذا العامل.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    final String? imageUrl = _workerData!['image_url'];
    final String workerName = _workerData!['name'] ?? 'اسم غير معروف';
    final String? workerAddress = _workerData!['address'];
    final double? latitude = double.tryParse(
      _workerData!['latitude']?.toString() ?? '',
    );
    final double? longitude = double.tryParse(
      _workerData!['longitude']?.toString() ?? '',
    );

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      children: [
        // --- بطاقة بيانات العامل العلوية ---
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // صورة العامل في إطار دائري متدرج
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [primaryColor, accentColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey.shade100,
                  backgroundImage: imageUrl != null
                      ? NetworkImage(imageUrl)
                      : null,
                  child: imageUrl == null
                      ? Icon(
                          Icons.person_rounded,
                          size: 55,
                          color: Colors.grey.shade400,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                workerName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),

              // وسام المهنة (Profession Badge)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.work_rounded, size: 16, color: primaryColor),
                    const SizedBox(width: 6),
                    Text(
                      _workerData!['profession'] ?? 'لا توجد مهنة محددة',
                      style: TextStyle(
                        fontSize: 14,
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              // البريد الإلكتروني
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.email_outlined,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _workerData!['email'] ?? 'لا يوجد بريد إلكتروني',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // --- عنوان الخريطة ---
        Row(
          children: [
            Icon(Icons.location_on_rounded, color: primaryColor, size: 22),
            const SizedBox(width: 8),
            const Text(
              'موقع العامل على الخريطة',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // --- كارت الخريطة ---
        if (latitude != null && longitude != null)
          Container(
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: latlong.LatLng(latitude, longitude),
                  initialZoom: 14.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.chatapp',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: latlong.LatLng(latitude, longitude),
                        width: 60,
                        height: 60,
                        child: Tooltip(
                          message: '$workerName\n$workerAddress',
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(2.0),
                              child: CircleAvatar(
                                radius: 28,
                                backgroundColor: primaryColor.withOpacity(0.1),
                                backgroundImage: imageUrl != null
                                    ? NetworkImage(imageUrl)
                                    : null,
                                child: imageUrl == null
                                    ? const Icon(
                                        Icons.person_rounded,
                                        size: 25,
                                        color: Colors.grey,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            height: 110,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_off_rounded,
                  color: Colors.grey.shade400,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'موقع العامل غير متوفر حاليًا',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
              ],
            ),
          ),

        const SizedBox(height: 28),

        // --- أزرار الإجراءات (طلب عمل + مراسلة) ---
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            icon: _isSendingRequest
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Icon(Icons.send_rounded, color: Colors.white),
            label: Text(
              _isSendingRequest ? 'جارٍ الإرسال...' : 'إرسال طلب عمل',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: _isSendingRequest ? null : _sendJobRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              elevation: 3,
              shadowColor: primaryColor.withOpacity(0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.chat_bubble_rounded, color: Colors.white),
            label: const Text(
              'مراسلة العامل',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              if (_workerData != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(
                      receiverId: _workerData!['id'],
                      receiverName: _workerData!['name'],
                      receiverImageUrl: _workerData!['image_url'],
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              elevation: 2,
              shadowColor: accentColor.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
