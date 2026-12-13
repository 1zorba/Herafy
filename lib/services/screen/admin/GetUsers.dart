import 'dart:ui';

import 'package:chatApp/services/models/admin/PaginatedUsers.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/users_service.dart';

import 'package:chatApp/services/screen/admin/widgetAdmin/Avater_image.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/InfoRow.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/WorkerCard.dart';

import 'package:chatApp/services/screen/admin/widgetAdmin/ambientBackgroundGradients.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/empty.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/errorsloading.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/glassButton.dart';
import 'package:chatApp/services/screen/admin/widgetAdmin/loading_widject.dart';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class Getusers extends StatefulWidget {
  const Getusers({super.key});

  @override
  State<Getusers> createState() => _GetusersState();
}

class _GetusersState extends State<Getusers> {
  final UsersService usersService = UsersService();

  final ScrollController _scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  List<dynamic> workers = [];
  List<dynamic> filteredWorkers = [];

  int currentPage = 1;
  final int limit = 10;
  int totalUsers = 0;

  bool loading = true;
  bool isLoadingMore = false;
  bool hasMore = true;

  String? error;

  final Color primaryColor = const Color(0xFF38BDF8);

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
    getUsers();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // جلب المستخدمين من الصفحة الأولى
  Future<void> getUsers() async {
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
      final PaginatedUsers result = await usersService.getUsers(
        page: 1,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        workers = result.data;
        filteredWorkers = result.data;

        currentPage = result.currentPage;
        totalUsers = result.total;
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

  // تحميل المزيد عند التمرير
  Future<void> loadMoreUsers() async {
    if (isLoadingMore || !hasMore || loading) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final nextPage = currentPage + 1;

      final PaginatedUsers result = await usersService.getUsers(
        page: nextPage,
        limit: limit,
      );

      if (!mounted) return;

      setState(() {
        workers.addAll(result.data);

        currentPage = result.currentPage;
        totalUsers = result.total;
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
          content: Text('تعذر تحميل المزيد: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // مراقبة التمرير
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      loadMoreUsers();
    }
  }

  // التأكد من تحميل المزيد إذا كانت الشاشة غير ممتلئة
  void _checkIfNeedMore() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      if (_scrollController.position.extentAfter < 300) {
        loadMoreUsers();
      }
    });
  }

  // البحث
  void searchUsers(String value) {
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
      final name = (worker['name'] ?? '').toString().toLowerCase();
      final role = (worker['role'] ?? '').toString().toLowerCase();
      final email = (worker['email'] ?? '').toString().toLowerCase();

      return name.contains(query) ||
          role.contains(query) ||
          email.contains(query);
    }).toList();
  }

  // واجهة الخلفية
  Widget _buildBackground() {
    return const ambientBackgroundGradients();
  }

  // AppBar
  Widget _buildGlassAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      floating: true,
      automaticallyImplyLeading: false,
      title: const Text(
        'إدارة المستخدمين',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: getUsers,
          icon: Icon(Iconsax.refresh, color: primaryColor),
        ),
      ],
    );
  }

  // رأس الصفحة
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              primaryColor.withOpacity(0.22),
              const Color(0xFF0F172A).withOpacity(0.75),
            ],
          ),
          border: Border.all(color: primaryColor.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Iconsax.people, color: primaryColor, size: 27),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إجمالي المستخدمين',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '$totalUsers مستخدم',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Iconsax.profile_2user,
              color: primaryColor.withOpacity(0.8),
              size: 30,
            ),
          ],
        ),
      ),
    );
  }

  // مربع البحث
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: TextField(
        controller: searchController,
        onChanged: searchUsers,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'ابحث بالاسم أو البريد أو الصلاحية...',
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
          prefixIcon: Icon(Iconsax.search_normal, color: primaryColor),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    searchUsers('');
                  },
                  icon: const Icon(Iconsax.close_circle, color: Colors.white54),
                )
              : null,
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: primaryColor),
          ),
        ),
      ),
    );
  }

  // تفاصيل المستخدم
  void _showDetails(Map<String, dynamic> worker) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: Color(0xFF111827),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(height: 22),

                  AvaterImage(image: worker['image_url'], size: 90),

                  const SizedBox(height: 14),

                  Text(
                    worker['name']?.toString() ?? 'بدون اسم',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    worker['role']?.toString() ?? 'غير محدد',
                    style: TextStyle(color: primaryColor, fontSize: 14),
                  ),

                  const SizedBox(height: 24),

                  InfoRow(
                    icon: Iconsax.sms,
                    title: 'البريد الإلكتروني',
                    value: worker['email']?.toString() ?? 'غير متوفر',
                  ),

                  InfoRow(
                    icon: Iconsax.call,
                    title: 'رقم الهاتف',
                    value: worker['phone']?.toString() ?? 'غير متوفر',
                  ),

                  InfoRow(
                    icon: Iconsax.location,
                    title: 'العنوان',
                    value: worker['address']?.toString() ?? 'غير متوفر',
                  ),

                  const SizedBox(height: 20),

                  if (worker['profile'] != null) ...[
                    const Divider(color: Colors.white12),
                    const SizedBox(height: 12),

                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'معلومات إضافية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    InfoRow(
                      icon: Iconsax.star,
                      title: 'التقييم',
                      value:
                          worker['profile']['rating']?.toString() ??
                          'غير متوفر',
                    ),

                    InfoRow(
                      icon: Iconsax.briefcase,
                      title: 'الخبرة',
                      value:
                          worker['profile']['experience']?.toString() ??
                          'غير متوفر',
                    ),

                    InfoRow(
                      icon: Iconsax.award,
                      title: 'المهارات',
                      value:
                          worker['profile']['skills']?.toString() ??
                          'غير متوفر',
                    ),
                  ],

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // حالة عدم وجود نتائج
  Widget _buildEmptyState() {
    return const SliverFillRemaining(hasScrollBody: false, child: EmptyUsers('nothing'));
  }

  // حالة الخطأ
  Widget _buildErrorState() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: ErrorsLoading(
         errorname: error ?? 'حدث خطأ غير معروف',
        onRetry: getUsers, message: 'حاول مرة أخرى',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D18),
      body: Stack(
        children: [
          Positioned.fill(child: _buildBackground()),

          RefreshIndicator(
            color: primaryColor,
            backgroundColor: const Color(0xFF111827),
            onRefresh: getUsers,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                _buildGlassAppBar(),

                if (loading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Loading(Textloading: 'loading...',)),
                  )
                else if (error != null)
                  _buildErrorState()
                else ...[
                  SliverToBoxAdapter(child: _buildHeader()),

                  SliverToBoxAdapter(child: _buildSearchField()),

                  if (filteredWorkers.isEmpty)
                    _buildEmptyState()
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final worker = filteredWorkers[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: WorkerCard(
                              worker: worker,
                              index: index,
                              onTap: () {
                                _showDetails(Map<String, dynamic>.from(worker));
                              },
                            ),
                          );
                        }, childCount: filteredWorkers.length),
                      ),
                    ),

                  SliverToBoxAdapter(child: _buildPaginationFooter()),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // مؤشر تحميل الصفحات التالية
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
            'تم عرض جميع المستخدمين',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ),
      );
    }

    return const SizedBox(height: 20);
  }
}
