import 'package:chatApp/services/data/services/BaseUrl.dart';
import 'package:chatApp/services/screen/Auth/ProfessionSelectionScreen.dart';
import 'package:flutter/material.dart';
import 'package:chatApp/services/models/job_category.dart';
import 'package:chatApp/services/widgets/userrole.dart';
 
class JobCategoriesScreen extends StatefulWidget {
  final UserRole role;
  final Map<String, dynamic> userData;

  const JobCategoriesScreen({
    super.key,
    required this.role,
    required this.userData,
  });

  @override
  State<JobCategoriesScreen> createState() =>
      _JobCategoriesScreenState();
}

class _JobCategoriesScreenState extends State<JobCategoriesScreen> {
  final Baseurl _api = Baseurl();

  List<JobCategory> _categories = [];

  bool _isLoading = true;
  String? _errorMessage;

  final Color primaryColor = const Color(0xFF6366F1);
  final Color backgroundColor = const Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      List<JobCategory> categories;

      if (widget.role == UserRole.worker) {
        categories = await _api.getWorkerJobCategories();
      } else if (widget.role == UserRole.teacher) {
        categories = await _api.getTeacherJobCategories();
      } else {
        categories = [];
      }

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  String get _title {
    if (widget.role == UserRole.teacher) {
      return 'فئات المعلمين';
    }

    return 'فئات العمال';
  }

  String get _subtitle {
    if (widget.role == UserRole.teacher) {
      return 'اختر الفئة التعليمية التي تنتمي إليها';
    }

    return 'اختر فئة العمل المناسبة لك';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(22),
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: primaryColor,
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildError();
    }

    if (_categories.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد فئات متاحة حالياً',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: primaryColor,
      onRefresh: _loadCategories,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 10),

          const Text(
            'مرحباً بك ',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            _subtitle,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
          ),

          const SizedBox(height: 25),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.90,
            ),
            itemBuilder: (context, index) {
              return _buildCategoryCard(
                _categories[index],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(JobCategory category) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfessionSelectionScreen(
              userData: widget.userData,
              role: widget.role,
              categoryId: category.id,
              categoryName: category.name,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A)
                  .withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                child: _buildCategoryImage(category),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Text(
                    category.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          primaryColor.withOpacity(0.08),
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    child: Text(
                      'عرض الوظائف',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryImage(JobCategory category) {
    String imageUrl = category.imageUrl.trim();

    if (imageUrl.isEmpty) {
      return _buildPlaceholder();
    }

    // إذا كان الرابط كاملاً
    if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    }

    // إصلاح المسارات التي تأتي مثل:
    // file:///job_categories/xxx.jpg
    imageUrl = imageUrl.replaceFirst(
      'file:///',
      '',
    );

    // إزالة / من البداية حتى لا يصبح لدينا //
    imageUrl = imageUrl.replaceFirst(
      RegExp(r'^/+'),
      '',
    );

    final String fullUrl =
        '$_api/storage/$imageUrl';

    print('CATEGORY IMAGE URL: $fullUrl');

    return Image.network(
      fullUrl,
      fit: BoxFit.cover,
      errorBuilder:
          (context, error, stackTrace) {
        print(
          'CATEGORY IMAGE ERROR: $error',
        );
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: Icon(
        Icons.work_outline_rounded,
        size: 50,
        color: primaryColor.withOpacity(0.5),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 60,
              color: Colors.grey[400],
            ),

            const SizedBox(height: 16),

            const Text(
              'تعذر تحميل الفئات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _errorMessage ??
                  'حدث خطأ غير معروف',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _loadCategories,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child:
                  const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}