 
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
      return const Center(child: Text('لا توجد مهن متاحة.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: jobCategories.length,
      itemBuilder: (context, index) {
        final jobCategory = jobCategories[index];

         // فقط قم بإرجاع JobCard، وهو سيتولى الباقي.
        return JobCard(jobCategory: jobCategory);
      },
    );
  }
}
