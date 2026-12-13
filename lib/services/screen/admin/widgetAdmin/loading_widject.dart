import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Loading extends StatelessWidget {
  const Loading({required this.Textloading});
  final Textloading;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(strokeWidth: 2.2, color: Color(0xFFFBBF24)),
          SizedBox(height: 15),
          Text(
            'جاري تحميل ...$Textloading',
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
