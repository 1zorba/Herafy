import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:chatApp/services/widgets/ipFun.dart';

class Getworkers extends StatefulWidget {
  const Getworkers({super.key});

  @override
  State<Getworkers> createState() => _GetworkersState();
}

class _GetworkersState extends State<Getworkers> {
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
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await http
          .get(
            Uri.parse("${_ip.ip}/api/getAllWorkers"),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('رمز الاستجابة من الخادم: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data is! List) {
        throw Exception('صيغة البيانات غير صحيحة');
      }

      if (!mounted) return;
      setState(() {
        workers = data;
        filteredWorkers = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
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
        final name = worker['name']?.toString().toLowerCase() ?? '';
        final profession = worker['profession']?.toString().toLowerCase() ?? '';
        final email = worker['email']?.toString().toLowerCase() ?? '';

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
        backgroundColor: const Color(0xFF080C14),
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: loading
                  ? const _Loading()
                  : error != null
                      ? _Error(message: error!, onRetry: getWorkers)
                      : RefreshIndicator(
                          color: const Color(0xFFA855F7),
                          backgroundColor: const Color(0xFF0F172A),
                          onRefresh: getWorkers,
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            slivers: [
                              _buildGlassAppBar(),
                              SliverToBoxAdapter(child: _buildHeader()),
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
                                sliver: filteredWorkers.isEmpty
                                    ? const SliverToBoxAdapter(child: _Empty())
                                    : SliverList(
                                        delegate: SliverChildBuilderDelegate(
                                          (context, index) {
                                            final worker = filteredWorkers[index];
                                            return _WorkerCard(
                                              worker: worker,
                                              index: index,
                                              onTap: () => _showDetails(worker),
                                            );
                                          },
                                          childCount: filteredWorkers.length,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // AppBar زجاجي فاخر
  // =============================================================

  Widget _buildGlassAppBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassButton(
              icon: Iconsax.arrow_right_3,
              onTap: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
            ),
            const Column(
              children: [
                Text(
                  'سجل العمال والحرفيين',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'إدارة الحرفيين ومقدمي الخدمات الميدانية',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ],
            ),
            _glassButton(
              icon: Iconsax.refresh_2,
              onTap: getWorkers,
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

  // =============================================================
  // رأس الصفحة وحقل البحث البلوري
  // =============================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFA855F7).withOpacity(0.16),
                      Colors.white.withOpacity(0.02),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFA855F7).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFA855F7).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFFA855F7).withOpacity(0.35),
                        ),
                      ),
                      child: const Icon(
                        Iconsax.user_cirlce_add,
                        color: Color(0xFFA855F7),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الكفاءات المهنية والحرفية',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${workers.length} عامل وفني مسجل في المنظومة حالياً',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // حقل البحث الزجاجي
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: searchWorkers,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم العامل، التخصص، أو البريد...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Iconsax.search_normal_1,
                      color: Color(0xFFA855F7),
                      size: 20,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();
                              searchWorkers('');
                            },
                            icon: const Icon(
                              Iconsax.close_circle,
                              color: Color(0xFF94A3B8),
                              size: 18,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // نافذة التفاصيل السفلية (Frosted Bottom Sheet)
  // =============================================================

  void _showDetails(Map<String, dynamic> worker) {
    final profile = worker['profile'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 30),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C1322).withOpacity(0.95),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Center(
                        child: _WorkerAvatar(
                          image: worker['image_url'],
                          size: 84,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        worker['name'] ?? 'بدون اسم',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFA855F7).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFA855F7).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            worker['profession'] ?? 'عامل مهني',
                            style: const TextStyle(
                              color: Color(0xFFA855F7),
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _InfoRow(
                        icon: Iconsax.sms,
                        title: 'البريد الإلكتروني',
                        value: worker['email'] ?? '-',
                      ),
                      _InfoRow(
                        icon: Iconsax.call,
                        title: 'رقم الهاتف',
                        value: '${worker['phone'] ?? '-'}',
                      ),
                      _InfoRow(
                        icon: Iconsax.location,
                        title: 'العنوان ومكان العمل',
                        value: worker['address'] ?? '-',
                      ),
                      _InfoRow(
                        icon: Iconsax.star_1,
                        title: 'التقييم العام',
                        value: profile?['Rating']?.toString() ?? '0',
                      ),
                      _InfoRow(
                        icon: Iconsax.briefcase,
                        title: 'سنوات الخبرة',
                        value: profile?['Experience'] ?? 'حديث',
                      ),
                      _InfoRow(
                        icon: Iconsax.award,
                        title: 'المهارات المكتسبة',
                        value: profile?['Skills'] ?? 'لا توجد بيانات مسجلة',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // =============================================================
  // خلفية التوهج البلوري المحيطي
  // =============================================================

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
                  color: const Color(0xFFA855F7).withOpacity(0.12),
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
                  color: const Color(0xFF38BDF8).withOpacity(0.08),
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

// =============================================================
// بطاقة العامل الزجاجية التفاعلية
// =============================================================

class _WorkerCard extends StatelessWidget {
  final dynamic worker;
  final int index;
  final VoidCallback onTap;

  const _WorkerCard({
    required this.worker,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final profile = worker['profile'];

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 260 + (index * 40)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(20),
                splashColor: const Color(0xFFA855F7).withOpacity(0.12),
                highlightColor: const Color(0xFFA855F7).withOpacity(0.06),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.09)),
                  ),
                  child: Row(
                    children: [
                      _WorkerAvatar(image: worker['image_url'], size: 54),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              worker['name'] ?? 'بدون اسم',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFA855F7).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFA855F7).withOpacity(0.25),
                                    ),
                                  ),
                                  child: Text(
                                    worker['profession'] ?? 'عامل',
                                    style: const TextStyle(
                                      color: Color(0xFFA855F7),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Iconsax.star_1,
                                  size: 13,
                                  color: Color(0xFFFBBF24),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  profile?['Rating']?.toString() ?? '0',
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: const Icon(
                          Iconsax.arrow_left_2,
                          size: 15,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// الصورة الرمزية للعامل (Avatar)
// =============================================================

class _WorkerAvatar extends StatelessWidget {
  final dynamic image;
  final double size;

  const _WorkerAvatar({required this.image, required this.size});

  @override
  Widget build(BuildContext context) {
    final imageUrl = image?.toString();

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFFA855F7),
            const Color(0xFF38BDF8).withOpacity(0.8),
          ],
        ),
      ),
      child: ClipOval(
        child: imageUrl == null || imageUrl.isEmpty
            ? Container(
                color: const Color(0xFF0F172A),
                child: Icon(
                  Iconsax.user,
                  color: const Color(0xFFA855F7),
                  size: size * 0.48,
                ),
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    color: const Color(0xFF0F172A),
                    child: Icon(
                      Iconsax.user,
                      color: const Color(0xFFA855F7),
                      size: size * 0.48,
                    ),
                  );
                },
              ),
      ),
    );
  }
}

// =============================================================
// صف بيانات التفاصيل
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
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFFA855F7)),
          const SizedBox(width: 10),
          Text(
            '$title: ',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// شاشة التحميل (Loading)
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
            strokeWidth: 2.2,
            color: Color(0xFFA855F7),
          ),
          SizedBox(height: 15),
          Text(
            'جاري تحديث واسترجاع العمال...',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF94A3B8),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// شاشة الخطأ (Error)
// =============================================================

class _Error extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _Error({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.09)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.danger,
                    size: 45,
                    color: Color(0xFFF43F5E),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'تعذر تحميل العمال',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: const Text('إعادة المحاولة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA855F7),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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

// =============================================================
// شاشة فارغة (Empty)
// =============================================================

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Icon(
                Iconsax.user_search,
                size: 48,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'لا يوجد عمال متطابقين',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'جرّب البحث باسم أو تخصص آخر',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}