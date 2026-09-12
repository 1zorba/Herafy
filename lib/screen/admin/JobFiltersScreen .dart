import 'package:chatApp/screen/Auth/apis.dart';
import 'package:chatApp/screen/admin/BaseUrl.dart';
import 'package:flutter/material.dart';
import 'package:chatApp/models/job_category.dart';
import 'package:chatApp/models/profession.dart';

class JobFiltersScreen extends StatefulWidget {
  const JobFiltersScreen({super.key});

  @override
  State<JobFiltersScreen> createState() => _JobFiltersScreenState();
}

class _JobFiltersScreenState extends State<JobFiltersScreen> {
  final Baseurl _api = Baseurl();

  List<JobCategory> _categories = [];
  List<Profession> _jobs = [];

  JobCategory? _selectedCategory;

  bool _isLoadingCategories = true;
  bool _isLoadingJobs = false;

  final Color primaryColor = const Color(0xFF6366F1);
  final Color backgroundColor = const Color(0xFFF8FAFC);
  final Color darkTextColor = const Color(0xFF0F172A);
  final Color mutedTextColor = const Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  // ============================================================
  // تحميل الفئات (ممنوع التغيير)
  // ============================================================

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });

    try {
      final categories = await _api.getTeacherJobCategories();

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

      _showMessage('فشل تحميل الفئات', isError: true);
    }
  }

  // ============================================================
  // تحميل الوظائف حسب الفئة (ممنوع التغيير)
  // ============================================================

  Future<void> _loadJobsByCategory(JobCategory category) async {
    setState(() {
      _selectedCategory = category;
      _isLoadingJobs = true;
      _jobs = [];
    });

    try {
      final jobs = await _api.getJobsByCategory(category.id);

      if (!mounted) return;

      setState(() {
        _jobs = jobs;
        _isLoadingJobs = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingJobs = false;
      });

      _showMessage('حدث خطأ أثناء تحميل الوظائف', isError: true);
    }
  }

  // ============================================================
  // Snackbar (ممنوع التغيير)
  // ============================================================

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: isError
            ? const Color(0xFFEF4444)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // ============================================================
  // الصفحة الرئيسيـة
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: _buildAppBar(),
        body: SafeArea(
          child: RefreshIndicator(
            color: primaryColor,
            backgroundColor: Colors.white,
            onRefresh: _loadCategories,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              children: [
                _buildHeaderBanner(),

                const SizedBox(height: 24),

                // ==================================================
                // الفئات
                // ==================================================
                _buildCategoriesSection(),

                const SizedBox(height: 28),

                // ==================================================
                // الوظائف
                // ==================================================
                _buildJobsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Premium AppBar
  // ============================================================

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Material(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            borderRadius: BorderRadius.circular(14),

            child: const Center(
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF0F172A),
                size: 18,
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'فلترة الوظائف',
        style: TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  // ============================================================
  // Header Banner Component
  // ============================================================

  Widget _buildHeaderBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [primaryColor, const Color(0xFF4F46E5)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.30),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: -20,
            top: -20,
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white.withOpacity(0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.search_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'استكشف التخصصات',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'ابحث عن الوظيفة المناسبة لك 🔎',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'اختر الفئة المطلوبة لعرض التخصصات المتاحة بها مباشرة',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // قسم الفئات
  // ============================================================

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'الفئات المتاحة',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkTextColor,
              ),
            ),
            if (_categories.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_categories.length} فئة',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 14),

        if (_isLoadingCategories)
          _buildCategoriesSkeleton()
        else if (_categories.isEmpty)
          _buildEmptyCategories()
        else
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final bool selected = _selectedCategory?.id == category.id;

                return _CategoryChip(
                  category: category,
                  selected: selected,
                  primaryColor: primaryColor,
                  onTap: () => _loadJobsByCategory(category),
                );
              },
            ),
          ),
      ],
    );
  }

  // ============================================================
  // قسم الوظائف
  // ============================================================

  Widget _buildJobsSection() {
    if (_selectedCategory == null) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.touch_app_rounded,
                size: 42,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'اختر فئة لعرض الوظائف',
              style: TextStyle(
                color: darkTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'اضغط على إحدى الفئات أعلاه ليتم تحميل الوظائف المرتبطة بها',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedTextColor, fontSize: 12.5),
            ),
          ],
        ),
      );
    }

    if (_isLoadingJobs) {
      return Column(
        children: List.generate(4, (index) => const _JobCardSkeleton()),
      );
    }

    if (_jobs.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.work_off_rounded,
                size: 42,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد وظائف متاحة',
              style: TextStyle(
                color: darkTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'لم يتم العثور على وظائف مسجلة تحت فئة "${_selectedCategory!.name}"',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedTextColor, fontSize: 12.5),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.work_history_rounded, color: primaryColor, size: 20),
            const SizedBox(width: 8),
            Text(
              'وظائف ${_selectedCategory!.name}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkTextColor,
              ),
            ),
            const Spacer(),
            Text(
              '${_jobs.length} وظيفة',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: mutedTextColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _jobs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildJobItem(_jobs[index], index);
          },
        ),
      ],
    );
  }

  // ============================================================
  // بطاقة الوظيفة الأنيقة
  // ============================================================

  Widget _buildJobItem(Profession job, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 280 + (index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withOpacity(0.04),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.business_center_rounded,
                color: primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: darkTextColor,
                    ),
                  ),
                  if (job.query.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      job.query,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: mutedTextColor),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '#${job.id}',
                style: TextStyle(
                  fontSize: 11,
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // حالة لا توجد فئات
  // ============================================================

  Widget _buildEmptyCategories() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(Icons.category_outlined, size: 40, color: mutedTextColor),
          const SizedBox(height: 8),
          Text(
            'لا توجد فئات متاحة حالياً',
            style: TextStyle(color: mutedTextColor, fontSize: 13.5),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Skeletons
  // ============================================================

  Widget _buildCategoriesSkeleton() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          return const _ShimmerBox(
            width: 110,
            height: 48,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          );
        },
      ),
    );
  }
}

// ============================================================
// Interactive Category Chip
// ============================================================

class _CategoryChip extends StatefulWidget {
  final JobCategory category;
  final bool selected;
  final Color primaryColor;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  State<_CategoryChip> createState() => _CategoryChipState();
}

class _CategoryChipState extends State<_CategoryChip> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: widget.selected ? widget.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.selected
                  ? widget.primaryColor
                  : const Color(0xFFE2E8F0),
              width: 1.5,
            ),
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: widget.primaryColor.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.selected) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                widget.category.name,
                style: TextStyle(
                  color: widget.selected
                      ? Colors.white
                      : const Color(0xFF334155),
                  fontSize: 13.5,
                  fontWeight: widget.selected
                      ? FontWeight.bold
                      : FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Job Skeleton Item
// ============================================================

class _JobCardSkeleton extends StatelessWidget {
  const _JobCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          const _ShimmerBox(
            width: 48,
            height: 48,
            borderRadius: BorderRadius.all(Radius.circular(15)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _ShimmerBox(
                  width: 140,
                  height: 14,
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
                SizedBox(height: 8),
                _ShimmerBox(
                  width: 90,
                  height: 11,
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const _ShimmerBox(
            width: 38,
            height: 22,
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Custom Lightweight Shimmer Animation
// ============================================================

class _ShimmerBox extends StatefulWidget {
  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;

  const _ShimmerBox({this.width, this.height, this.borderRadius});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(-1.0 + (_controller.value * 3), -0.3),
              end: Alignment(1.0 + (_controller.value * 3), 0.3),
              colors: const [
                Color(0xFFE2E8F0),
                Color(0xFFF1F5F9),
                Color(0xFFE2E8F0),
              ],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}
