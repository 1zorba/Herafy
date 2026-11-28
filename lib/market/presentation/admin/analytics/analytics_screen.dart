import 'package:chatApp/market/Logic/cubit/admin/analytics/analytics_cubit.dart';
import 'package:chatApp/market/Logic/cubit/admin/analytics/analytics_state.dart';
import 'package:chatApp/market/constance/colors.dart';
import 'package:chatApp/market/data/models/analytics/analytics_model.dart';
import 'package:chatApp/market/data/repositories/admin/analytics/analytics_repository.dart';
import 'package:chatApp/market/data/web/admin/analytics/analytics_web_service.dart';
import 'package:chatApp/services/screen/Home/constance/colors.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnalyticsCubit(
        repository: AnalyticsRepository(webService: AnalyticsWebService()),
      )..getAnalytics(),
      child: const _AnalyticsView(),
    );
  }
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          title: Text(
            'إحصائيات حرفي',
            style: GoogleFonts.cairo(
              color: bgDark,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                final state = context.read<AnalyticsCubit>().state;
                final period = state is AnalyticsSuccess ? state.period : '30d';

                context.read<AnalyticsCubit>().getAnalytics(period: period);
              },
              icon: const Icon(
                Icons.refresh_rounded,
                color: MarketColors.primary,
              ),
            ),
          ],
        ),
        body: BlocBuilder<AnalyticsCubit, AnalyticsState>(
          builder: (context, state) {
            if (state is AnalyticsLoading || state is AnalyticsInitial) {
              return const Center(
                child: CircularProgressIndicator(color: MarketColors.primary),
              );
            }

            if (state is AnalyticsError) {
              return _ErrorView(
                message: state.message,
                onRetry: () {
                  context.read<AnalyticsCubit>().getAnalytics();
                },
              );
            }

            if (state is AnalyticsSuccess) {
              return _DashboardContent(
                data: state.analytics,
                period: state.period,
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ======================================================
// Dashboard Content
// ======================================================

class _DashboardContent extends StatelessWidget {
  final AnalyticsModel data;
  final String period;

  const _DashboardContent({required this.data, required this.period});

  @override
  Widget build(BuildContext context) {
    final overview = data.overview;

    final newListings = data.listingsGrowth.fold<int>(
      0,
      (sum, item) => sum + item.total,
    );

    return RefreshIndicator(
      color: MarketColors.primary,
      onRefresh: () {
        return context.read<AnalyticsCubit>().getAnalytics(period: period);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(),

          const SizedBox(height: 20),

          _PeriodSelector(selectedPeriod: period),

          const SizedBox(height: 24),

          const _SectionTitle(title: 'نظرة عامة'),

          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 12,
            childAspectRatio: 1.48,
            children: [
              _StatCard(
                title: 'إجمالي المستخدمين',
                value: overview.totalUsers,
                icon: Icons.people_alt_rounded,
                color: const Color(0xFF6366F1),
              ),
              _StatCard(
                title: 'إجمالي الإعلانات',
                value: overview.totalListings,
                icon: Icons.campaign_rounded,
                color: const Color(0xFF0EA5E9),
              ),
              _StatCard(
                title: 'الإعلانات النشطة',
                value: overview.activeListings,
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF10B981),
              ),
              _StatCard(
                title: 'إجمالي الطلبات',
                value: overview.totalRequests,
                icon: Icons.shopping_bag_rounded,
                color: const Color(0xFFF59E0B),
              ),
              _StatCard(
                title: 'المشاهدات',
                value: overview.totalViews,
                icon: Icons.visibility_rounded,
                color: const Color(0xFF8B5CF6),
              ),
              _StatCard(
                title: 'المفضلة',
                value: overview.totalFavorites,
                icon: Icons.favorite_rounded,
                color: const Color(0xFFEF4444),
              ),
              _StatCard(
                title: 'التعليقات',
                value: overview.totalComments,
                icon: Icons.comment_rounded,
                color: const Color(0xFF14B8A6),
              ),
              _StatCard(
                title: 'المستخدمون الجدد',
                value: overview.newUsers,
                icon: Icons.person_add_alt_1_rounded,
                color: const Color(0xFFEC4899),
              ),
            ],
          ),

          const SizedBox(height: 25),

          const _SectionTitle(title: 'النشاط خلال الفترة'),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _ActivityCard(
                  title: 'الإعلانات الجديدة',
                  value: newListings,
                  icon: Icons.add_business_rounded,
                  color: const Color(0xFF0EA5E9),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActivityCard(
                  title: 'الطلبات الجديدة',
                  value: overview.newRequests,
                  icon: Icons.add_shopping_cart_rounded,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          const _SectionTitle(title: 'نمو المستخدمين'),

          const SizedBox(height: 12),

          _GrowthCard(
            title: 'المستخدمون الجدد',
            points: data.usersGrowth,
            color: const Color(0xFF6366F1),
          ),

          const SizedBox(height: 18),

          const _SectionTitle(title: 'نمو الإعلانات'),

          const SizedBox(height: 12),

          _GrowthCard(
            title: 'الإعلانات الجديدة',
            points: data.listingsGrowth,
            color: const Color(0xFF0EA5E9),
          ),

          const SizedBox(height: 25),

          const _SectionTitle(title: 'توزيع المستخدمين'),

          const SizedBox(height: 12),

          _DistributionCard(
            title: 'المستخدمون حسب نوع الحساب',
            items: data.usersDistribution,
          ),

          const SizedBox(height: 18),

          const _SectionTitle(title: 'حالة الإعلانات'),

          const SizedBox(height: 12),

          _DistributionCard(
            title: 'الإعلانات حسب الحالة',
            items: data.listingsDistribution,
          ),

          const SizedBox(height: 18),

          const _SectionTitle(title: 'حالة الطلبات'),

          const SizedBox(height: 12),

          _DistributionCard(
            title: 'الطلبات حسب الحالة',
            items: data.requestsDistribution,
          ),

          const SizedBox(height: 25),

          const _SectionTitle(title: 'التصنيفات الأكثر نشاطاً'),

          const SizedBox(height: 12),

          _CategoriesCard(categories: data.topCategories),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

// ======================================================
// Header
// ======================================================

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحباً بك في لوحة التحليلات',
                  style: GoogleFonts.cairo(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'راقب أداء تطبيق حرفي ونشاط المستخدمين والإعلانات.',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.analytics_rounded, color: Colors.white, size: 42),
        ],
      ),
    );
  }
}

// ======================================================
// Period Selector
// ======================================================

class _PeriodSelector extends StatelessWidget {
  final String selectedPeriod;

  const _PeriodSelector({required this.selectedPeriod});

  @override
  Widget build(BuildContext context) {
    final periods = [
      ('7d', '7 أيام'),
      ('30d', '30 يوماً'),
      ('6m', '6 أشهر'),
      ('1y', 'سنة'),
    ];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: periods.map((item) {
          final selected = item.$1 == selectedPeriod;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!selected) {
                  context.read<AnalyticsCubit>().getAnalytics(period: item.$1);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF6366F1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.$2,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ======================================================
// Section Title
// ======================================================

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.cairo(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF1E293B),
      ),
    );
  }
}

// ======================================================
// Statistics Card
// ======================================================

class _StatCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Text(
            _number(value),
            style: GoogleFonts.cairo(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              fontSize: 10,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// Activity Card
// ======================================================

class _ActivityCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  final Color color;

  const _ActivityCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _number(value),
                  style: GoogleFonts.cairo(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// Growth Chart Card
// ======================================================

class _GrowthCard extends StatelessWidget {
  final String title;
  final List<AnalyticsGrowth> points;
  final Color color;

  const _GrowthCard({
    required this.title,
    required this.points,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          if (points.isEmpty)
            const SizedBox(
              height: 170,
              child: Center(child: Text('لا توجد بيانات')),
            )
          else
            SizedBox(
              height: 190,
              width: double.infinity,
              child: CustomPaint(
                painter: _LineChartPainter(
                  points: points,
                  color: color,
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ======================================================
// Custom Line Chart Painter
// ======================================================

class _LineChartPainter extends CustomPainter {
  final List<AnalyticsGrowth> points;
  final Color color;
  final TextDirection textDirection;

  _LineChartPainter({
    required this.points,
    required this.color,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftSpace = 35.0;
    const rightSpace = 10.0;
    const topSpace = 12.0;
    const bottomSpace = 35.0;

    final chartWidth = size.width - leftSpace - rightSpace;
    final chartHeight = size.height - topSpace - bottomSpace;

    final maxValue = points.fold<int>(
      0,
      (max, point) => math.max(max, point.total),
    );

    final maxY = maxValue == 0 ? 5.0 : maxValue * 1.25;

    final gridPaint = Paint()
      ..color = const Color(0xFFECEEF4)
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withOpacity(0.22), color.withOpacity(0.01)],
          ).createShader(
            Rect.fromLTWH(leftSpace, topSpace, chartWidth, chartHeight),
          );

    final textStyle = const TextStyle(color: Color(0xFF94A3B8), fontSize: 9);

    // رسم خطوط الشبكة والأرقام
    for (int i = 0; i <= 4; i++) {
      final y = topSpace + chartHeight * i / 4;

      canvas.drawLine(
        Offset(leftSpace, y),
        Offset(size.width - rightSpace, y),
        gridPaint,
      );

      final value = (maxY * (4 - i) / 4).round();

      _drawText(
        canvas,
        value.toString(),
        Offset(0, y - 6),
        textStyle,
        width: leftSpace - 5,
        direction: textDirection,
      );
    }

    final spots = <Offset>[];

    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? leftSpace + chartWidth / 2
          : leftSpace + chartWidth * i / (points.length - 1);

      final y = topSpace + chartHeight - (points[i].total / maxY) * chartHeight;

      spots.add(Offset(x, y));
    }

    // رسم المساحة أسفل الخط
    if (spots.length > 1) {
      final fillPath = Path()..moveTo(spots.first.dx, topSpace + chartHeight);

      for (int i = 0; i < spots.length; i++) {
        fillPath.lineTo(spots[i].dx, spots[i].dy);
      }

      fillPath
        ..lineTo(spots.last.dx, topSpace + chartHeight)
        ..close();

      canvas.drawPath(fillPath, fillPaint);
    }

    // رسم الخط
    if (spots.length > 1) {
      final linePath = Path()..moveTo(spots.first.dx, spots.first.dy);

      for (int i = 1; i < spots.length; i++) {
        linePath.lineTo(spots[i].dx, spots[i].dy);
      }

      canvas.drawPath(linePath, linePaint);
    }

    // رسم النقاط
    final dotPaint = Paint()..color = color;
    final whitePaint = Paint()..color = Colors.white;

    for (final spot in spots) {
      canvas.drawCircle(spot, 4.5, dotPaint);
      canvas.drawCircle(spot, 2, whitePaint);
    }

    // تسميات المحور الأفقي
    final labelCount = math.min(points.length, 5);
    final indexes = <int>{};

    if (labelCount == 1) {
      indexes.add(0);
    } else {
      for (int i = 0; i < labelCount; i++) {
        indexes.add((i * (points.length - 1) / (labelCount - 1)).round());
      }
    }

    for (final index in indexes) {
      _drawText(
        canvas,
        points[index].label,
        Offset(spots[index].dx - 23, size.height - 22),
        textStyle,
        width: 46,
        direction: textDirection,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style, {
    required double width,
    required TextDirection direction,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      maxLines: 1,
      ellipsis: '…',
      textAlign: TextAlign.center,
    )..layout(maxWidth: width);

    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.color != color ||
        oldDelegate.textDirection != textDirection;
  }
}

// ======================================================
// Distribution Card
// ======================================================

class _DistributionCard extends StatelessWidget {
  final String title;
  final List<AnalyticsItem> items;

  const _DistributionCard({required this.title, required this.items});

  static const colors = [
    Color(0xFF6366F1),
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
  ];

  @override
  Widget build(BuildContext context) {
    final total = items.fold<int>(0, (sum, item) => sum + item.count);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 15),
          if (items.isEmpty || total == 0)
            const SizedBox(
              height: 120,
              child: Center(child: Text('لا توجد بيانات')),
            )
          else ...[
            SizedBox(
              height: 170,
              width: double.infinity,
              child: CustomPaint(
                painter: _PieChartPainter(
                  values: items.map((e) => e.count).toList(),
                  colors: colors,
                ),
              ),
            ),
            const SizedBox(height: 15),
            ...List.generate(items.length, (index) {
              final item = items[index];
              final percentage = item.count / total * 100;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        _translate(item.name),
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                    Text(
                      '${_number(item.count)}  (${percentage.toStringAsFixed(1)}%)',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

// ======================================================
// Custom Pie Chart Painter
// ======================================================

class _PieChartPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;

  _PieChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final total = values.fold<int>(0, (sum, value) => sum + value);

    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2) - 8;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 25
      ..strokeCap = StrokeCap.butt;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * 2 * math.pi;

      paint.color = colors[i % colors.length];

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }

    final centerStyle = const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.bold,
      color: Color(0xFF64748B),
    );

    final textPainter = TextPainter(
      text: TextSpan(text: _number(total), style: centerStyle),
      textDirection: TextDirection.rtl,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}

// ======================================================
// Top Categories
// ======================================================

class _CategoriesCard extends StatelessWidget {
  final List<AnalyticsCategory> categories;

  const _CategoriesCard({required this.categories});

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: Text('لا توجد تصنيفات')),
      );
    }

    final maxValue = categories.fold<int>(
      0,
      (max, item) => math.max(max, item.listingsCount),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: categories.map((category) {
          final progress = maxValue == 0
              ? 0.0
              : category.listingsCount / maxValue;

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.name,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    Text(
                      '${category.listingsCount} إعلان',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFF1F2F6),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF6366F1)),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ======================================================
// Error View
// ======================================================

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 55,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 15),
            Text(
              'تعذر تحميل الإحصائيات',
              style: GoogleFonts.cairo(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// Helpers
// ======================================================

String _number(int value) {
  return value.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]},',
  );
}

String _translate(String value) {
  const translations = {
    'admin': 'مدير',
    'worker': 'عامل',
    'teacher': 'معلم',
    'employee': 'موظف',
    'active': 'نشط',
    'pending': 'قيد الانتظار',
    'approved': 'مقبول',
    'rejected': 'مرفوض',
    'completed': 'مكتمل',
    'cancelled': 'ملغي',
    'inactive': 'غير نشط',
    'available': 'متاح',
    'sold': 'تم البيع',
  };

  return translations[value.toLowerCase()] ?? value;
}
