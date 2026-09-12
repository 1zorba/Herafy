import 'package:animations/animations.dart';
import 'package:chatApp/screen/Home/ProfessionUsersScreen.dart';
 import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/job_category.dart';
class JobCard extends StatelessWidget {
  final JobCategory jobCategory;

  const JobCard({
    super.key,
    required this.jobCategory,
  });

  Future<int?> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt('user_id');
  }

  @override
  Widget build(BuildContext context) {
    return OpenContainer(
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: const Duration(milliseconds: 500),

      closedElevation: 0,
      openElevation: 0,

      closedColor: Colors.transparent,
      openColor: const Color(0xFFF8FAFC),

      closedBuilder: (context, action) {
        return _buildCard(
          context,
          action,
        );
      },

      openBuilder: (context, action) {
        return FutureBuilder<int?>(
          future: _getCurrentUserId(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final currentUserId = snapshot.data;

            if (currentUserId == null) {
              return const Scaffold(
                body: Center(
                  child: Text(
                    'تعذر تحديد المستخدم الحالي',
                  ),
                ),
              );
            }

            return ProfessionUsersScreen(
              categoryId: jobCategory.id,
              professionTitle: jobCategory.name,
              currentUserId: currentUserId,
            );
          },
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    VoidCallback action,
  ) {
    return GestureDetector(
      onTap: action,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A)
                  .withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: jobCategory.imageUrl.isNotEmpty
                    ? Image.network(
                        jobCategory.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return Container(
                            color:
                                const Color(0xFFF1F5F9),
                            child: const Icon(
                              Icons.work_outline_rounded,
                              size: 50,
                              color:
                                  Color(0xFF6366F1),
                            ),
                          );
                        },
                      )
                    : Container(
                        color:
                            const Color(0xFFF1F5F9),
                        child: const Icon(
                          Icons.work_outline_rounded,
                          size: 50,
                          color: Color(0xFF6366F1),
                        ),
                      ),
              ),

              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      jobCategory.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: const [
                        Text(
                          'عرض المستخدمين',
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                Color(0xFF6366F1),
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons
                              .arrow_forward_ios_rounded,
                          size: 11,
                          color:
                              Color(0xFF6366F1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}