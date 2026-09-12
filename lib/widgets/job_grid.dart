
import 'package:flutter/material.dart';
import '../models/job_category.dart';
import 'job_card.dart';

class JobGrid extends StatelessWidget {
  final List<JobCategory> jobCategories;

  const JobGrid({
    Key? key,
    required this.jobCategories,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (jobCategories.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد مهن متاحة.',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        4,
        4,
        4,
        24,
      ),

      physics: const AlwaysScrollableScrollPhysics(),

      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,

        crossAxisSpacing: 14,
        mainAxisSpacing: 14,

        // البطاقة أصبحت أطول قليلاً
        childAspectRatio: 0.76,
      ),

      itemCount: jobCategories.length,

      itemBuilder: (context, index) {
        final jobCategory = jobCategories[index];

        return JobCard(
          jobCategory: jobCategory,
        );
      },
    );
  }
}
