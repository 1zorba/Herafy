import 'dart:ui';
import 'package:chatApp/services/screen/Home/constance/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

 
  @override
  Widget build(BuildContext context) {
    const String appName = 'منصة حِرَفِي';
    const String appTagline =
        'المنصة الذكية المعتمدة لأمهر الحرفيين ومقدمي الخدمات';
    const String appVersion = '1.0.0';
    const String copyright = '© 2026 منصة حرفي. جميع الحقوق محفوظة.';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverHeader(appName, appTagline, appVersion, context),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 40),
                    child: Column(
                      children: [
                        _buildFeaturePillsRow(),
                        const SizedBox(height: 20),
                        _buildGlassSectionCard(
                          icon: Iconsax.info_circle,
                          accentColor: cyanAccent,
                          title: 'عن منصة حرفي',
                          content:
                              'منصة حرفي هي البوابة الرقمية الحديثة المصممة لربط العملاء وأصحاب المنشآت بنخبة من الحرفيين والمهنيين المعتمدين. نوفر تجربة سلسة تضمن الشفافية والمصداقية وسرعة التواصل لتنفيذ مختلف الأعمال بأعلى معايير الإتقان.',
                        ),
                        const SizedBox(height: 16),
                        _buildGlassSectionCard(
                          icon: Iconsax.direct_up,
                          accentColor: amberAccent,
                          title: 'رسالتنا وأهدافنا',
                          content:
                              'تمكين الأيدي المهنية الوطنية من بناء هوية مستقلة، وخلق فرص عمل مستدامة وموثوقة، مع توفير بيئة عصرية للعميل للوصول إلى الحرفي المناسب في الوقت المناسب وبكل ثقة.',
                        ),
                        const SizedBox(height: 16),
                        _buildMetricsBanner(),
                        const SizedBox(height: 16),
                        _buildContactCard(context),
                        const SizedBox(height: 36),
                        _buildCopyrightFooter(copyright),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverHeader(
    String name,
    String tagline,
    String version,
    BuildContext context,
  ) {
    return SliverAppBar(
      expandedHeight: 310.0,
      pinned: true,
      backgroundColor: bgDark.withOpacity(0.85),
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _glassCircleButton(
          icon: Iconsax.arrow_right_3,
          onTap: () => Navigator.maybePop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -60,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [cyanAccent.withOpacity(0.28), Colors.transparent],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 35),
                // الشعار مع إطار نيون متوهج
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 98,
                      height: 98,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cyanAccent.withOpacity(0.2),
                        boxShadow: [
                          BoxShadow(
                            color: cyanAccent.withOpacity(0.35),
                            blurRadius: 22,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [cyanAccent, purpleAccent, emeraldAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 44,
                        backgroundColor: Color(0xFF0F172A),
                        backgroundImage: AssetImage('images/logo/logo3.jpg'),
                      ),
                    ),
                  ],
                ).animate().scale(duration: 450.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 14),
                Text(
                  name,
                  style: GoogleFonts.cairo(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.4,
                  ),
                ).animate().fadeIn(delay: 150.ms),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    tagline,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ).animate().fadeIn(delay: 250.ms),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: cyanAccent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cyanAccent.withOpacity(0.32)),
                  ),
                  child: Text(
                    'الإصدار $version',
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: cyanAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ).animate().fadeIn(delay: 350.ms),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturePillsRow() {
    final features = [
      (Iconsax.shield_tick, 'موثوقية تامة', emeraldAccent),
      (Iconsax.flash_1, 'سرعة الإنجاز', amberAccent),
      (Iconsax.medal_star, 'أعلى جودة', cyanAccent),
    ];

    return Row(
      children: features.map((item) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: item.$3.withOpacity(0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item.$1, color: item.$3, size: 18),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.$2,
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _buildGlassSectionCard({
    required IconData icon,
    required Color accentColor,
    required String title,
    required String content,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: accentColor.withOpacity(0.3)),
                    ),
                    child: Icon(icon, color: accentColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                content,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: const Color(0xFFCBD5E1),
                  height: 1.75,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildMetricsBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cyanAccent.withOpacity(0.25)),
            boxShadow: [
              BoxShadow(
                color: cyanAccent.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatMetric('+1,500', 'مهني معتمد', cyanAccent),
              Container(
                width: 1,
                height: 35,
                color: Colors.white.withOpacity(0.1),
              ),
              _buildStatMetric('98%', 'نسبة الرضا', emeraldAccent),
              Container(
                width: 1,
                height: 35,
                color: Colors.white.withOpacity(0.1),
              ),
              _buildStatMetric('+15', 'تخصص حرفي', amberAccent),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildStatMetric(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.cairo(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 11,
            color: textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: purpleAccent.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: purpleAccent.withOpacity(0.3)),
                    ),
                    child: const Icon(
                      Iconsax.headphone,
                      color: purpleAccent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'قنوات الاتصال المباشرة',
                    style: GoogleFonts.cairo(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'فريق خدمة العملاء متواجد للإجابة عن أسئلتكم ومساعدتكم على مدار الساعة:',
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  color: textMuted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.07)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Iconsax.sms, size: 18, color: cyanAccent),
                      const SizedBox(width: 10),
                      Text(
                        'support@herafi.com',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Iconsax.copy, size: 16, color: textMuted),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCopyrightFooter(String copyright) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: const Icon(Iconsax.heart, size: 16, color: Color(0xFFE11D48)),
        ),
        const SizedBox(height: 8),
        Text(
          'صُنع بكل إتقان لخدمتكم وتطوير سوق العمل',
          style: GoogleFonts.cairo(
            fontSize: 12,
            color: textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          copyright,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: 10.5,
            color: const Color(0xFF64748B),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _glassCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }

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
                  color: cyanAccent.withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 320,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: purpleAccent.withOpacity(0.08),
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
                  color: emeraldAccent.withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
