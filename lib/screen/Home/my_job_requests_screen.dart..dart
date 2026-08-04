// lib/screen/my_job_requests_screen.dart

import 'dart:convert';
import 'package:chatApp/screen/Auth/apiLogin.dart';
import 'package:chatApp/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

class MyJobRequestsScreen extends StatefulWidget {
  const MyJobRequestsScreen({super.key});

  @override
  State<MyJobRequestsScreen> createState() => _MyJobRequestsScreenState();
}

class _MyJobRequestsScreenState extends State<MyJobRequestsScreen> {
  String ip = ipClass().ip;

  // ألوان الهوية الموحدة للتطبيق (Indigo & Cyan Theme)
  final Color primaryColor = const Color(0xFF6366F1); // Indigo Primary
  final Color secondaryColor = const Color(0xFF4F46E5); // Deep Indigo
  final Color accentColor = const Color(0xFF06B6D4); // Cyan Accent
  final Color backgroundColor = const Color(
    0xFFF8FAFC,
  ); // Soft Slate Background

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
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      _showAwesomeDialog('خطأ', 'جلسة المستخدم غير صالحة', DialogType.error);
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
          'نجاح',
          'تم الرد على الطلب بنجاح',
          DialogType.success,
        );

        // تحديث الواجهة فورًا بإزالة الطلب من القائمة
        setState(() {
          _requests?.removeWhere((request) => request['id'] == requestId);
        });
      } else {
        final errorBody = json.decode(response.body);
        _showAwesomeDialog(
          'خطأ',
          'فشل الرد على الطلب: ${errorBody['message']}',
          DialogType.error,
        );
      }
    } catch (e) {
      _showAwesomeDialog('خطأ', 'حدث خطأ في الاتصال: $e', DialogType.error);
    }
  }

  void _showAwesomeDialog(String title, String desc, DialogType dialogType) {
    if (!mounted) return;
    AwesomeDialog(
      context: context,
      dialogType: dialogType,
      animType: AnimType.bottomSlide,
      title: title,
      desc: desc,
      btnOkOnPress: () {},
      btnOkColor: dialogType == DialogType.success
          ? primaryColor
          : Colors.redAccent,
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'طلبات العمل الواردة',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            tooltip: 'تحديث البيانات',
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: primaryColor));
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: Colors.redAccent.shade200,
              ),
              const SizedBox(height: 16),
              Text(
                'خطأ في تحميل الطلبات',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadRequests,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_requests == null || _requests!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.work_off_outlined,
                  size: 70,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'لا توجد طلبات عمل حالياً',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'عندما يقوم أحد العملاء بإرسال طلب عمل جديد لك، سيظهر هنا فوراً.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: primaryColor,
      onRefresh: _loadRequests,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: _requests!.length,
        itemBuilder: (context, index) {
          final request = _requests![index];
          return JobRequestCard(
            requestData: request,
            primaryColor: primaryColor,
            onRespond: (status) {
              _respondToRequest(request['id'], status);
            },
          );
        },
      ),
    );
  }
}

// --- ويدجت بطاقة الطلب العصرية (JobRequestCard) ---
class JobRequestCard extends StatelessWidget {
  final Map<String, dynamic> requestData;
  final Function(String status) onRespond;
  final Color primaryColor;

  const JobRequestCard({
    super.key,
    required this.requestData,
    required this.onRespond,
    this.primaryColor = const Color(0xFF6366F1),
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return const Color(0xFF10B981); // Emerald Green
      case 'rejected':
        return const Color(0xFFEF4444); // Red Accent
      case 'pending':
      default:
        return const Color(0xFFF59E0B); // Amber / Orange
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

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // صورة صاحب العمل مع حاوي أنيق
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: primaryColor.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: primaryColor.withOpacity(0.1),
                    backgroundImage:
                        (employer != null && employer['image_url'] != null)
                        ? NetworkImage(employer['image_url'])
                        : null,
                    child: (employer == null || employer['image_url'] == null)
                        ? Icon(
                            Icons.person_rounded,
                            color: primaryColor,
                            size: 28,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 14),
                // اسم صاحب العمل
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employer?['name'] ?? 'صاحب العمل غير معروف',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.business_center_outlined,
                            size: 14,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'طلب عمل جديد',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // شارة الحالة المصممة
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _getStatusText(status),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (status == 'pending') ...[
              const SizedBox(height: 16),
              Divider(height: 1, color: Colors.grey.shade200),
              const SizedBox(height: 16),
              Row(
                children: [
                  // زر القبول
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle_rounded, size: 18),
                      label: const Text(
                        'قبول الطلب',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      onPressed: () => onRespond('accepted'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // زر الرفض
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cancel_rounded, size: 18),
                      label: const Text(
                        'رفض الطلب',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      onPressed: () => onRespond('rejected'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEF4444),
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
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
    );
  }
}
