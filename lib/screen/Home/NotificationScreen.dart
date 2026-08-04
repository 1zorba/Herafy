// في lib/screen/notification_screen.dart
import 'package:flutter/material.dart';
// import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
      ),
      body: Center(
        child: Column(
          children: [
            const Text(
              'لقد وصلت إلى هنا من خلال إشعار!',
                            style: TextStyle(fontSize: 24),
            ),
            ElevatedButton(onPressed: (){}, child: const Text('ok'))
          ],
        ),
      ),
    );
  }
}
