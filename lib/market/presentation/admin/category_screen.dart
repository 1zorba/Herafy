import 'dart:ui';
import 'package:chatApp/market/data/web/admin/market/categories_CURD.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_cubit.dart';
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_state.dart';
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/mark_type_cubit.dart';
import 'package:chatApp/market/data/repositories/market_category_repository.dart';
import 'package:chatApp/market/data/repositories/market_repository_type.dart';
import 'package:chatApp/market/data/web/admin/listing/Listing_CURD.dart';
import 'package:chatApp/market/data/web/admin/market/showListCategoreis.dart';
import 'package:chatApp/market/presentation/admin/add_category_screen.dart';
import 'package:chatApp/market/presentation/admin/type_screen.dart';
import 'package:chatApp/market/presentation/home/widget/categories/CategoryCard.dart';
import 'package:chatApp/market/presentation/home/widget/admin/EmptyView.dart';
import 'package:chatApp/market/presentation/home/widget/admin/ErrorView.dart';
import 'package:chatApp/market/presentation/home/widget/categories/deleteCategory.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MarketCubit(
        repository: MarketRepository(
          addCategoryWebService: AddCategoryWebService(),
          showListCategoriesWebService: ShowListCategoriesWebService(),
        ),
      )..getCategories(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  Future<void> _navigateToAddCategory(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCategoryScreen()),
    );

    if (context.mounted) {
      context.read<MarketCubit>().getCategories();
    }
  }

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
              child: BlocBuilder<MarketCubit, MarketState>(
                builder: (context, state) {
                  if (state is MarketLoading) {
                    return const LoadingView();
                  }

                  if (state is MarketError) {
                    return ErrorView(
                      message: state.message,
                      onRetry: () {
                        context.read<MarketCubit>().getCategories();
                      },
                    );
                  }

                  if (state is CategoriesLoaded) {
                    if (state.categories.isEmpty) {
                      return EmptyView(
                        onAdd: () => _navigateToAddCategory(context),
                        empty: 'لا توجد فئات بعد',
                        startAdd: 'ابدأ بإضافة أول فئة إلى سوق حرفي.',
                        addFirst: 'اضافة فئة',
                      );
                    }

                    final activeCount = state.categories
                        .where((c) => c.status == true)
                        .length;

                    return RefreshIndicator(
                      color: const Color(0xFF38BDF8),
                      backgroundColor: const Color(0xFF0F172A),
                      strokeWidth: 2.2,
                      onRefresh: () async {
                        await context.read<MarketCubit>().getCategories();
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        slivers: [
                          _buildGlassAppBar(context),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                              child: _buildGlassStatsBar(
                                context: context,
                                totalCount: state.categories.length,
                                activeCount: activeCount,
                                state: state,
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final category = state.categories[index];

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: CategoryCard(
                                      category: category,
                                      onDelete: () {
                                        deleteCategory(
                                          context,
                                          category.id,
                                          category.name,
                                        );
                                      },
                                    ),
                                  );
                                },
                                childCount: state.categories.length,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return EmptyView(
                    onAdd: () => _navigateToAddCategory(context),
                    empty: 'لا توجد فئات بعد',
                    startAdd: 'ابدأ بإضافة أول فئة إلى سوق حرفي.',
                    addFirst: 'اضافة فئة',
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // Glass AppBar
  // ==========================================================

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (Navigator.canPop(context))
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: _glassButton(
                      icon: Iconsax.arrow_right_3,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'فئات السوق',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'إدارة وتصنيف أقسام المنتجات والمحتوى',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
            _glassActionButton(
              icon: Iconsax.add,
              onTap: () => _navigateToAddCategory(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassButton({required IconData icon, required VoidCallback onTap}) {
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

  Widget _glassActionButton({required IconData icon, required VoidCallback onTap}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.white.withOpacity(0.15),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF38BDF8).withOpacity(0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: const Color(0xFF080C14), size: 20),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // بطاقة الإحصائيات السريعة والتحكم بأنواع السوق
  // ==========================================================

  Widget _buildGlassStatsBar({
    required BuildContext context,
    required int totalCount,
    required int activeCount,
    required CategoriesLoaded state,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.09)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                label: 'الإجمالي',
                value: '$totalCount',
                icon: Iconsax.category_2,
                color: const Color(0xFF38BDF8),
              ),
              Container(
                height: 28,
                width: 1,
                color: Colors.white.withOpacity(0.1),
              ),
              _buildStatItem(
                label: 'النشطة',
                value: '$activeCount',
                icon: Iconsax.tick_circle,
                color: const Color(0xFF34D399),
              ),
              Container(
                height: 28,
                width: 1,
                color: Colors.white.withOpacity(0.1),
              ),
              _buildTypesButton(context, state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTypesButton(BuildContext context, CategoriesLoaded state) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Material(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            final repository = MarketTypeRepository(
              typeWebService: ListingTypeWebService(),
            );

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider(
                  create: (_) => MarketTypeCubit(
                    repository: repository,
                  )..getTypes(),
                  child: MarketTypeAdminScreen(
                    categories: state.categories,
                  ),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.layer,
                  size: 15,
                  color: Color(0xFF38BDF8),
                ),
                SizedBox(width: 6),
                Text(
                  'الأنواع',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // خلفية التوهج المحيطية البلورية
  // ==========================================================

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

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        strokeWidth: 2.2,
        color: Color(0xFF38BDF8),
      ),
    );
  }
}