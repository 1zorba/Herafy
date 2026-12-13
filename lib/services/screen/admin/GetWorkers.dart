import 'dart:ui';

import 'package:chatApp/services/models/admin/PaginatedUsers.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Avater_image.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/InfoRow.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/UserCard.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/WorkerCard.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/ambientBackgroundGradients.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/empty.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/errorsloading.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/glassButton.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/loading_widject.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/users_service.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';

class Getworkers extends StatefulWidget {
  const Getworkers({super.key});

  @override
  State<Getworkers> createState() => _GetworkersState();
}

class _GetworkersState extends State<Getworkers> {
 
  final UsersService usersService = UsersService();

  // =============================================================
  // Data
  // =============================================================

  List<dynamic> workers = [];
  List<dynamic> filteredWorkers = [];

  // =============================================================
  // Pagination
  // =============================================================

  final ScrollController _scrollController = ScrollController();

  int currentPage = 1;
  final int limit = 10;

  int totalWorkers = 0;

  bool isLoadingMore = false;
  bool hasMore = true;

  // =============================================================
  // Loading & Errors
  // =============================================================

  bool loading = true;
  String? error;

  // =============================================================
  // Search
  // =============================================================

  final TextEditingController searchController = TextEditingController();

  // =============================================================
  // Init & Dispose
  // =============================================================

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    getWorkers();
  }

  @override
  void dispose() {
    searchController.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  // =============================================================
  // Get First Page / Refresh
  // =============================================================

  Future<void> getWorkers() async {
    setState(() {
      loading = true;
      error = null;

      currentPage = 1;
      totalWorkers = 0;

      hasMore = true;
      isLoadingMore = false;

      workers.clear();
      filteredWorkers.clear();
    });

    try {
      final PaginatedUsers result = await usersService.getWorkers(
        page: 1,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        workers = result.data;
        filteredWorkers = result.data;

        currentPage = result.currentPage;
        totalWorkers = result.total;
        hasMore = result.hasMore;

        loading = false;
      });

      // إذا كانت البيانات لا تملأ الشاشة،
      // نحاول تحميل الصفحة التالية تلقائياً.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onScroll();
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  // =============================================================
  // Load More Workers
  // =============================================================

  Future<void> loadMoreWorkers() async {
    if (isLoadingMore || !hasMore || loading) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final PaginatedUsers result = await usersService.getWorkers(
        page: currentPage + 1,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        workers.addAll(result.data);

        currentPage = result.currentPage;
        totalWorkers = result.total;
        hasMore = result.hasMore;

        isLoadingMore = false;

        _applySearch();
      });

      // فحص ما إذا كنا بحاجة إلى تحميل صفحة أخرى
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onScroll();
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingMore = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحميل المزيد من العمال: $e')),
      );
    }
  }

  // =============================================================
  // Scroll Listener
  // =============================================================

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      loadMoreWorkers();
    }
  }

  // =============================================================
  // Search
  // =============================================================

  void searchWorkers(String value) {
    _applySearch();
  }

  void _applySearch() {
    final query = searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      filteredWorkers = List.from(workers);
      return;
    }

    filteredWorkers = workers.where((worker) {
      final name = (worker['name'] ?? '').toString().toLowerCase();

      final profession = (worker['profession'] ?? worker['job']?['name'] ?? '')
          .toString()
          .toLowerCase();

      final email = (worker['email'] ?? '').toString().toLowerCase();

      return name.contains(query) ||
          profession.contains(query) ||
          email.contains(query);
    }).toList();
  }

  // =============================================================
  // Build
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
                  ? const Loading(Textloading: "العمال")
                  : error != null
                  ? ErrorsLoading(
                      message: error!,
                      onRetry: getWorkers,
                      errorname: 'العمال',
                    )
                  : RefreshIndicator(
                      color: const Color(0xFFA855F7),
                      backgroundColor: const Color(0xFF0F172A),
                      onRefresh: getWorkers,
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        slivers: [
                          // AppBar
                          _buildGlassAppBar(),

                          // Header & Search
                          SliverToBoxAdapter(child: _buildHeader()),

                          // Workers List
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                            sliver: filteredWorkers.isEmpty
                                ? const SliverToBoxAdapter(
                                    child: EmptyUsers('لا يوجد عمال متطابقين'),
                                  )
                                : SliverList(
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final worker = filteredWorkers[index];

                                      return WorkerCard(
                                        worker: worker,
                                        index: index,
                                        onTap: () => _showDetails(worker),
                                      );
                                    }, childCount: filteredWorkers.length),
                                  ),
                          ),

                          // Loading More Indicator
                          SliverToBoxAdapter(
                            child: isLoadingMore
                                ? const Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Color(0xFFA855F7),
                                      ),
                                    ),
                                  )
                                : const SizedBox(height: 20),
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

  // =============================================================
  // Glass AppBar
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
                  'سجل العمال والحرفيين',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'إدارة الحرفيين ومقدمي الخدمات الميدانية',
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
  // Header & Search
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
                      const Color(0xFFA855F7).withOpacity(0.16),
                      Colors.white.withOpacity(0.02),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFA855F7).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFA855F7).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFFA855F7).withOpacity(0.35),
                        ),
                      ),
                      child: const Icon(
                        Iconsax.user_cirlce_add,
                        color: Color(0xFFA855F7),
                        size: 24,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الكفاءات المهنية والحرفية',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            '$totalWorkers عامل وفني مسجل في المنظومة حالياً',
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

          // Search Field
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
                    hintText: 'ابحث باسم العامل، التخصص، أو البريد...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),

                    prefixIcon: const Icon(
                      Iconsax.search_normal_1,
                      color: Color(0xFFA855F7),
                      size: 20,
                    ),

                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();

                              setState(() {
                                filteredWorkers = List.from(workers);
                              });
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
  // Worker Details BottomSheet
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
                        worker['name'] ?? 'بدون اسم',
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
                            color: const Color(0xFFA855F7).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFA855F7).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            worker['profession'] ??
                                worker['job']?['name'] ??
                                'عامل مهني',
                            style: const TextStyle(
                              color: Color(0xFFA855F7),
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
                        value: worker['email'] ?? '-',
                      ),

                      InfoRow(
                        icon: Iconsax.call,
                        title: 'رقم الهاتف',
                        value: '${worker['phone'] ?? '-'}',
                      ),

                      InfoRow(
                        icon: Iconsax.location,
                        title: 'العنوان ومكان العمل',
                        value: worker['address'] ?? '-',
                      ),

                      InfoRow(
                        icon: Iconsax.star_1,
                        title: 'التقييم العام',
                        value: profile?['Rating']?.toString() ?? '0',
                      ),

                      InfoRow(
                        icon: Iconsax.briefcase,
                        title: 'سنوات الخبرة',
                        value: profile?['Experience'] ?? 'حديث',
                      ),

                      InfoRow(
                        icon: Iconsax.award,
                        title: 'المهارات المكتسبة',
                        value: profile?['Skills'] ?? 'لا توجد بيانات مسجلة',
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
}
