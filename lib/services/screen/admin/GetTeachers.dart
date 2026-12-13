import 'dart:ui';

import 'package:chatApp/services/models/admin/PaginatedUsers.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/users_service.dart';

import 'package:chatApp/services/screen/admin/widgetAdmin/Avater_image.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/InfoRow.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/UserCard.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/ambientBackgroundGradients.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/empty.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/errorsloading.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/glassButton.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/loading_widject.dart';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class GetTeachers extends StatefulWidget {
  const GetTeachers({super.key});

  @override
  State<GetTeachers> createState() => _GetTeachersState();
}

class _GetTeachersState extends State<GetTeachers> {
  final UsersService usersService = UsersService();

  final ScrollController _scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  List<dynamic> workers = [];
  List<dynamic> filteredWorkers = [];

  int currentPage = 1;
  final int limit = 10;
  int totalTeachers = 0;

  bool loading = true;
  bool isLoadingMore = false;
  bool hasMore = true;

  String? error;

  final Color primaryColor = const Color(0xFFFBBF24);

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
    getWorkers();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // =============================================================
  // جلب المعلمين - الصفحة الأولى
  // =============================================================

  Future<void> getWorkers() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
      currentPage = 1;
      hasMore = true;
      workers = [];
      filteredWorkers = [];
    });

    try {
      final PaginatedUsers result = await usersService.getTeachers(
        page: 1,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        workers = result.data;
        filteredWorkers = result.data;

        currentPage = result.currentPage;
        totalTeachers = result.total;
        hasMore = result.hasMore;

        loading = false;
      });

      _checkIfNeedMore();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // =============================================================
  // تحميل المزيد من المعلمين
  // =============================================================

  Future<void> loadMoreTeachers() async {
    if (isLoadingMore || !hasMore || loading) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final nextPage = currentPage + 1;

      final PaginatedUsers result = await usersService.getTeachers(
        page: nextPage,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        workers.addAll(result.data);

        currentPage = result.currentPage;
        totalTeachers = result.total;
        hasMore = result.hasMore;

        _applySearch();

        isLoadingMore = false;
      });

      _checkIfNeedMore();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingMore = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر تحميل المزيد من المعلمين: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // =============================================================
  // مراقبة التمرير
  // =============================================================

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      loadMoreTeachers();
    }
  }

  // =============================================================
  // تحميل المزيد إذا لم تمتلئ الشاشة
  // =============================================================

  void _checkIfNeedMore() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      if (_scrollController.position.extentAfter < 300) {
        loadMoreTeachers();
      }
    });
  }

  // =============================================================
  // البحث
  // =============================================================

  void searchWorkers(String value) {
    setState(() {
      _applySearch();
    });
  }

  void _applySearch() {
    final query = searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      filteredWorkers = List.from(workers);
      return;
    }

    filteredWorkers = workers.where((worker) {
      final name = worker['name']?.toString().toLowerCase() ?? '';
      final profession = worker['profession']?.toString().toLowerCase() ?? '';
      final email = worker['email']?.toString().toLowerCase() ?? '';

      return name.contains(query) ||
          profession.contains(query) ||
          email.contains(query);
    }).toList();
  }

  // =============================================================
  // واجهة الصفحة
  // =============================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),
        body: Stack(
          children: [
            ambientBackgroundGradients(),

            SafeArea(
              child: loading
                  ? const Loading(Textloading: "المعلمين")
                  : error != null
                  ? ErrorsLoading(
                      message: error!,
                      onRetry: getWorkers,
                      errorname: 'المعلمين',
                    )
                  : RefreshIndicator(
                      color: primaryColor,
                      backgroundColor: const Color(0xFF0F172A),
                      onRefresh: getWorkers,
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        slivers: [
                          _buildGlassAppBar(),

                          SliverToBoxAdapter(child: _buildHeader()),

                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                            sliver: filteredWorkers.isEmpty
                                ? const SliverToBoxAdapter(
                                    child: EmptyUsers(
                                      'لا يوجد معلمون متطابقون',
                                    ),
                                  )
                                : SliverList(
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final worker = filteredWorkers[index];

                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: UserCard(
                                          worker: worker,
                                          index: index,
                                          onTap: () {
                                            _showDetails(
                                              Map<String, dynamic>.from(worker),
                                            );
                                          },
                                        ),
                                      );
                                    }, childCount: filteredWorkers.length),
                                  ),
                          ),

                          SliverToBoxAdapter(child: _buildPaginationFooter()),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // AppBar زجاجي مصقول
  // =============================================================

  Widget _buildGlassAppBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            glassButton(
              icon: Iconsax.arrow_right_3,
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
            ),

            const Column(
              children: [
                Text(
                  'إدارة المعلمين والمدربين',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'سجل الكوادر التعليمية والتخصصات',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ],
            ),

            glassButton(icon: Iconsax.refresh_2, onTap: getWorkers),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // رأس الصفحة وحقل البحث البلوري
  // =============================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withOpacity(0.15),
                      Colors.white.withOpacity(0.02),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: primaryColor.withOpacity(0.28)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: primaryColor.withOpacity(0.35),
                        ),
                      ),
                      child: Icon(
                        Iconsax.teacher,
                        color: primaryColor,
                        size: 24,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الكادر التعليمي',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            '$totalTeachers معلم مسجل في المنظومة حالياً',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // حقل البحث الزجاجي
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: searchWorkers,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم المعلم، التخصص، أو البريد...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(
                      Iconsax.search_normal_1,
                      color: primaryColor,
                      size: 20,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();
                              searchWorkers('');
                            },
                            icon: const Icon(
                              Iconsax.close_circle,
                              color: Color(0xFF94A3B8),
                              size: 18,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // نافذة التفاصيل السفلية
  // =============================================================

  void _showDetails(Map<String, dynamic> worker) {
    final profile = worker['profile'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 30),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C1322).withOpacity(0.95),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      Center(
                        child: AvaterImage(
                          image: worker['image_url'],
                          size: 84,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        worker['name']?.toString() ?? 'بدون اسم',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            worker['profession']?.toString() ?? 'معلم',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      InfoRow(
                        icon: Iconsax.sms,
                        title: 'البريد الإلكتروني',
                        value: worker['email']?.toString() ?? '-',
                      ),

                      InfoRow(
                        icon: Iconsax.call,
                        title: 'رقم الهاتف',
                        value: worker['phone']?.toString() ?? '-',
                      ),

                      InfoRow(
                        icon: Iconsax.location,
                        title: 'العنوان',
                        value: worker['address']?.toString() ?? '-',
                      ),

                      InfoRow(
                        icon: Iconsax.star_1,
                        title: 'التقييم',
                        value: profile?['Rating']?.toString() ?? '0',
                      ),

                      InfoRow(
                        icon: Iconsax.briefcase,
                        title: 'سنوات الخبرة',
                        value: profile?['Experience']?.toString() ?? 'لا توجد',
                      ),

                      InfoRow(
                        icon: Iconsax.award,
                        title: 'المهارات والاعتمادات',
                        value: profile?['Skills']?.toString() ?? 'لا توجد',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // =============================================================
  // مؤشر تحميل الصفحات التالية
  // =============================================================

  Widget _buildPaginationFooter() {
    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.all(22),
        child: Center(
          child: SizedBox(
            width: 25,
            height: 25,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: primaryColor,
            ),
          ),
        ),
      );
    }

    if (!hasMore && workers.isNotEmpty) {
      return const Padding(
        padding: EdgeInsets.all(22),
        child: Center(
          child: Text(
            'تم عرض جميع المعلمين',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ),
      );
    }

    return const SizedBox(height: 20);
  }
}
