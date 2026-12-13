import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:chatApp/services/data/services/BaseUrl.dart';
import 'package:chatApp/services/models/job_category.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final Baseurl _api = Baseurl();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _queryController = TextEditingController();

  List<JobCategory> _categories = [];
  JobCategory? _selectedCategory;

  bool _isLoadingCategories = true;
  bool _isCreating = false;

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
      final List<JobCategory> categories = await _api.getTeacherJobCategories();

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

      _showMessage('تعذر تحميل الفئات', isError: true);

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
      _showMessage('يرجى إدخال اسم الوظيفة', isError: true);
      return;
    }

    if (query.isEmpty) {
      _showMessage('يرجى إدخال كلمة البحث', isError: true);
      return;
    }

    if (_selectedCategory == null) {
      _showMessage('يرجى اختيار الفئة', isError: true);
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
        _showMessage('تم إنشاء الوظيفة بنجاح', isError: false);

        _nameController.clear();
        _queryController.clear();

        setState(() {
          _selectedCategory = null;
        });
      } else {
        _showMessage('فشل إنشاء الوظيفة', isError: true);
      }
    } catch (e) {
      if (!mounted) return;

      debugPrint('CREATE JOB ERROR: $e');

      _showMessage('حدث خطأ أثناء إنشاء الوظيفة', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  // ============================================================
  // رسالة التنبيه (Glass SnackBar)
  // ============================================================

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Iconsax.warning_2 : Iconsax.tick_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? const Color(0xFFF43F5E)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // ============================================================
  // الصفحة الرئيسية
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: RefreshIndicator(
                color: const Color(0xFF38BDF8),
                backgroundColor: const Color(0xFF0F172A),
                onRefresh: _loadCategories,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    _buildGlassAppBar(),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeroBanner(),
                            const SizedBox(height: 20),
                            _buildFormCard(),
                            const SizedBox(height: 24),
                            _buildSubmitButton(),
                          ],
                        ),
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
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
            ),
            const Column(
              children: [
                Text(
                  'إنشاء وظيفة جديدة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'إضافة تخصص مهني جديد للنظام',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ],
            ),
            _glassIconButton(icon: Iconsax.refresh_2, onTap: _loadCategories),
          ],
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // بطاقة التعريف العلوية (Hero Banner)
  // ============================================================

  Widget _buildHeroBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF38BDF8).withOpacity(0.14),
                Colors.white.withOpacity(0.02),
              ],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF38BDF8).withOpacity(0.28),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.briefcase,
                            color: Color(0xFF38BDF8),
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'إدارة التخصصات',
                            style: TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'إضافة تخصص جديد',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'حدد اسم التخصص والكلمة الدلالية واربطه بالفئة المناسبة.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF94A3B8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF38BDF8).withOpacity(0.35),
                  ),
                ),
                child: const Icon(
                  Iconsax.add_circle,
                  color: Color(0xFF38BDF8),
                  size: 26,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // بطاقة النموذج الزجاجية (Form Card)
  // ============================================================

  Widget _buildFormCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInputLabel('اسم الوظيفة', Iconsax.text),
              const SizedBox(height: 8),
              _buildGlassTextField(
                controller: _nameController,
                hint: 'مثال: كهربائي منازل',
                icon: Iconsax.briefcase,
              ),

              const SizedBox(height: 18),

              _buildInputLabel('كلمة البحث (Query)', Iconsax.search_normal),
              const SizedBox(height: 8),
              _buildGlassTextField(
                controller: _queryController,
                hint: 'مثال: electrician',
                icon: Iconsax.code,
              ),

              const SizedBox(height: 18),

              _buildInputLabel('الفئة التابعة لها', Iconsax.category),
              const SizedBox(height: 8),
              _buildCategoryDropdownSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFF38BDF8)),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // حقل إدخال زجاجي أنيق
  // ============================================================

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 13.5),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
          prefixIcon: Icon(icon, color: const Color(0xFF38BDF8), size: 19),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // قائمة الفئات المنسدلة بنمط زجاجي داكن
  // ============================================================

  Widget _buildCategoryDropdownSection() {
    if (_isLoadingCategories) {
      return Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF38BDF8),
              ),
            ),
            SizedBox(width: 10),
            Text(
              'جاري تحميل الفئات...',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (_categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            const Icon(Iconsax.info_circle, color: Color(0xFFFBBF24), size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'لا توجد فئات متاحة حالياً',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
            ),
            InkWell(
              onTap: _loadCategories,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  'إعادة المحاولة',
                  style: TextStyle(
                    color: Color(0xFF38BDF8),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<JobCategory>(
          value: _selectedCategory,
          isExpanded: true,
          dropdownColor: const Color(0xFF0B111E),
          icon: const Icon(
            Iconsax.arrow_down_1,
            color: Color(0xFF94A3B8),
            size: 18,
          ),
          hint: const Row(
            children: [
              Icon(Iconsax.folder, color: Color(0xFF38BDF8), size: 19),
              SizedBox(width: 10),
              Text(
                'اختر الفئة التابعة لها',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
              ),
            ],
          ),
          items: _categories.map((JobCategory category) {
            return DropdownMenuItem<JobCategory>(
              value: category,
              child: Row(
                children: [
                  const Icon(
                    Iconsax.folder_2,
                    color: Color(0xFF38BDF8),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    category.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory = value;
            });
          },
        ),
      ),
    );
  }

  // ============================================================
  // زر الإنشاء والتأكيد
  // ============================================================

  Widget _buildSubmitButton() {
    final bool isDisabled = _isCreating || _isLoadingCategories;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isDisabled ? null : _createJob,
            borderRadius: BorderRadius.circular(18),
            splashColor: Colors.white.withOpacity(0.12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDisabled
                      ? [
                          const Color(0xFF38BDF8).withOpacity(0.25),
                          const Color(0xFF0284C7).withOpacity(0.25),
                        ]
                      : [const Color(0xFF38BDF8), const Color(0xFF0284C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: isDisabled
                    ? []
                    : [
                        BoxShadow(
                          color: const Color(0xFF38BDF8).withOpacity(0.28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Center(
                child: _isCreating
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Color(0xFF080C14),
                          strokeWidth: 2.4,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Iconsax.add_square,
                            size: 20,
                            color: Color(0xFF080C14),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'إنشاء الوظيفة',
                            style: TextStyle(
                              color: Color(0xFF080C14),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // خلفية التوهج المحيطية البلورية
  // ============================================================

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
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 300,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withOpacity(0.08),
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
                  color: const Color(0xFF34D399).withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
