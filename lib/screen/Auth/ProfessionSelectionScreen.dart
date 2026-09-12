import 'package:chatApp/screen/Home/widgets/wedgetsAuth.dart';
import 'package:chatApp/screen/admin/BaseUrl.dart';
import 'package:flutter/material.dart';
import 'package:chatApp/models/profession.dart';
import 'package:chatApp/widgets/userrole.dart';
import 'apis.dart';
import 'package:geolocator/geolocator.dart';

class ProfessionSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final UserRole role;

  final int categoryId;
  final String categoryName;

  const ProfessionSelectionScreen({
    super.key,
    required this.userData,
    required this.role,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ProfessionSelectionScreen> createState() =>
      _ProfessionSelectionScreenState();
}

class _ProfessionSelectionScreenState extends State<ProfessionSelectionScreen> {
  final Baseurl _apiBaes = Baseurl();
  final apiUser _api = apiUser();

  Profession? _selectedProfession;

  bool _isLoading = true;
  bool _isSubmitting = false;

  List<Profession> _professions = [];

  String? _errorMessage;

  final Color primaryColor = const Color(0xFF6366F1);

  final Color backgroundColor = const Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _loadProfessions();
  }

  Future<void> _loadProfessions() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      print(
        'Loading professions for category: '
        '${widget.categoryId}',
      );

      final List<Profession> professions = await _apiBaes.getJobsByCategory(
        widget.categoryId,
      );

      if (!mounted) return;

      setState(() {
        _professions = professions;
        _isLoading = false;
      });

      print(
        'Professions loaded: '
        '${professions.length}',
      );
    } catch (e) {
      print('ERROR LOADING PROFESSIONS: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _submitFinalData() async {
    if (_selectedProfession == null) {
      _showCustomSnackBar('يرجى اختيار الوظيفة لإكمال التسجيل', isError: true);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final Position position = widget.userData['position'];

      final String address = widget.userData['address'] ?? '';
      final bool success = await _api.regeisterApi(
        widget.userData['name'],
        widget.userData['email'],
        widget.userData['password'],
        widget.userData['phone'],
        widget.userData['profileImage'],
        widget.role.name,
        _selectedProfession!.id,
        position.latitude,
        position.longitude,
        address,
      );

      if (!mounted) return;

      if (success) {
        _showResultDialog('نجاح', 'تم إنشاء الحساب بنجاح!', () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }, isError: false);
      } else {
        _showResultDialog(
          'خطأ',
          'فشل إنشاء الحساب. يرجى المحاولة مرة أخرى.',
          () {
            Navigator.pop(context);
          },
          isError: true,
        );
      }
    } catch (e) {
      print('REGISTER ERROR: $e');

      if (!mounted) return;

      _showResultDialog('خطأ', 'حدث خطأ أثناء إنشاء الحساب.', () {
        Navigator.pop(context);
      }, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showCustomSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.info_outline_rounded,
              color: Colors.white,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? const Color(0xFFEF4444)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  void _showResultDialog(
    String title,
    String content,
    VoidCallback onPressed, {
    required bool isError,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isError
                      ? Colors.red.withOpacity(0.1)
                      : Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isError
                      ? Icons.error_outline_rounded
                      : Icons.check_circle_outline_rounded,
                  color: isError
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF10B981),
                  size: 48,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                content,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isError
                        ? const Color(0xFFEF4444)
                        : primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'موافق',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfessionItem(Profession profession) {
    final bool isSelected = _selectedProfession?.id == profession.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedProfession = profession;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? primaryColor : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withOpacity(0.035),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected ? primaryColor : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isSelected ? Icons.check_rounded : Icons.work_outline_rounded,
                color: isSelected ? Colors.white : primaryColor,
                size: 22,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Text(
                profession.name,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ),

            const SizedBox(width: 12),

            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? primaryColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? primaryColor : const Color(0xFFCBD5E1),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text(
          'اختيار الوظيفة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: _loadProfessions,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withOpacity(0.08),
                    ),
                  ),

                  Container(
                    width: 85,
                    height: 85,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [primaryColor, primaryColor.withOpacity(0.8)],
                      ),
                    ),
                    child: const Icon(
                      Icons.work_history_rounded,
                      size: 42,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                'مرحباً بك، '
                '${widget.userData['name']} 👋',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 10),

              const Text(
                'اختر الوظيفة المناسبة لك',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              Text(
                'الفئة المختارة: '
                '${widget.categoryName}',
                style: TextStyle(
                  fontSize: 14,
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 20,
                          color: primaryColor,
                        ),

                        const SizedBox(width: 8),

                        const Expanded(
                          child: Text(
                            'الوظائف المتاحة',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 50),
                        child: CircularProgressIndicator(),
                      )
                    else if (_errorMessage != null)
                      _buildProfessionError()
                    else if (_professions.isEmpty)
                      buildEmpty()
                    else
                      Column(
                        children: _professions
                            .map(_buildProfessionItem)
                            .toList(),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: (_isLoading || _isSubmitting)
                      ? null
                      : _submitFinalData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'إتمام التسجيل الآن',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 14),

              TextButton(
                onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                child: Text(
                  'العودة إلى الفئات',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

 

  Widget _buildProfessionError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 50, color: Colors.grey[400]),

          const SizedBox(height: 12),

          const Text(
            'تعذر تحميل الوظائف',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            _errorMessage ?? 'حدث خطأ أثناء الاتصال بالخادم',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),

          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: _loadProfessions,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
