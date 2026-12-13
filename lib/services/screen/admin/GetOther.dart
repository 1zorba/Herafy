import 'dart:ui';

import 'package:chatApp/services/models/admin/PaginatedUsers.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/Avater_image.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/InfoRow.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/ambientBackgroundGradients.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/empty.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/errorsloading.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/loading_widject.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/glassButton.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/UserCard.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/users_service.dart';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class GetOthers extends StatefulWidget {
  const GetOthers({super.key});

  @override
  State<GetOthers> createState() => _GetOthersState();
}

class _GetOthersState extends State<GetOthers> {
  // =============================================================
  // Service
  // =============================================================

  final UsersService usersService = UsersService();

  // =============================================================
  // Data
  // =============================================================

  List<dynamic> employers = [];
  List<dynamic> filteredEmployers = [];

  // =============================================================
  // Pagination
  // =============================================================

  final ScrollController _scrollController = ScrollController();

  int currentPage = 1;
  final int limit = 10;

  int totalEmployers = 0;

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

    getEmployers();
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

  Future<void> getEmployers() async {
    setState(() {
      loading = true;
      error = null;

      currentPage = 1;
      totalEmployers = 0;

      hasMore = true;
      isLoadingMore = false;

      employers.clear();
      filteredEmployers.clear();
    });

    try {
      final PaginatedUsers result = await usersService.getEmployers(
        page: 1,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        employers = result.data;
        filteredEmployers = result.data;

        currentPage = result.currentPage;
        totalEmployers = result.total;
        hasMore = result.hasMore;

        loading = false;
      });

      // تحميل صفحات إضافية إذا لم تمتلئ الشاشة.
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
  // Load More Employers
  // =============================================================

  Future<void> loadMoreEmployers() async {
    if (isLoadingMore || !hasMore || loading) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final PaginatedUsers result = await usersService.getEmployers(
        page: currentPage + 1,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        employers.addAll(result.data);

        currentPage = result.currentPage;
        totalEmployers = result.total;
        hasMore = result.hasMore;

        isLoadingMore = false;

        _applySearch();
      });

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
        SnackBar(content: Text('تعذر تحميل المزيد من أصحاب العمل: $e')),
      );
    }
  }

  // =============================================================
  // Scroll Listener
  // =============================================================

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      loadMoreEmployers();
    }
  }

  // =============================================================
  // Search
  // =============================================================

  void searchEmployers(String value) {
    setState(() {
      _applySearch();
    });
  }

  void _applySearch() {
    final query = searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      filteredEmployers = List.from(employers);
      return;
    }

    filteredEmployers = employers.where((employer) {
      final name = (employer['name'] ?? '').toString().toLowerCase();

      final role = (employer['role'] ?? '').toString().toLowerCase();

      final email = (employer['email'] ?? '').toString().toLowerCase();

      return name.contains(query) ||
          role.contains(query) ||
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
                  ? const Loading(Textloading: 'أصحاب العمل')
                  : error != null
                  ? ErrorsLoading(
                      message: error!,
                      onRetry: getEmployers,
                      errorname: 'أصحاب العمل',
                    )
                  : RefreshIndicator(
                      color: const Color(0xFF2DD4BF),
                      backgroundColor: const Color(0xFF0F172A),
                      onRefresh: getEmployers,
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

                          // Employers List
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                            sliver: filteredEmployers.isEmpty
                                ? const SliverToBoxAdapter(
                                    child: EmptyUsers(
                                      'لا يوجد أصحاب عمل متطابقون',
                                    ),
                                  )
                                : SliverList(
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final employer = filteredEmployers[index];

                                      return UserCard(
                                        worker: employer,
                                        index: index,
                                        onTap: () => _showDetails(employer),
                                      );
                                    }, childCount: filteredEmployers.length),
                                  ),
                          ),

                          // Loading More
                          SliverToBoxAdapter(
                            child: isLoadingMore
                                ? const Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Color(0xFF2DD4BF),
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
                  'أصحاب العمل والشركات',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'سجل مسؤولي التوظيف والجهات المشغلة',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ],
            ),

            glassButton(icon: Iconsax.refresh_2, onTap: getEmployers),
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
                      const Color(0xFF2DD4BF).withOpacity(0.16),
                      Colors.white.withOpacity(0.02),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFF2DD4BF).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2DD4BF).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFF2DD4BF).withOpacity(0.35),
                        ),
                      ),
                      child: const Icon(
                        Iconsax.buildings,
                        color: Color(0xFF2DD4BF),
                        size: 24,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'جهات وأصحاب العمل',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            '$totalEmployers صاحب عمل مسجل في النظام',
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
                  onChanged: searchEmployers,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'ابحث بالاسم، الدور، أو البريد...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Iconsax.search_normal_1,
                      color: Color(0xFF2DD4BF),
                      size: 20,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();

                              setState(() {
                                filteredEmployers = List.from(employers);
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
  // Employer Details BottomSheet
  // =============================================================

  void _showDetails(Map<String, dynamic> employer) {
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
                  color: const Color(0xFF0C1322).withOpacity(0.94),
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
                          image: employer['image_url'],
                          size: 84,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        employer['name'] ?? 'بدون اسم',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D9488).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF2DD4BF).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            employer['role'] ?? 'صاحب عمل',
                            style: const TextStyle(
                              color: Color(0xFF2DD4BF),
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
                        value: employer['email'] ?? '-',
                      ),

                      InfoRow(
                        icon: Iconsax.call,
                        title: 'رقم الهاتف',
                        value: '${employer['phone'] ?? '-'}',
                      ),

                      InfoRow(
                        icon: Iconsax.location,
                        title: 'العنوان',
                        value: employer['address'] ?? '-',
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
