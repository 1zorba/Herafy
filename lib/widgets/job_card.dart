// في ملف lib/widgets/job_card.dart

import 'package:animations/animations.dart';
import 'package:chatApp/screen/Home/getWorkers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/job_category.dart';

 
class JobCard extends StatelessWidget {
  final JobCategory jobCategory;

  const JobCard({Key? key, required this.jobCategory}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OpenContainer(
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: const Duration(milliseconds: 500),
      closedElevation: 4,
      openElevation: 10,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      closedBuilder: (context, openContainer) {
        return InkWell(
          onTap: openContainer,
          child: Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Image.asset(
                    jobCategory.imageUrl,
                    fit: BoxFit.cover,
                    // إضافة معالج أخطاء للصور
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    jobCategory.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
       openBuilder: (context, closeContainer) {
        return FutureBuilder<int?>(
          future: SharedPreferences.getInstance().then((prefs) => prefs.getInt('user_id')),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return const Scaffold(body: Center(child: Text('خطأ: لا يمكن تحديد المستخدم الحالي.')));
            }

            final currentUserId = snapshot.data!;
            return ProfessionUsersScreen(
              professionTitle: jobCategory.name,
              professionQuery: jobCategory.query,
              currentUserId: currentUserId,
            );
          },
        );
      },
    );
  }
}
