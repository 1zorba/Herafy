import 'dart:ui';
import 'package:chatApp/market/helpers/auth_token_helper.dart';
import 'package:chatApp/market/presentation/clients/favorites/favorites_screen.dart';
import 'package:chatApp/market/presentation/clients/screens/notifications/notification_screen.dart';
import 'package:chatApp/market/presentation/home/screens/listings/all_user_listing_screen.dart';
import 'package:chatApp/services/screen/Home/MainGatewayScreen.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_categories_types_cubit.dart';
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_categories_types_state.dart';
import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/market/data/models/markets/market_category_with_types.dart';
import 'package:chatApp/market/data/models/markets/market_type.dart';
import 'package:chatApp/market/data/repositories/market_categories_type_repository.dart';
import 'package:chatApp/market/data/web/admin/market/market_categories_web_type_service.dart';
import 'package:chatApp/market/presentation/home/screens/listings/create_listing_screen.dart';
import 'package:chatApp/market/presentation/home/screens/listings/listings_screen.dar.dart';
import 'package:chatApp/market/presentation/home/widget/categories/NoTypesCard.dart';
import 'package:chatApp/market/presentation/home/widget/categories/type_card.dart';
import 'package:chatApp/services/screen/Auth/clients/profile.dart';
import 'package:chatApp/services/screen/Auth/login.dart';
 import 'package:chatApp/services/screen/Home/conversations_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MarketCategoriesScreen extends StatelessWidget {
  const MarketCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MarketCategoriesCubit(
        repository: MarketCategoriesRepository(
          webService: MarketCategoriesWebService(),
        ),
      )..loadCategories(),
      child: const _MarketCategoriesView(),
    );
  }
}

class _MarketCategoriesView extends StatefulWidget {
  const _MarketCategoriesView();

  @override
  State<_MarketCategoriesView> createState() => _MarketCategoriesViewState();
}

class _MarketCategoriesViewState extends State<_MarketCategoriesView>
    with SingleTickerProviderStateMixin {
  int _currentNavIndex = 1; // الفئات محددة افتراضياً
  int? _selectedCategoryId;
  final TextEditingController _searchController = TextEditingController();
  late final AnimationController _introController;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _introController.dispose();
    super.dispose();
  }

  void _onCategorySelected(int categoryId) {
    HapticFeedback.selectionClick();
    setState(() => _selectedCategoryId = categoryId);
  }

  void _onTypeTap(MarketType type) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) =>
            ListingsScreen(typeId: type.id, title: type.name),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(-.08, .04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _openPage(Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _onNavTap(int index) {
    if (_currentNavIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentNavIndex = index);

    switch (index) {
      case 0:
        // العودة لشاشة الهوم الرئيسية
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (_) => const job()),
        // );
        break;
      case 1:
        // الصفحة الحالية (الفئات)
        break;
      case 2:
        // شاشة جميع الإعلانات
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ListingsScreen(title: 'جميع الإعلانات'),
          ),
        );
        break;
      case 3:
        // إضافة إعلان جديد
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateListingScreen()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),
        drawer: _buildModernDrawer(),
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              top: false,
              child: BlocBuilder<MarketCategoriesCubit, MarketCategoriesState>(
                builder: (context, state) {
                  if (state is MarketCategoriesLoading) {
                    return const _MarketLoadingState();
                  }

                  if (state is MarketCategoriesError) {
                    return _MarketErrorState(
                      message: state.message,
                      onRetry: () => context
                          .read<MarketCategoriesCubit>()
                          .loadCategories(force: true),
                    );
                  }

                  if (state is MarketCategoriesEmpty) {
                    return _MarketEmptyState(
                      onRetry: () => context
                          .read<MarketCategoriesCubit>()
                          .loadCategories(force: true),
                    );
                  }

                  if (state is MarketCategoriesSuccess) {
                    final categories = state.categories;
                    if (categories.isEmpty) {
                      return _MarketEmptyState(
                        onRetry: () => context
                            .read<MarketCategoriesCubit>()
                            .loadCategories(force: true),
                      );
                    }

                    if (_selectedCategoryId == null ||
                        !categories.any((c) => c.id == _selectedCategoryId)) {
                      _selectedCategoryId = categories.first.id;
                    }

                    final selectedCategory = categories.firstWhere(
                      (category) => category.id == _selectedCategoryId,
                      orElse: () => categories.first,
                    );
                    final activeTypes = selectedCategory.types
                        .where((type) => type.isActive)
                        .toList();

                    return RefreshIndicator(
                      color: const Color(0xFF38BDF8),
                      backgroundColor: const Color(0xFF0F172A),
                      onRefresh: () => context
                          .read<MarketCategoriesCubit>()
                          .loadCategories(force: true),
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        slivers: [
                          SliverToBoxAdapter(
                            child: _buildHeader(categories.length),
                          ),
                          SliverToBoxAdapter(
                            child: _buildCategorySection(categories),
                          ),
                          SliverToBoxAdapter(
                            child: _buildTypesSection(
                              selectedCategory,
                              activeTypes,
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 38)),
                        ],
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildGlassBottomNav(),
      ),
    );
  }

  // ============================================================
  // Header زجاجي مع زر القائمة والبحث
  // ============================================================

  Widget _buildHeader(int categoryCount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 52, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Builder(
                    builder: (ctx) => _HeaderIconButton(
                      icon: Iconsax.menu_1,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Scaffold.of(ctx).openDrawer();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سوق الحراج المفتوح',
                          style: TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'تصفح الفئات والمعروضات',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _HeaderIconButton(
                    icon: Iconsax.bag_2,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const ListingsScreen(title: 'جميع الإعلانات'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // حقل البحث الزجاجي
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        icon: const Icon(
                          Iconsax.search_normal_1,
                          color: Color(0xFF38BDF8),
                          size: 19,
                        ),
                        hintText: 'ابحث عن صنف، سلعة، أو معدات...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        border: InputBorder.none,
                        suffixIcon: IconButton(
                          onPressed: () {
                            _searchController.clear();
                            FocusScope.of(context).unfocus();
                          },
                          icon: const Icon(
                            Iconsax.close_circle,
                            color: Color(0xFF64748B),
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  const Icon(
                    Iconsax.verify,
                    color: Color(0xFF38BDF8),
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$categoryCount أقسام معتمدة ومجهزة بكافة الأصناف',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // قسم الفئات الأفقية
  // ============================================================

  Widget _buildCategorySection(List<MarketCategoryWithTypes> categories) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _SectionTitle(
              icon: Iconsax.category_2,
              title: 'تصفح الأقسام الرئيسية',
              subtitle: 'اختر الفئة المناسبة لاستعراض الأنواع المرتبطة بها',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 116,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final category = categories[index];
                return _CategoryItem(
                  category: category,
                  isSelected: category.id == _selectedCategoryId,
                  onTap: () => _onCategorySelected(category.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // قسم الأنواع المرتبطة بالفئة
  // ============================================================

  Widget _buildTypesSection(
    MarketCategoryWithTypes selectedCategory,
    List<MarketType> activeTypes,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _SectionTitle(
                    icon: Iconsax.box_1,
                    title: 'أنواع معروضات (${selectedCategory.name})',
                    subtitle: 'اختر النوع لعرض قوائم الإعلانات المتوفرة',
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF38BDF8).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF38BDF8).withOpacity(0.28),
                    ),
                  ),
                  child: Text(
                    '${activeTypes.length} نوع متاح',
                    style: const TextStyle(
                      color: Color(0xFF38BDF8),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(.05, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: activeTypes.isEmpty
                ? NoTypesCard(key: ValueKey(selectedCategory.id))
                : SizedBox(
                    key: ValueKey(selectedCategory.id),
                    height: 154,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: activeTypes.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final type = activeTypes[index];
                        return TypeCard(
                          type: type,
                          onTap: () => _onTypeTap(type),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // شريط التنقل السفلي الزجاجي (Bottom Navigation Bar)
  // ============================================================

  Widget _buildGlassBottomNav() {
    final navItems = [
      {'icon': Iconsax.home_2, 'label': 'الرئيسية'},
      {'icon': Iconsax.category, 'label': 'الفئات'},
      {'icon': Iconsax.bag_2, 'label': 'الإعلانات'},
      {'icon': Iconsax.add_circle, 'label': 'إضافة إعلان'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF080C14).withOpacity(0.94),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final isSelected = _currentNavIndex == index;

              return InkWell(
                onTap: () => _onNavTap(index),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF38BDF8).withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: isSelected
                        ? Border.all(
                            color: const Color(0xFF38BDF8).withOpacity(0.3),
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 20,
                        color: isSelected
                            ? const Color(0xFF38BDF8)
                            : const Color(0xFF64748B),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: isSelected
                              ? FontWeight.w900
                              : FontWeight.w600,
                          color: isSelected
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // القائمة الجانبية الزجاجية الحديثة (Drawer)
  // ============================================================

  Widget _buildModernDrawer() {
    return Drawer(
      width: 295,
      backgroundColor: const Color(0xFF0B111E).withOpacity(0.96),
      surfaceTintColor: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: SafeArea(
          child: Column(
            children: [
              _buildDrawerHeader(),
              const Divider(color: Colors.white10, height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _drawerSectionTitle('التنقل السريع'),
                    _drawerItem(
                      icon: Iconsax.home_2,
                      title: 'الرئيسية (الخدمات)',
                      color: const Color(0xFF38BDF8),
                      onTap: () => _openPage(const MainGatewayScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.shop,
                      title: 'سوق الحراج المفتوح',
                      color: const Color(0xFFFBBF24),
                      selected: true,
                      onTap: () => Navigator.pop(context),
                    ),
                    _drawerItem(
                      icon: Iconsax.bag_2,
                      title: 'تصفح الإعلانات',
                      color: const Color(0xFF34D399),
                      onTap: () => _openPage(
                        const ListingsScreen(title: 'جميع الإعلانات'),
                      ),
                    ),
                    _drawerItem(
                      icon: Iconsax.add_circle,
                      title: 'إنشاء إعلان جديد',
                      color: const Color.fromARGB(255, 34, 14, 99),
                      onTap: () => _openPage(const CreateListingScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.buildings,
                      title: 'اعلاناتي',
                      color: const Color(0xFFA855F7),
                      onTap: () => _openPage(const UserListingScreen()),
                    ),
                    const SizedBox(height: 8),
                    _drawerSectionTitle('الحساب والمراسلات'),
                    _drawerItem(
                      icon: Iconsax.user_edit,
                      title: 'الملف الشخصي',
                      color: const Color(0xFF818CF8),
                      onTap: () => _openPage(ProfileScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.notification,
                      title: 'الاشعارات',
                      color: const Color.fromARGB(255, 5, 28, 230),
                      onTap: () => _openPage(NotificationScreen()),
                    ),

                    _drawerItem(
                      icon: Iconsax.messages_2,
                      title: 'صندوق المحادثات',
                      color: const Color(0xFF2DD4BF),
                      onTap: () => _openPage(ConversationsScreen()),
                    ),
                    _drawerItem(
                      icon: Iconsax.heart,
                      title: 'المفضلة',
                      color: Colors.redAccent,
                      onTap: () async {
                        Navigator.pop(context);

                        final token = await AuthTokenHelper.getToken();

                        if (token == null || token.isEmpty) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('يجب تسجيل الدخول أولاً'),
                            ),
                          );

                          return;
                        }

                        if (!context.mounted) return;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FavoritesScreen(
                              baseUrl: '${ipClass().ip}/api',
                              token: token,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white10, height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: _drawerItem(
                  icon: Iconsax.logout,
                  title: 'تسجيل الخروج',
                  color: const Color(0xFFF43F5E),
                  onTap: () async {
                    _handleLogout();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
            ),
            child: const ClipOval(
              child: Image(
                image: AssetImage('images/logo/logo3.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'منصة حرفي',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'سوق الإعلانات والخدمات المفتوحة',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF64748B),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: selected ? color.withOpacity(0.12) : Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            borderRadius: BorderRadius.circular(14),
            splashColor: color.withOpacity(0.15),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(selected ? 0.25 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withOpacity(0.25)),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w900
                            : FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                  ),
                  Icon(
                    Iconsax.arrow_left_2,
                    size: 13,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // هالات التوهج الخلفية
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
              top: 320,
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
                  color: const Color(0xFFFBBF24).withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// زر الرأس الدائري الزجاجي
// ============================================================

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 42,
            height: 42,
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
}

// ============================================================
// ترويسة الأقسام بخطوط عريضة
// ============================================================

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF38BDF8).withOpacity(0.12),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: const Color(0xFF38BDF8).withOpacity(0.28),
            ),
          ),
          child: Icon(icon, color: const Color(0xFF38BDF8), size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// عنصر الفئة الأفقي بنمط زجاجي مضيء
// ============================================================

class _CategoryItem extends StatelessWidget {
  final MarketCategoryWithTypes category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  String? _imageUrl() {
    final image = category.image;
    if (image == null || image.trim().isEmpty) return null;
    if (image.contains('C:/') ||
        image.contains('php') ||
        image.contains('tmp')) {
      return null;
    }
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    final cleanImage = image.startsWith('/') ? image.substring(1) : image;
    return '${MarketApi.serverUrl}/storage/$cleanImage';
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageUrl();

    return AnimatedScale(
      scale: isSelected ? 1.0 : .96,
      duration: const Duration(milliseconds: 200),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              splashColor: const Color(0xFF38BDF8).withOpacity(0.15),
              child: Container(
                width: 94,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isSelected ? null : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF38BDF8).withOpacity(0.6)
                        : Colors.white.withOpacity(0.09),
                    width: isSelected ? 1.4 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF38BDF8).withOpacity(0.3),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.black.withOpacity(0.18)
                            : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white.withOpacity(0.2)
                              : Colors.white.withOpacity(0.08),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: imageUrl == null
                          ? Icon(
                              Iconsax.element_4,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF38BDF8),
                              size: 22,
                            )
                          : Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Iconsax.element_4,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF38BDF8),
                                size: 22,
                              ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFFE2E8F0),
                        fontSize: 11.5,
                        fontWeight: isSelected
                            ? FontWeight.w900
                            : FontWeight.w700,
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
}

// ============================================================
// شاشات الحالة الزجاجية
// ============================================================

class _MarketLoadingState extends StatelessWidget {
  const _MarketLoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: const Padding(
              padding: EdgeInsets.all(22),
              child: CircularProgressIndicator(
                color: Color(0xFF38BDF8),
                strokeWidth: 2.4,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'نجهّز لك السوق المفتوح',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'لحظات وتظهر أقسام الحراج والمعروضات',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _MarketErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return _CenteredState(
      icon: Iconsax.wifi_square,
      title: 'تعذر تحميل السوق',
      subtitle: 'تحقق من اتصالك بالإنترنت ثم حاول مرة أخرى',
      actionLabel: 'إعادة المحاولة',
      onAction: onRetry,
      color: const Color(0xFFF43F5E),
    );
  }
}

class _MarketEmptyState extends StatelessWidget {
  final VoidCallback onRetry;

  const _MarketEmptyState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return _CenteredState(
      icon: Iconsax.shop,
      title: 'لا توجد فئات متاحة حالياً',
      subtitle: 'ستظهر الفئات الجديدة هنا فور إضافتها إلى السوق',
      actionLabel: 'تحديث السوق',
      onAction: onRetry,
      color: const Color(0xFF38BDF8),
    );
  }
}

class _CenteredState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;
  final Color color;

  const _CenteredState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: color.withOpacity(0.28)),
                    ),
                    child: Icon(icon, color: color, size: 36),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      height: 1.5,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: onAction,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: Text(
                      actionLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: const Color(0xFF080C14),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
