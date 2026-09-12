import 'package:chatApp/screen/Auth/apis.dart';
import 'package:chatApp/screen/Auth/clients/profileDetils.dart';
import 'package:chatApp/screen/Home/constance/colors.dart';
import 'package:chatApp/screen/Home/widgets/Is_snapshot_connectionState_In_professtion.dart';
import 'package:chatApp/screen/Home/widgets/buildEmptyOrErrorState.dart';
import 'package:flutter/material.dart';

class ProfessionUsersScreen extends StatefulWidget {
  final int categoryId;
  final String professionTitle;
  final int currentUserId;

  const ProfessionUsersScreen({
    super.key,
    required this.categoryId,
    required this.professionTitle,
    required this.currentUserId,
  });

  @override
  State<ProfessionUsersScreen> createState() =>
      _ProfessionUsersScreenState();
}

class _ProfessionUsersScreenState
    extends State<ProfessionUsersScreen> {
  late Future<List<dynamic>> _usersFuture;

  final Color primaryColor =
      const Color(0xFF6366F1);

  final Color backgroundColor =
      const Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();

    _usersFuture =
        apiUser().getUsersByCategory(
      widget.categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: Text(
          widget.professionTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () =>
              Navigator.pop(context),
        ),

        shape:
            const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
      ),

      body:
          FutureBuilder<List<dynamic>>(
        future: _usersFuture,

        builder:
            (context, snapshot) {
          // ==================================================
          // Loading
          // ==================================================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return Center(
              child: 
             Is_snapshot_connectionState(),
            );
          };

       // ==================================================
          // Error
          // ==================================================

          if (snapshot.hasError) {
            return buildEmptyOrErrorState(
              icon:
                  Icons.error_outline_rounded,
              iconColor:
                  const Color(0xFFEF4444),
              title:
                  'حدث خطأ في التحميل',
              message:
                  '${snapshot.error}',
            );
          }

          // ==================================================
          // No data
          // ==================================================

          if (!snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return buildEmptyOrErrorState(
              icon:
                  Icons.person_search_rounded,
              iconColor:
                  primaryColor,
              title:
                  'لا يوجد نتائج',
              message:
                  'لا يوجد ${widget.professionTitle} متاحون حاليًا.',
            );
          }

          // ==================================================
          // إزالة المستخدم الحالي
          // ==================================================

          final users =
              snapshot.data!
                  .where(
                    (user) =>
                        user['id'] !=
                        widget.currentUserId,
                  )
                  .toList();

          // ==================================================
          // لا يوجد مستخدمون آخرون
          // ==================================================

          if (users.isEmpty) {
            return buildEmptyOrErrorState(
              icon:
                  Icons.group_off_rounded,
              iconColor:
                  Colors.amber[700]!,
              title:
                  'لا يوجد مستخدمون آخرون',
              message:
                  'لا يوجد ${widget.professionTitle} آخرون متاحون حاليًا.',
            );
          }

          // ==================================================
          // عرض المستخدمين
          // ==================================================

          return ListView.builder(
            physics:
                const BouncingScrollPhysics(),

            padding:
                const EdgeInsets.symmetric(
              vertical: 16,
            ),

            itemCount: users.length,

            itemBuilder:
                (context, index) {
              final user =
                  users[index];

              final String? imageUrl =
                  user['image_url'];

              final String? address =
                  user['address'];

              final profileData =
                  user['profile'];

              final String skills =
                  profileData?['Skills'] ??
                      'لا توجد مهارات محددة';

              final String experience =
                  profileData?['Experience'] ??
                      '';

              return
               Container(
                margin:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

                decoration:
                    BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                  border: Border.all(
                    color:
                        const Color(
                      0xFFE2E8F0,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          const Color(
                        0xFF0F172A,
                      ).withOpacity(0.04),
                      blurRadius: 16,
                      offset:
                          const Offset(0, 6),
                    ),
                  ],
                ),

                child: Material(
                  color:
                      Colors.transparent,
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),

                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),

                    onTap: () {
                      final userId =
                          user['id'];

                      if (userId != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    WorkerProfileScreen(
                              workerId:
                                  userId,
                            ),
                          ),
                        );
                      }
                    },

                    child: Padding(
                      padding:
                          const EdgeInsets.all(
                        16,
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          // ===================================
                          // الصورة + البيانات الأساسية
                          // ===================================

                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .center,

                            children: [
                              Container(
                                width: 56,
                                height: 56,

                                decoration:
                                    BoxDecoration(
                                  shape:
                                      BoxShape.circle,
                                  border:
                                      Border.all(
                                    color:
                                        primaryColor
                                            .withOpacity(
                                      0.2,
                                    ),
                                    width: 2,
                                  ),
                                ),

                                child:
                                    ClipOval(
                                  child:
                                      imageUrl !=
                                                  null &&
                                              imageUrl
                                                  .isNotEmpty
                                          ? Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context,
                                                      error,
                                                      stackTrace) {
                                                return Container(
                                                  color:
                                                      Colors.grey[100],
                                                  child:
                                                      Icon(
                                                    Icons.person,
                                                    color:
                                                        Colors.grey[400],
                                                    size:
                                                        30,
                                                  ),
                                                );
                                              },
                                            )
                                          : Container(
                                              color:
                                                  primaryColor.withOpacity(
                                                0.1,
                                              ),
                                              child:
                                                  Icon(
                                                Icons
                                                    .person_rounded,
                                                color:
                                                    primaryColor,
                                                size:
                                                    30,
                                              ),
                                            ),
                                ),
                              ),

                              const SizedBox(
                                width: 14,
                              ),

                              Expanded(
                                child:
                                    Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [
                                    Text(
                                      user['name'] ??
                                          'اسم غير معروف',

                                      style:
                                          const TextStyle(
                                        fontSize:
                                            16,
                                        fontWeight:
                                            FontWeight.bold,
                                        color:
                                            Color(
                                          0xFF0F172A,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 4,
                                    ),

                                    Container(
                                      padding:
                                          const EdgeInsets
                                              .symmetric(
                                        horizontal:
                                            10,
                                        vertical:
                                            3,
                                      ),

                                      decoration:
                                          BoxDecoration(
                                        color:
                                            primaryColor
                                                .withOpacity(
                                          0.08,
                                        ),
                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          8,
                                        ),
                                      ),

                                      child:
                                          Text(
                                        user['profession'] ??
                                            'مهنة غير محددة',

                                        style:
                                            TextStyle(
                                          color:
                                              primaryColor,
                                          fontSize:
                                              12,
                                          fontWeight:
                                              FontWeight
                                                  .w600,
                                        ),
                                      ),
                                    ),

                                    if (address !=
                                            null &&
                                        address
                                            .isNotEmpty) ...[
                                      const SizedBox(
                                        height: 6,
                                      ),

                                      Row(
                                        children: [
                                          Icon(
                                            Icons
                                                .location_on_rounded,
                                            size:
                                                14,
                                            color:
                                                Colors.grey[500],
                                          ),

                                          const SizedBox(
                                            width: 4,
                                          ),

                                          Expanded(
                                            child:
                                                Text(
                                              address,

                                              style:
                                                  TextStyle(
                                                color:
                                                    Colors.grey[600],
                                                fontSize:
                                                    12,
                                              ),

                                              overflow:
                                                  TextOverflow
                                                      .ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              Container(
                                width: 32,
                                height: 32,

                                decoration:
                                    const BoxDecoration(
                                  color:
                                      Color(
                                    0xFFF1F5F9,
                                  ),
                                  shape:
                                      BoxShape.circle,
                                ),

                                child:
                                    const Icon(
                                  Icons
                                      .arrow_forward_ios_rounded,
                                  size: 14,
                                  color:
                                      Color(
                                    0xFF64748B,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const Padding(
                            padding:
                                EdgeInsets
                                    .symmetric(
                              vertical: 12,
                            ),

                            child: Divider(
                              height: 1,
                              color:
                                  Color(
                                0xFFF1F5F9,
                              ),
                            ),
                          ),

                          // ===================================
                          // المهارات
                          // ===================================

                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              Icon(
                                Icons
                                    .stars_rounded,
                                size: 16,
                                color:
                                    Colors.amber[
                                        700],
                              ),

                              const SizedBox(
                                width: 6,
                              ),

                              Text(
                                'أبرز المهارات: ',

                                style:
                                    TextStyle(
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  fontSize:
                                      13,
                                  color:
                                      Colors.grey[
                                          800],
                                ),
                              ),

                              Expanded(
                                child:
                                    Text(
                                  skills,

                                  maxLines:
                                      2,

                                  overflow:
                                      TextOverflow
                                          .ellipsis,

                                  style:
                                      TextStyle(
                                    color:
                                        Colors.grey[
                                            600],
                                    fontSize:
                                        13,
                                    height:
                                        1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // ===================================
                          // الخبرة
                          // ===================================

                          if (experience
                              .isNotEmpty) ...[
                            const SizedBox(
                              height: 8,
                            ),

                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [
                                Icon(
                                  Icons
                                      .work_history_rounded,
                                  size: 16,
                                  color:
                                      primaryColor,
                                ),

                                const SizedBox(
                                  width: 6,
                                ),

                                Expanded(
                                  child:
                                      Text(
                                    experience,

                                    maxLines:
                                        2,

                                    overflow:
                                        TextOverflow
                                            .ellipsis,

                                    style:
                                        TextStyle(
                                      color:
                                          Colors.grey[
                                              600],
                                      fontSize:
                                          13,
                                      height:
                                          1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

 
}
