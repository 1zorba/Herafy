import 'dart:convert';

import 'package:chatApp/widgets/ipFun.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Getworkers extends StatefulWidget {
  const Getworkers({super.key});

  @override
  State<Getworkers> createState() => _GetworkersState();
}

class _GetworkersState extends State<Getworkers> {
  static const primary = Color(0xFF6366F1);
  static const secondary = Color(0xFF4F46E5);
  static const background = Color(0xFFF7F7FC);

  final ipClass _ip = ipClass();

  List<dynamic> workers = [];
  List<dynamic> filteredWorkers = [];

  bool loading = true;
  String? error;

  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    getWorkers();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> getWorkers() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await http.get(
        Uri.parse("${_ip.ip}/api/getAllWorkers"),
        headers: {
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data is! List) {
        throw Exception('صيغة البيانات غير صحيحة');
      }

      setState(() {
        workers = data;
        filteredWorkers = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  void searchWorkers(String value) {
    final query = value.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredWorkers = workers;
        return;
      }

      filteredWorkers = workers.where((worker) {
        final name =
            worker['name']?.toString().toLowerCase() ?? '';

        final profession =
            worker['profession']?.toString().toLowerCase() ?? '';

        final email =
            worker['email']?.toString().toLowerCase() ?? '';

        return name.contains(query) ||
            profession.contains(query) ||
            email.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: background,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'العمال',
            style: TextStyle(
              color: Color(0xFF18181B),
              fontWeight: FontWeight.w900,
            ),
          ),
          actions: [
            IconButton(
              onPressed: getWorkers,
              icon: const Icon(
                Icons.refresh_rounded,
                color: primary,
              ),
            ),
          ],
        ),
        body: loading
            ? const _Loading()
            : error != null
                ? _Error(
                    message: error!,
                    onRetry: getWorkers,
                  )
                : RefreshIndicator(
                    color: primary,
                    onRefresh: getWorkers,
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _buildHeader(),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            10,
                            16,
                            30,
                          ),
                          sliver: filteredWorkers.isEmpty
                              ? const SliverToBoxAdapter(
                                  child: _Empty(),
                                )
                              : SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final worker =
                                          filteredWorkers[index];

                                      return _WorkerCard(
                                        worker: worker,
                                        onTap: () {
                                          _showDetails(worker);
                                        },
                                      );
                                    },
                                    childCount:
                                        filteredWorkers.length,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  secondary,
                  primary,
                ],
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(.22),
                  blurRadius: 25,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.engineering_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إدارة العمال',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${workers.length} عامل مسجل في النظام',
                        style: TextStyle(
                          color: Colors.white.withOpacity(.75),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: searchController,
            onChanged: searchWorkers,
            decoration: InputDecoration(
              hintText: 'ابحث عن عامل أو مهنة...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: primary,
              ),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        searchWorkers('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetails(Map<String, dynamic> worker) {
    final profile = worker['profile'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(30),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Center(
                    child: _WorkerAvatar(
                      image: worker['image_url'],
                      size: 90,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    worker['name'] ?? 'بدون اسم',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    worker['profession'] ?? 'غير محدد',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 22),

                  _InfoRow(
                    icon: Icons.email_outlined,
                    title: 'البريد',
                    value: worker['email'] ?? '-',
                  ),

                  _InfoRow(
                    icon: Icons.phone_outlined,
                    title: 'الهاتف',
                    value: '${worker['phone'] ?? '-'}',
                  ),

                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    title: 'العنوان',
                    value: worker['address'] ?? '-',
                  ),

                  _InfoRow(
                    icon: Icons.star_outline_rounded,
                    title: 'التقييم',
                    value: profile?['Rating']?.toString() ?? '0',
                  ),

                  _InfoRow(
                    icon: Icons.work_outline_rounded,
                    title: 'الخبرة',
                    value: profile?['Experience'] ?? 'لا توجد',
                  ),

                  _InfoRow(
                    icon: Icons.auto_awesome_outlined,
                    title: 'المهارات',
                    value: profile?['Skills'] ?? 'لا توجد',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// =============================================================
// WORKER CARD
// =============================================================

class _WorkerCard extends StatelessWidget {
  final dynamic worker;
  final VoidCallback onTap;

  const _WorkerCard({
    required this.worker,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final profile = worker['profile'];

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE8E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.035),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                _WorkerAvatar(
                  image: worker['image_url'],
                  size: 64,
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        worker['name'] ?? 'بدون اسم',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF18181B),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF6366F1)
                                  .withOpacity(.09),
                          borderRadius:
                              BorderRadius.circular(8),
                        ),
                        child: Text(
                          worker['profession'] ??
                              'مهنة غير محددة',
                          style: const TextStyle(
                            color: Color(0xFF4F46E5),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            profile?['Rating']?.toString() ??
                                '0',
                            style: const TextStyle(
                              color: Color(0xFF71717A),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 15,
                    color: Color(0xFF6366F1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// AVATAR
// =============================================================

class _WorkerAvatar extends StatelessWidget {
  final dynamic image;
  final double size;

  const _WorkerAvatar({
    required this.image,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = image?.toString();

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6366F1),
            Color(0xFF4F46E5),
          ],
        ),
      ),
      child: ClipOval(
        child: imageUrl == null || imageUrl.isEmpty
            ? Container(
                color: const Color(0xFFF4F4F5),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF6366F1),
                ),
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    color: const Color(0xFFF4F4F5),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Color(0xFF6366F1),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

// =============================================================
// INFO ROW
// =============================================================

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8FB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: const Color(0xFF6366F1),
          ),
          const SizedBox(width: 10),
          Text(
            '$title: ',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF71717A),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// LOADING
// =============================================================

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: Color(0xFF6366F1),
          ),
          SizedBox(height: 15),
          Text(
            'جاري تحميل العمال...',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF71717A),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// ERROR
// =============================================================

class _Error extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _Error({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 55,
              color: Color(0xFFEF4444),
            ),
            const SizedBox(height: 15),
            const Text(
              'تعذر تحميل العمال',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF71717A),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// EMPTY
// =============================================================

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 100),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: 60,
              color: Color(0xFF6366F1),
            ),
            SizedBox(height: 15),
            Text(
              'لا يوجد عمال',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}