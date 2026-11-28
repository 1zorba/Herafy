import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:chatApp/services/screen/Home/chat_screen.dart';
import 'package:chatApp/services/widgets/ipFun.dart';

class ProfieDetails extends StatefulWidget {
  final int workerId;
  const ProfieDetails({super.key, required this.workerId});
  @override
  State<ProfieDetails> createState() => _ProfieDetailsState();
}

class _ProfieDetailsState extends State<ProfieDetails> {
  final String ip = ipClass().ip;
  Map<String, dynamic>? _workerData;
  bool _isLoading = true, _isSending = false;
  String _err = '';
  int _tab = 0;

  static const Color bg = Color(0xFF06090F),
      cyan = Color(0xFF38BDF8),
      emerald = Color(0xFF10B981),
      purple = Color(0xFFA855F7),
      amber = Color(0xFFFBBF24),
      errColor = Color(0xFFF43F5E),
      muted = Color(0xFF94A3B8);

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final token = (await SharedPreferences.getInstance()).getString('token');
    if (token == null) {
      if (mounted)
        setState(() {
          _isLoading = false;
          _err = 'انتهت الجلسة، يرجى تسجيل الدخول.';
        });
      return;
    }
    try {
      final res = await http.get(
        Uri.parse('$ip/api/user/${widget.workerId}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        res.statusCode == 200
            ? _workerData = json.decode(res.body)
            : _err = 'فشل جلب البيانات (${res.statusCode})';
      });
    } catch (e) {
      if (mounted)
        setState(() {
          _isLoading = false;
          _err = 'خطأ في الاتصال: $e';
        });
    }
  }

  Future<void> _sendJobRequest() async {
    HapticFeedback.mediumImpact();
    setState(() => _isSending = true);
    final token = (await SharedPreferences.getInstance()).getString('token');
    if (token == null) {
      _dialog('خطأ', 'يرجى تسجيل الدخول مجدداً.', DialogType.error);
      setState(() => _isSending = false);
      return;
    }
    try {
      final res = await http.post(
        Uri.parse('$ip/api/job-request/${widget.workerId}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (!mounted) return;
      if (res.statusCode == 201) {
        _dialog(
          'تم الإرسال',
          'تم إرسال طلب التوظيف بنجاح.',
          DialogType.success,
        );
      } else {
        String msg = 'تعذر الإرسال حالياً.';
        try {
          msg = json.decode(res.body)['message'] ?? msg;
        } catch (_) {}
        _dialog('تنبيه', msg, DialogType.warning);
      }
    } catch (e) {
      if (mounted) _dialog('خطأ', 'فشل الوصول للخادم: $e', DialogType.error);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _dialog(String title, String desc, DialogType type) {
    if (!mounted) return;
    AwesomeDialog(
      context: context,
      dialogType: type,
      animType: AnimType.scale,
      title: title,
      desc: desc,
      btnOkOnPress: () {},
      btnOkColor: type == DialogType.success ? emerald : cyan,
    ).show();
  }

  bool _isCoord(double? a, double? b) =>
      a != null &&
      b != null &&
      a != 0 &&
      b != 0 &&
      a.abs() <= 90 &&
      b.abs() <= 180;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        body: Stack(
          children: [
            _ambientGlow(),
            if (_isLoading)
              _loadingView()
            else if (_err.isNotEmpty)
              _errorView()
            else if (_workerData != null)
              _mainContent()
            else
              const Center(
                child: Text('لا توجد بيانات.', style: TextStyle(color: muted)),
              ),
          ],
        ),
        bottomNavigationBar: (!_isLoading && _workerData != null)
            ? _bottomDock()
            : null,
      ),
    );
  }

  Widget _mainContent() {
    final img = _workerData!['image_url'],
        name = _workerData!['name'] ?? 'مهني معتمد',
        prof = _workerData!['profession'] ?? 'متخصص خدمات',
        addr = _workerData!['address'],
        phone = _workerData!['phone']?.toString();
    final lat = double.tryParse(_workerData!['latitude']?.toString() ?? ''),
        lng = double.tryParse(_workerData!['longitude']?.toString() ?? '');
    final p = _workerData!['profile'] as Map<String, dynamic>?;
    final skills =
        p?['Skills'] ?? _workerData!['skills'] ?? 'لم تذكر مهارات محددة.';
    final exp =
        p?['Experience'] ?? _workerData!['experience'] ?? 'خبرة ميدانية موثقة.';
    final rating =
        (p?['Rating'] as num?)?.toDouble() ??
        double.tryParse(_workerData!['rating']?.toString() ?? '') ??
        5.0;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _sliverHero(img, name, prof),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
            child: Column(
              children: [
                _metrics(rating, phone, addr),
                const SizedBox(height: 18),
                _tabs(),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: 250.ms,
                  child: _tab == 0
                      ? _tabSection(
                          const ValueKey(0),
                          'المهارات والقدرات',
                          Iconsax.lamp_on,
                          amber,
                          skills,
                        )
                      : _tab == 1
                      ? _tabSection(
                          const ValueKey(1),
                          'الخبرة الميدانية',
                          Iconsax.briefcase,
                          cyan,
                          exp,
                        )
                      : _mapSection(_isCoord(lat, lng), addr, img, lat, lng),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sliverHero(String? img, String name, String prof) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: bg.withOpacity(0.85),
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: _glassBtn(Iconsax.arrow_right_3, () => Navigator.pop(context)),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: _glassBtn(Iconsax.refresh_2, () {
            setState(() {
              _isLoading = true;
              _err = '';
            });
            _fetch();
          }),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (img != null && img.trim().isNotEmpty)
              Image.network(
                img,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _glowBox(),
              )
            else
              _glowBox(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, bg.withOpacity(0.7), bg],
                  stops: const [0.2, 0.7, 1],
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              right: 18,
              left: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: emerald.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: emerald.withOpacity(0.4)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Iconsax.verify, color: emerald, size: 13),
                        SizedBox(width: 4),
                        Text(
                          'حرفي معتمد',
                          style: TextStyle(
                            color: emerald,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    prof,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: cyan,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowBox() => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [cyan.withOpacity(0.2), purple.withOpacity(0.2), bg],
      ),
    ),
    child: const Center(
      child: Icon(Iconsax.user_octagon, color: Colors.white12, size: 90),
    ),
  );

  Widget _metrics(double r, String? phone, String? addr) {
    return Row(
      children: [
        Expanded(
          child: _metric(
            Iconsax.star_1,
            amber,
            'التقييم',
            r > 0 ? r.toStringAsFixed(1) : '5.0',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _metric(
            Iconsax.call_calling,
            cyan,
            'الهاتف',
            (phone?.isNotEmpty ?? false) ? phone! : 'متاح',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _metric(
            Iconsax.location,
            purple,
            'الموقع',
            (addr?.isNotEmpty ?? false) ? addr! : 'المدينة',
          ),
        ),
      ],
    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _metric(IconData i, Color c, String t, String v) => _glass(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    radius: 16,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(i, color: c, size: 16),
        const SizedBox(height: 6),
        Text(
          v,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.cairo(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          t,
          style: GoogleFonts.cairo(
            fontSize: 9.5,
            color: muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _tabs() {
    final list = [
      ('المهارات', Iconsax.lamp_on),
      ('الخبرات', Iconsax.briefcase),
      ('الخريطة', Iconsax.map),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(list.length, (i) {
          final sel = _tab == i;
          return Expanded(
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _tab = i);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? cyan.withOpacity(0.18) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: sel ? Border.all(color: cyan.withOpacity(0.4)) : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(list[i].$2, size: 14, color: sel ? cyan : muted),
                    const SizedBox(width: 5),
                    Text(
                      list[i].$1,
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        fontWeight: sel ? FontWeight.w900 : FontWeight.w700,
                        color: sel ? Colors.white : muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _tabSection(Key k, String t, IconData i, Color c, String text) =>
      _glass(
        key: k,
        padding: const EdgeInsets.all(16),
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(i, color: c, size: 17),
                const SizedBox(width: 8),
                Text(
                  t,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                text,
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  height: 1.6,
                  color: const Color(0xFFE2E8F0),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _mapSection(
    bool ok,
    String? a,
    String? img,
    double? lat,
    double? lng,
  ) => _glass(
    key: const ValueKey(2),
    padding: const EdgeInsets.all(16),
    radius: 18,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Iconsax.map_1, color: purple, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                a ?? 'الموقع الميداني',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (ok)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 190,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: latlong.LatLng(lat!, lng!),
                  initialZoom: 14.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.chatapp',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: latlong.LatLng(lat, lng),
                        width: 44,
                        height: 44,
                        child: CircleAvatar(
                          backgroundColor: cyan,
                          radius: 16,
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: bg,
                            backgroundImage: (img?.isNotEmpty ?? false)
                                ? NetworkImage(img!)
                                : null,
                            child: (img?.isEmpty ?? true)
                                ? const Icon(
                                    Iconsax.user,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            height: 70,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'الموقع غير محدد بدقة على الخريطة.',
              style: GoogleFonts.cairo(color: muted, fontSize: 11.5),
            ),
          ),
      ],
    ),
  );

  Widget _bottomDock() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
          color: bg.withOpacity(0.85),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isSending
                            ? [cyan.withOpacity(0.4), cyan.withOpacity(0.2)]
                            : [cyan, const Color(0xFF0284C7)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _isSending ? null : _sendJobRequest,
                        borderRadius: BorderRadius.circular(14),
                        child: Center(
                          child: _isSending
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: bg,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Iconsax.send_1,
                                      color: bg,
                                      size: 17,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'إرسال طلب عمل',
                                      style: GoogleFonts.cairo(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                        color: bg,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cyan.withOpacity(0.35)),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              receiverId: _workerData!['id'],
                              receiverName: _workerData!['name'],
                              receiverImageUrl: _workerData!['image_url'],
                            ),
                          ),
                        );
                      },
                      child: const Icon(
                        Iconsax.message_text_1,
                        color: cyan,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _loadingView() => const Center(
    child: CircularProgressIndicator(color: cyan, strokeWidth: 2),
  );

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: _glass(
        padding: const EdgeInsets.all(20),
        radius: 20,
        borderColor: errColor.withOpacity(0.3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Iconsax.warning_2, color: errColor, size: 30),
            const SizedBox(height: 10),
            Text(
              _err,
              style: GoogleFonts.cairo(color: Colors.white, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _err = '';
                });
                _fetch();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cyan,
                foregroundColor: bg,
              ),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _glass({
    Key? key,
    required Widget child,
    required EdgeInsetsGeometry padding,
    required double radius,
    Color? borderColor,
  }) => ClipRRect(
    key: key,
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.035),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderColor ?? Colors.white.withOpacity(0.08),
          ),
        ),
        child: child,
      ),
    ),
  );

  Widget _glassBtn(IconData icon, VoidCallback onTap) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          color: Colors.black.withOpacity(0.4),
          child: Icon(icon, color: Colors.white, size: 17),
        ),
      ),
    ),
  );

  Widget _ambientGlow() => Positioned.fill(
    child: IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cyan.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            top: 320,
            left: -50,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: purple.withOpacity(0.07),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
