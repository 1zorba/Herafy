import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart' as latlong;

// كلاس الألوان والظلال المشترك
class WorkerProfileStyle {
  static const Color primary = Color(0xFF1D4ED8);
  static const Color secondary = Color(0xFF0F172A);
  static const Color lightBg = Color(0xFFF1F5F9);
  static const Color cardBg = Colors.white;
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color softBlue = Color(0xFFEFF6FF);

  static List<BoxShadow> get shadow => [
    BoxShadow(
      color: const Color(0xFF0F172A).withOpacity(0.06),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: primary.withOpacity(0.03),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
}

// 1. بطاقة الهيدر والصورة الأساسية
class WorkerHeroCard extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final String? email;
  final String? profession;

  const WorkerHeroCard({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.email,
    required this.profession,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: WorkerProfileStyle.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: WorkerProfileStyle.border),
        boxShadow: WorkerProfileStyle.shadow,
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: WorkerProfileStyle.primary.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: WorkerProfileStyle.primary.withOpacity(0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: Container(
                color: WorkerProfileStyle.softBlue,
                child: (imageUrl != null && imageUrl!.isNotEmpty)
                    ? Image.network(
                        imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Iconsax.user,
                          size: 46,
                          color: WorkerProfileStyle.primary,
                        ),
                      )
                    : const Icon(
                        Iconsax.user,
                        size: 46,
                        color: WorkerProfileStyle.primary,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: WorkerProfileStyle.secondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email ?? 'لا يوجد بريد إلكتروني',
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: WorkerProfileStyle.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: WorkerProfileStyle.softBlue,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: WorkerProfileStyle.primary.withOpacity(0.2),
              ),
            ),
            child: Text(
              profession ?? 'مهنة غير محددة',
              style: GoogleFonts.cairo(
                fontSize: 13.5,
                color: WorkerProfileStyle.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0);
  }
}

// 2. بطاقة الإحصائيات (التقييم والهاتف)
class WorkerStatsRow extends StatelessWidget {
  final double rating;
  final String? phone;

  const WorkerStatsRow({super.key, required this.rating, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: WorkerProfileStyle.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: WorkerProfileStyle.border),
              boxShadow: WorkerProfileStyle.shadow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Iconsax.star_1,
                    color: Color(0xFFD97706),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التقييم العام',
                      style: GoogleFonts.cairo(
                        color: WorkerProfileStyle.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      rating > 0 ? rating.toStringAsFixed(1) : 'جديد',
                      style: GoogleFonts.cairo(
                        color: WorkerProfileStyle.secondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (phone != null && phone!.isNotEmpty) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: WorkerProfileStyle.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: WorkerProfileStyle.border),
                boxShadow: WorkerProfileStyle.shadow,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: WorkerProfileStyle.softBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Iconsax.call,
                      color: WorkerProfileStyle.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'رقم التواصل',
                          style: GoogleFonts.cairo(
                            color: WorkerProfileStyle.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          phone!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: WorkerProfileStyle.secondary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ).animate().fadeIn(delay: 80.ms);
  }
}

// 3. بطاقة نصية للمهارات والخبرات
class WorkerInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final int delayMs;

  const WorkerInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.content,
    this.delayMs = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: WorkerProfileStyle.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: WorkerProfileStyle.border),
        boxShadow: WorkerProfileStyle.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: WorkerProfileStyle.softBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: WorkerProfileStyle.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: WorkerProfileStyle.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: GoogleFonts.cairo(
              fontSize: 13.5,
              color: const Color(0xFF475569),
              height: 1.7,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delayMs.ms).slideY(begin: 0.04, end: 0);
  }
}

// 4. بطاقة الخريطة التفاعلية
class WorkerMapCard extends StatelessWidget {
  final String? address;
  final String workerName;
  final String? imageUrl;
  final bool hasValidMap;
  final double? lat;
  final double? lng;

  const WorkerMapCard({
    super.key,
    required this.address,
    required this.workerName,
    required this.imageUrl,
    required this.hasValidMap,
    required this.lat,
    required this.lng,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: WorkerProfileStyle.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: WorkerProfileStyle.border),
        boxShadow: WorkerProfileStyle.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: WorkerProfileStyle.softBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Iconsax.location,
                  color: WorkerProfileStyle.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'الموقع الجغرافي',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: WorkerProfileStyle.secondary,
                ),
              ),
            ],
          ),
          if (address != null && address!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              address!,
              style: GoogleFonts.cairo(
                color: WorkerProfileStyle.textMuted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (hasValidMap)
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: WorkerProfileStyle.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: latlong.LatLng(lat!, lng!),
                  initialZoom: 14.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                  ),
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
                        point: latlong.LatLng(lat!, lng!),
                        width: 50,
                        height: 50,
                        child: Tooltip(
                          message: '$workerName\n${address ?? ""}',
                          child: Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: WorkerProfileStyle.primary,
                              boxShadow: [
                                BoxShadow(
                                  color: WorkerProfileStyle.primary.withOpacity(
                                    0.4,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.white,
                              backgroundImage:
                                  (imageUrl != null && imageUrl!.isNotEmpty)
                                  ? NetworkImage(imageUrl!)
                                  : null,
                              child: (imageUrl == null || imageUrl!.isEmpty)
                                  ? const Icon(
                                      Iconsax.user,
                                      size: 18,
                                      color: WorkerProfileStyle.primary,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Container(
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: WorkerProfileStyle.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Iconsax.location_slash,
                    color: Color(0xFF94A3B8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'موقع العامل غير متوفر حالياً',
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF94A3B8),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ).animate().fadeIn(delay: 160.ms).slideY(begin: 0.04, end: 0);
  }
}

// 5. شريط العمليات السفلي الثابت
class WorkerBottomActions extends StatelessWidget {
  final bool isSendingRequest;
  final VoidCallback onRequestJob;
  final VoidCallback onOpenChat;

  const WorkerBottomActions({
    super.key,
    required this.isSendingRequest,
    required this.onRequestJob,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: WorkerProfileStyle.primary.withOpacity(0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  icon: isSendingRequest
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Iconsax.send_1,
                          color: Colors.white,
                          size: 19,
                        ),
                  label: Text(
                    isSendingRequest ? 'جارٍ الإرسال...' : 'إرسال طلب عمل',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: isSendingRequest ? null : onRequestJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WorkerProfileStyle.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  icon: const Icon(
                    Iconsax.message_text,
                    color: WorkerProfileStyle.primary,
                    size: 19,
                  ),
                  label: Text(
                    'مراسلة',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: WorkerProfileStyle.primary,
                    ),
                  ),
                  onPressed: onOpenChat,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: WorkerProfileStyle.primary,
                      width: 1.5,
                    ),
                    backgroundColor: WorkerProfileStyle.softBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
