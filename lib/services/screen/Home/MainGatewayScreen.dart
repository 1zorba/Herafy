import 'dart:ui';
import 'package:chatApp/services/screen/Home/HomeScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

// استيرادات الوجهات الخاصة بمشروعك
import 'package:chatApp/market/presentation/home/screens/types/market_home_screen.dart';

class MainGatewayScreen extends StatefulWidget {
  const MainGatewayScreen({super.key});

  @override
  State<MainGatewayScreen> createState() => _MainGatewayScreenState();
}

class _MainGatewayScreenState extends State<MainGatewayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _navigateTo(Widget page) {
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => page,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 360),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF070B12),
        body: Stack(
          children: [
            // هالات التوهج الخلفية المتفاعلة مع الزجاج
            _ambientBackgroundGradients(),

            // المحتوى الرئيسي
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 28,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                // شريط رأس مدمج
                                _buildTopBar(),

                                const SizedBox(height: 14),

                                // شعار منصة حرفي الدائري المتوهج
                                _buildLogoCenterSection(),

                                const SizedBox(height: 24),

                                // البطاقتان بجانب بعضهما (Row)
                                Row(
                                  children: [
                                    // 1. بطاقة الخدمات
                                    Expanded(
                                      child: _SideGatewayCard(
                                        title: 'الخدمات',
                                        subtitle: 'أمهر الحرفيين والفنيين',
                                        tag: 'مباشر',
                                        icon: Iconsax.briefcase,
                                        watermark: Iconsax.user_search,
                                        glowColor: const Color(0xFF38BDF8),
                                        accentGradient: const [
                                          Color(0xFF38BDF8),
                                          Color(0xFF0284C7),
                                        ],
                                        onTap: () {
                                          _navigateTo(
                                            const JobListingsScreen(),
                                          );
                                        },
                                      ),
                                    ),

                                    const SizedBox(width: 14),

                                    // 2. بطاقة الحراج
                                    Expanded(
                                      child: _SideGatewayCard(
                                        title: 'الحراج',
                                        subtitle: 'سوق ومعدات العمل',
                                        tag: 'سوق حر',
                                        icon: Iconsax.shop,
                                        watermark: Iconsax.bag_2,
                                        glowColor: const Color(0xFFFBBF24),
                                        accentGradient: const [
                                          Color(0xFFFBBF24),
                                          Color(0xFFD97706),
                                        ],
                                        onTap: () {
                                          _navigateTo(
                                            const MarketCategoriesScreen(),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const Spacer(),
                                const SizedBox(height: 18),

                                // شريط التذييل السريع
                                _buildFooterBadge(),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // شريط الرأس العلوي
  // =============================================================

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Iconsax.shield_tick, size: 14, color: Color(0xFF10B981)),
              SizedBox(width: 6),
              Text(
                'منصة معتمدة',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF38BDF8).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF38BDF8).withOpacity(0.25),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'البوابة الرئيسية',
                style: TextStyle(
                  color: Color(0xFF38BDF8),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 5),
              Icon(Iconsax.radar, size: 13, color: Color(0xFF38BDF8)),
            ],
          ),
        ),
      ],
    );
  }

  // =============================================================
  // قسم الشعار الدائري الأيقوني لمنصة حرفي
  // =============================================================

  Widget _buildLogoCenterSection() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // هالة توهج خلف الشعار
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF38BDF8).withOpacity(0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // إطار زجاجي فخم للشعار
            ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  width: 90,
                  height: 90,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF38BDF8),
                        Color(0xFFA855F7),
                        Color(0xFF0284C7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withOpacity(0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'images/logo/logo3.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF0F172A),
                        child: const Icon(
                          Iconsax.category,
                          color: Color(0xFF38BDF8),
                          size: 38,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        const Text(
          'منصة حرفي',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'اختر وجهتك لمتابعة التصفح وإدارة الأعمال',
          style: TextStyle(
            color: Color(0xFF64748B),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // =============================================================
  // شريط التذييل
  // =============================================================

  Widget _buildFooterBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Iconsax.info_circle, size: 13, color: Color(0xFF64748B)),
          SizedBox(width: 6),
          Text(
            'بوابة وصول سريعة لكافة أقسام وخدمات التطبيق',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // هالات التوهج الخلفية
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
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              bottom: 60,
              left: -60,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFBBF24).withOpacity(0.08),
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
// بطاقة البوابة الجانبية المتجاوبة بجانب أختها (Side-by-Side Glass Card)
// =============================================================

class _SideGatewayCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String tag;
  final IconData icon;
  final IconData watermark;
  final Color glowColor;
  final List<Color> accentGradient;
  final VoidCallback onTap;

  const _SideGatewayCard({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.icon,
    required this.watermark,
    required this.glowColor,
    required this.accentGradient,
    required this.onTap,
  });

  @override
  State<_SideGatewayCard> createState() => _SideGatewayCardState();
}

class _SideGatewayCardState extends State<_SideGatewayCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              borderRadius: BorderRadius.circular(24),
              splashColor: widget.glowColor.withOpacity(0.15),
              highlightColor: widget.glowColor.withOpacity(0.06),
              child: Container(
                height: 220, // ارتفاع ثابت ومضبوط يمنع الـ Overflow نهائياً
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.glowColor.withOpacity(_isPressed ? 0.18 : 0.08),
                      Colors.white.withOpacity(0.02),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _isPressed
                        ? widget.glowColor.withOpacity(0.6)
                        : Colors.white.withOpacity(0.11),
                    width: _isPressed ? 1.4 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.glowColor.withOpacity(
                        _isPressed ? 0.22 : 0.06,
                      ),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // علامة مائية شفافة في الخلفية لعمق جمالي
                    Positioned(
                      left: -15,
                      bottom: -15,
                      child: Icon(
                        widget.watermark,
                        size: 90,
                        color: Colors.white.withOpacity(0.025),
                      ),
                    ),

                    // محتويات البطاقة الرأسية
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // أيقونة الفئة وشارتها
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: widget.accentGradient,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: widget.glowColor.withOpacity(0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.icon,
                                color: const Color(0xFF070B12),
                                size: 22,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: widget.glowColor.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: widget.glowColor.withOpacity(0.28),
                                ),
                              ),
                              child: Text(
                                widget.tag,
                                style: TextStyle(
                                  color: widget.glowColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // نصوص العنوان والوصف
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        // زر التوجيه بالأسفل
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.07),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'دخول الآن',
                                style: TextStyle(
                                  color: widget.glowColor,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Icon(
                                Iconsax.arrow_left_2,
                                color: widget.glowColor,
                                size: 12,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
