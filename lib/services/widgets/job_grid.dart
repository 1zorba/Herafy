import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../models/job_category.dart';
import 'job_card.dart';

class JobGrid extends StatelessWidget {
  final List<JobCategory> jobCategories;

  const JobGrid({
    super.key,
    required this.jobCategories,
  });

  @override
  Widget build(BuildContext context) {
    if (jobCategories.isEmpty) {
      return const _EmptyJobsState();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1100
            ? 5
            : width >= 820
                ? 4
                : width >= 560
                    ? 3
                    : 2;

        const horizontalPadding = 18.0;
        const spacing = 14.0;
        final availableWidth = width - (horizontalPadding * 2);
        final cardWidth = (availableWidth - (spacing * (columns - 1))) / columns;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              horizontalPadding,
              12,
              horizontalPadding,
              32,
            ),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: _cardAspectRatio(cardWidth),
            ),
            itemCount: jobCategories.length,
            itemBuilder: (context, index) {
              final jobCategory = jobCategories[index];
              return KeyedSubtree(
                key: ValueKey(jobCategory.id),
                child: JobCard(jobCategory: jobCategory, index: index),
              );
            },
          ),
        );
      },
    );
  }

  double _cardAspectRatio(double cardWidth) {
    if (cardWidth < 145) return .68;
    if (cardWidth < 190) return .74;
    return .80;
  }
}

class _EmptyJobsState extends StatelessWidget {
  const _EmptyJobsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
              child: const Icon(
                Iconsax.briefcase,
                size: 34,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'لا توجد مهن متاحة حالياً',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'سيتم إضافة تخصصات ومهن جديدة للمنصة قريباً',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}