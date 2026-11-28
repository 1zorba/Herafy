import 'package:flutter/material.dart';

class EmptyView extends StatelessWidget {
  final VoidCallback? onAdd;
  final String empty;
  final String startAdd;
  final String addFirst;
  const EmptyView({
    this.onAdd,
    required this.empty,
    required this.startAdd,
    required this.addFirst,
  });

  @override
  Widget build(BuildContext context) {
 
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3EF),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Icon(
                Icons.category_outlined,
                color: Color.fromARGB(255, 19, 8, 52),
                size: 38,
              ),
            ),

            const SizedBox(height: 18),

              Text(
          empty,
              style: TextStyle(
                color: Color(0xFF111827),
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 7),

             Text(
              startAdd,
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 12),
            ),

            if (onAdd != null) ...[
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة أول فئة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 20, 17, 96),
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
} 