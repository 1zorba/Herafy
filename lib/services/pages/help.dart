import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class FaqItem {
  final String question;
  final String answer;

  FaqItem({required this.question, required this.answer});
}

final List<FaqItem> faqList = [
  FaqItem(
    question: 'كيف يمكنني تغيير كلمة المرور الخاصة بي؟',
    answer:
        'يمكنك تغيير كلمة المرور من خلال الذهاب إلى "الملف الشخصي" ثم "إعدادات الحساب" واختيار "تغيير كلمة المرور".',
  ),
  FaqItem(
    question: 'ماذا أفعل إذا نسيت كلمة المرور؟',
    answer:
        'في شاشة تسجيل الدخول، اضغط على "هل نسيت كلمة المرور؟" واتبع التعليمات التي ستصلك عبر البريد الإلكتروني.',
  ),
  FaqItem(
    question: 'كيف يمكنني تحديث بياناتي الشخصية؟',
    answer:
        'من صفحة "الملف الشخصي"، يمكنك الضغط على زر التعديل لتحديث اسمك، صورتك الشخصية، ومعلومات التواصل.',
  ),
  FaqItem(
    question: 'هل بياناتي آمنة؟',
    answer:
        'نعم، نحن نستخدم أحدث تقنيات التشفير لحماية جميع بيانات المستخدمين. خصوصيتك هي أولويتنا القصوى.',
  ),
  FaqItem(
    question: 'كيف يمكنني الإبلاغ عن مشكلة في التطبيق؟',
    answer:
        'نأسف لسماع ذلك. يمكنك التواصل معنا مباشرة عبر البريد الإلكتروني أو رقم الهاتف الموجودين في أسفل هذه الصفحة.',
  ),
];

class HelpScreen extends StatefulWidget {
  const HelpScreen({Key? key}) : super(key: key);

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<FaqItem> _filteredFaqList = [];

  static const Color bgDark = Color(0xFF080C14);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color purpleAccent = Color(0xFFA855F7);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color amberAccent = Color(0xFFFBBF24);
  static const Color textMuted = Color(0xFF94A3B8);

  @override
  void initState() {
    super.initState();
    _filteredFaqList = faqList;
    _searchController.addListener(_filterFaqs);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterFaqs);
    _searchController.dispose();
    super.dispose();
  }

  void _filterFaqs() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredFaqList = faqList;
      } else {
        _filteredFaqList = faqList.where((faq) {
          final questionLower = faq.question.toLowerCase();
          final answerLower = faq.answer.toLowerCase();
          return questionLower.contains(query) || answerLower.contains(query);
        }).toList();
      }
    });
  }

  void _launchEmail(String email) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'فتح البريد الإلكتروني للتواصل مع: $email',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: cyanAccent.withOpacity(0.3)),
          ),
        ),
      );
  }

  void _launchPhone(String phoneNumber) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'الاتصال بمركز الدعم: $phoneNumber',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: emeraldAccent.withOpacity(0.3)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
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
                _buildSliverHeader(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 30, 18, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildQuickCategoryChips(),
                        const SizedBox(height: 26),
                        _buildSectionHeader(),
                        const SizedBox(height: 14),
                        if (_filteredFaqList.isEmpty)
                          _buildEmptyState()
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _filteredFaqList.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              return _buildFaqCard(
                                _filteredFaqList[index],
                                index,
                              );
                            },
                          ),
                        const SizedBox(height: 36),
                        _buildContactSupportCard(),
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

  Widget _buildSliverHeader() {
    return SliverAppBar(
      expandedHeight: 250.0,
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
              top: -50,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [cyanAccent.withOpacity(0.25), Colors.transparent],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: cyanAccent.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: cyanAccent.withOpacity(0.35)),
                      boxShadow: [
                        BoxShadow(
                          color: cyanAccent.withOpacity(0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Iconsax.message_question,
                      color: cyanAccent,
                      size: 28,
                    ),
                  ).animate().scale(duration: 400.ms),
                  const SizedBox(height: 12),
                  Text(
                    'مركز المساعدة والدعم',
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ابحث عن إجابات سريعة لحسابك، طلباتك، وأمان بياناتك',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Transform.translate(
          offset: const Offset(0, 22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: _buildSearchBar(),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withOpacity(0.14),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            style: GoogleFonts.cairo(
              fontSize: 13.5,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: 'ابحث عن استفسارك هنا...',
              hintStyle: GoogleFonts.cairo(
                color: const Color(0xFF64748B),
                fontSize: 12.5,
              ),
              prefixIcon: const Icon(
                Iconsax.search_normal_1,
                color: cyanAccent,
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: textMuted,
                        size: 18,
                      ),
                      onPressed: () => _searchController.clear(),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickCategoryChips() {
    return Row(
      children: [
        _buildQuickChip(
          icon: Iconsax.lock,
          label: 'الأمان والحساب',
          accentColor: cyanAccent,
          onTap: () => _searchController.text = 'كلمة المرور',
        ),
        const SizedBox(width: 8),
        _buildQuickChip(
          icon: Iconsax.shield_security,
          label: 'الخصوصية',
          accentColor: emeraldAccent,
          onTap: () => _searchController.text = 'آمنة',
        ),
        const SizedBox(width: 8),
        _buildQuickChip(
          icon: Iconsax.danger,
          label: 'البلاغات',
          accentColor: amberAccent,
          onTap: () => _searchController.text = 'مشكلة',
        ),
      ],
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _buildQuickChip({
    required IconData icon,
    required String label,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                children: [
                  Icon(icon, color: accentColor, size: 18),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: cyanAccent,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(color: cyanAccent.withOpacity(0.6), blurRadius: 8),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'الأسئلة الشائعة',
          style: GoogleFonts.cairo(
            fontSize: 16.5,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Text(
            '${_filteredFaqList.length} نتائج',
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: cyanAccent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFaqCard(FaqItem faq, int index) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: ExpansionTile(
              iconColor: cyanAccent,
              collapsedIconColor: textMuted,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cyanAccent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cyanAccent.withOpacity(0.24)),
                ),
                child: const Icon(
                  Iconsax.lamp_charge,
                  color: cyanAccent,
                  size: 18,
                ),
              ),
              title: Text(
                faq.question,
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Text(
                    faq.answer,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      color: const Color(0xFFCBD5E1),
                      height: 1.7,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (50 * index).ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildEmptyState() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: amberAccent.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: amberAccent.withOpacity(0.3)),
                ),
                child: const Icon(
                  Iconsax.search_status,
                  color: amberAccent,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'لم نجد نتائج مطابقة لبحثك',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'جرّب صياغة كلمات مختلفة أو تواصل مع فريق الدعم الفني مباشرة.',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 12, color: textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactSupportCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: amberAccent,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(color: amberAccent.withOpacity(0.5), blurRadius: 8),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'لم تجد إجابتك بعد؟',
              style: GoogleFonts.cairo(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'فريق الدعم الفني متواجد لمساعدتك وحل أي عقبة تواجهك على مدار الساعة:',
          style: GoogleFonts.cairo(fontSize: 12, color: textMuted),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildContactTile(
                icon: Iconsax.call,
                title: 'الاتصال الهاتفي',
                subtitle: '+967 777 000 000',
                accentColor: emeraldAccent,
                onTap: () => _launchPhone('+967777000000'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildContactTile(
                icon: Iconsax.sms,
                title: 'مراسلة الدعم',
                subtitle: 'support@herafi.com',
                accentColor: cyanAccent,
                onTap: () => _launchEmail('support@herafi.com'),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildContactTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: accentColor.withOpacity(0.3)),
                    ),
                    child: Icon(icon, color: accentColor, size: 18),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: textMuted,
                      fontWeight: FontWeight.w600,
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
