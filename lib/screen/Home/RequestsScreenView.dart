import 'package:flutter/material.dart';

class RequestsScreenView extends StatelessWidget {
  const RequestsScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.work_history, size: 80, color: Colors.teal.shade300),
              const SizedBox(height: 16),
              const Text(
                'سجل الطلبات الحالية والمنتهية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'يمكنك هنا متابعة حالة طلبات العمل الخاصة بك وتقييم العمال بعد الانتهاء. اضغط على علامة التبويب "طلباتي" في الشريط السفلي لعرض بياناتك الحقيقية.',
                style: TextStyle(fontSize: 14, color: Colors.blueGrey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('فتح نموذج إنشاء طلب جديد')),
                  );
                },
                icon: const Icon(Icons.add_circle, color: Colors.teal),
                label: const Text('إنشاء طلب عمل جديد', style: TextStyle(color: Colors.teal)),
              )
            ],
          ),
        ),
      ),
    );
  }
}