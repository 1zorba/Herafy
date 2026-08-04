import 'package:flutter/material.dart';
 
// 1. موديل السؤال والجواب (لم يتغير)
class FaqItem {
  final String question;
  final String answer;

  FaqItem({required this.question, required this.answer});
}

// 2. قائمة الأسئلة الكاملة (لم تتغير)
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

// 3. تحويل الشاشة إلى StatefulWidget
class HelpScreen extends StatefulWidget {
  const HelpScreen({Key? key}) : super(key: key);

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  // --- ▼▼▼ الإضافات الجديدة للحالة والبحث ▼▼▼ ---
  final TextEditingController _searchController = TextEditingController();
  List<FaqItem> _filteredFaqList = [];

  @override
  void initState() {
    super.initState();
    // في البداية، اعرض كل الأسئلة
    _filteredFaqList = faqList;
    // استمع للتغييرات في شريط البحث
    _searchController.addListener(_filterFaqs);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterFaqs);
    _searchController.dispose();
    super.dispose();
  }

  // دالة الفلترة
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
  // --- ▲▲▲ نهاية الإضافات الجديدة ▲▲▲ ---

  // دوال التواصل (لم تتغير)
  void _launchEmail(String email) async {
    // ... (الكود كما هو)
  }

  void _launchPhone(String phoneNumber) async {
    // ... (الكود كما هو)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مركز المساعدة'),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'مرحباً بك! كيف يمكننا مساعدتك اليوم؟',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // --- ▼▼▼ إضافة شريط البحث هنا ▼▼▼ ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث عن سؤالك...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          // --- ▲▲▲ نهاية شريط البحث ▲▲▲ ---
          const SizedBox(height: 24),
          const Text(
            'الأسئلة الشائعة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const Divider(height: 20, thickness: 1),

          // --- ▼▼▼ عرض القائمة المفلترة بدلاً من القائمة الكاملة ▼▼▼ ---
          if (_filteredFaqList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32.0),
              child: Center(
                child: Text(
                  'لا توجد نتائج مطابقة لبحثك.',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
            )
          else
            ..._filteredFaqList.map((faq) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ExpansionTile(
                  title: Text(
                    faq.question,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  childrenPadding: const EdgeInsets.all(16.0),
                  expandedAlignment: Alignment.centerRight,
                  children: [
                    Text(
                      faq.answer,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

          // --- ▲▲▲ نهاية عرض القائمة المفلترة ▲▲▲ ---
          const SizedBox(height: 32),
          const Text(
            'لم تجد إجابتك؟',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const Divider(height: 20, thickness: 1),

          // ... (باقي كود "تواصل معنا" كما هو)
        ],
      ),
    );
  }
}
