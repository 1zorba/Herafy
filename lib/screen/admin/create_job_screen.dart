 
import 'package:chatApp/screen/Auth/apis.dart';
import 'package:chatApp/screen/admin/BaseUrl.dart';
import 'package:chatApp/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:chatApp/models/job_category.dart';
 
class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final Baseurl _api = Baseurl();

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _queryController =
      TextEditingController();

  List<JobCategory> _categories = [];

  JobCategory? _selectedCategory;

  bool _isLoadingCategories = true;
  bool _isCreating = false;

  final Color primaryColor = const Color(0xFF6366F1);
  final Color backgroundColor = const Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  // ============================================================
  // جلب الفئات
  // ============================================================

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });

    try {
 
      final List<JobCategory> categories =
          await _api.getTeacherJobCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingCategories = false;
      });

      _showMessage(
        'تعذر تحميل الفئات',
        isError: true,
      );

      debugPrint('LOAD CATEGORIES ERROR: $e');
    }
  }

  // ============================================================
  // إنشاء الوظيفة
  // ============================================================

  Future<void> _createJob() async {
    final String name = _nameController.text.trim();
    final String query = _queryController.text.trim();

    if (name.isEmpty) {
      _showMessage(
        'يرجى إدخال اسم الوظيفة',
        isError: true,
      );
      return;
    }

    if (query.isEmpty) {
      _showMessage(
        'يرجى إدخال كلمة البحث',
        isError: true,
      );
      return;
    }

    if (_selectedCategory == null) {
      _showMessage(
        'يرجى اختيار الفئة',
        isError: true,
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final bool success = await _api.createJob(
        name: name,
        query: query,
        jobCategoryId: _selectedCategory!.id,
      );

      if (!mounted) return;

      if (success) {
        _showMessage(
          'تم إنشاء الوظيفة بنجاح',
          isError: false,
        );

        _nameController.clear();
        _queryController.clear();

        setState(() {
          _selectedCategory = null;
        });
      } else {
        _showMessage(
          'فشل إنشاء الوظيفة',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      debugPrint('CREATE JOB ERROR: $e');

      _showMessage(
        'حدث خطأ أثناء إنشاء الوظيفة',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  // ============================================================
  // رسالة
  // ============================================================

  void _showMessage(
    String message, {
    required bool isError,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor:
            isError
                ? const Color(0xFFEF4444)
                : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  // ============================================================
  // حقل الإدخال
  // ============================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: primaryColor,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // الصفحة
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text(
          'إنشاء وظيفة',
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(22),
          ),
        ),
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: _loadCategories,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [

                // ==================================================
                // العنوان
                // ==================================================

                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color:
                              primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.work_outline_rounded,
                          color: primaryColor,
                          size: 36,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'إضافة وظيفة جديدة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'أدخل بيانات الوظيفة واختر الفئة التابعة لها',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ==================================================
                // اسم الوظيفة
                // ==================================================

                _buildTextField(
                  controller: _nameController,
                  label: 'اسم الوظيفة',
                  hint: 'مثال: كهربائي',
                  icon: Icons.work_outline_rounded,
                ),

                const SizedBox(height: 16),

                // ==================================================
                // Query
                // ==================================================

                _buildTextField(
                  controller: _queryController,
                  label: 'كلمة البحث',
                  hint: 'مثال: electrician',
                  icon: Icons.search_rounded,
                ),

                const SizedBox(height: 22),

                // ==================================================
                // اختيار الفئة
                // ==================================================

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [

                      Row(
                        children: [
                          Icon(
                            Icons.category_outlined,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'الفئة',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                    FontWeight.bold,
                                color:
                                    Color(0xFF334155),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      if (_isLoadingCategories)
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(
                            vertical: 20,
                          ),
                          child: Center(
                            child:
                                CircularProgressIndicator(),
                          ),
                        )

                      else if (_categories.isEmpty)
                        Column(
                          children: [
                            Icon(
                              Icons.category_outlined,
                              size: 45,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'لا توجد فئات متاحة',
                              style: TextStyle(
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton.icon(
                              onPressed:
                                  _loadCategories,
                              icon: const Icon(
                                Icons.refresh_rounded,
                              ),
                              label: const Text(
                                'إعادة المحاولة',
                              ),
                            ),
                          ],
                        )

                      else
                        DropdownButtonFormField<
                            JobCategory>(
                          value: _selectedCategory,
                          isExpanded: true,
                          alignment:
                              AlignmentDirectional.centerEnd,
                          decoration:
                              InputDecoration(
                            hintText:
                                'اختر الفئة',
                            filled: true,
                            fillColor:
                                const Color(0xFFF8FAFC),
                            border:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                      14),
                              borderSide:
                                  const BorderSide(
                                color:
                                    Color(0xFFE2E8F0),
                              ),
                            ),
                            enabledBorder:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                      14),
                              borderSide:
                                  const BorderSide(
                                color:
                                    Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                          items: _categories
                              .map(
                                (
                                  JobCategory category,
                                ) {
                                  return DropdownMenuItem<
                                      JobCategory>(
                                    value: category,
                                    child: Text(
                                      category.name,
                                      textAlign:
                                          TextAlign.right,
                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                    ),
                                  );
                                },
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCategory =
                                  value;
                            });
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ==================================================
                // زر الإنشاء
                // ==================================================

                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed:
                        (_isCreating ||
                                _isLoadingCategories)
                            ? null
                            : _createJob,
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          primaryColor,
                      foregroundColor:
                          Colors.white,
                      disabledBackgroundColor:
                          primaryColor
                              .withOpacity(0.45),
                      elevation: 0,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                    ),
                    child: _isCreating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child:
                                CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                            children: [
                              Icon(
                                Icons.add_task_rounded,
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'إنشاء الوظيفة',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
