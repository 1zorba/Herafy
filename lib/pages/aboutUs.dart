import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const String appName = 'تطبيق العامل';
    const String appVersion = '1.0.0';
    const String copyright = '© 2025 شركة العامل. جميع الحقوق محفوظة.';

    final Color primaryColor = const Color.fromARGB(255, 44, 57, 176);
    final Color secondaryColor = const Color.fromARGB(255, 47, 44, 153);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC), // خلفية هادئة ومريحة للعين
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. هيدر متدرج وأنيق مع زر الرجوع
            SliverAppBar(
              expandedHeight: 260.0,
              pinned: true,
              backgroundColor: primaryColor,
              elevation: 0,
              leading: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.maybePop(context),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, secondaryColor],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // خلفية جمالية بدوائر شفافة
                      Positioned(
                        top: -30,
                        right: -30,
                        child: CircleAvatar(
                          radius: 90,
                          backgroundColor: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      Positioned(
                        bottom: -20,
                        left: -20,
                        child: CircleAvatar(
                          radius: 70,
                          backgroundColor: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      // محتوى الهيدر (الشعار واسم التطبيق)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 35),
                          // شعار مع إطار محدد وظل متوهج
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.18),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const CircleAvatar(
                              radius: 46,
                              backgroundColor: Color(0xFFE2E8F0),
                              backgroundImage: AssetImage(
                                'images/logo/logo3.jpg',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            appName,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // وسام الإصدار (Badge)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: const Text(
                              'الإصدار $appVersion',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 2. محتوى الصفحة داخل كروت عائمة
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Column(
                  children: [
                    // مميزات سريعة (Quick Highlights)
                    Row(
                      children: [
                        _buildFeatureChip(
                          Icons.verified_user_outlined,
                          'موثوقية',
                        ),
                        const SizedBox(width: 10),
                        _buildFeatureChip(Icons.flash_on_outlined, 'سرعة'),
                        const SizedBox(width: 10),
                        _buildFeatureChip(Icons.thumb_up_alt_outlined, 'جودة'),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // بطاقة "من نحن"
                    _buildModernCard(
                      context,
                      icon: Icons.info_outline_rounded,
                      iconColor: const Color.fromARGB(255, 41, 36, 136),
                      title: 'من نحن',
                      content:
                          'تطبيق العامل هو منصة مبتكرة تم تصميمها لتكون الجسر بين أصحاب العمل الذين يبحثون عن خدمات محددة، وبين العمال المهرة الذين يقدمون هذه الخدمات. نحن نؤمن بأن العثور على الشخص المناسب للوظيفة المناسبة يجب أن يكون سهلاً وسريعًا.',
                    ),

                    const SizedBox(height: 16),

                    // بطاقة "مهمتنا"
                    _buildModernCard(
                      context,
                      icon: Icons.track_changes_rounded,
                      iconColor: Colors.orange.shade700,
                      title: 'مهمتنا',
                      content:
                          'مهمتنا هي تمكين العمال من عرض مهاراتهم والوصول إلى فرص عمل جديدة، وفي نفس الوقت، توفير منصة موثوقة لأصحاب العمل للعثور على أفضل الكفاءات لإنجاز أعمالهم بجودة عالية وأمان.',
                    ),

                    const SizedBox(height: 40),

                    // حقوق النشر وتذييل الصفحة
                    Column(
                      children: [
                        Icon(
                          Icons.handshake_outlined,
                          size: 28,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          copyright,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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

  // ودجت لبناء بطاقة الميزات السريعة
  Widget _buildFeatureChip(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.teal.shade50),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.teal.shade700, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ودجت احترافي لبناء الأقسام الرئيسية على شكل بطاقات عائمة
  Widget _buildModernCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.06),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // إيقونة داخل خلفية دائرية ملونة ناعمة
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.7, // تباعد سطور مريح للعين
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
