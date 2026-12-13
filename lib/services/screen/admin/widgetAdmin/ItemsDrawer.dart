import 'package:flutter/material.dart';

class items_drawer extends StatelessWidget {
  const items_drawer({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.selected = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF6366F1);

    final Color mainColor = color ?? const Color(0xFF475569);

    final Color activeColor = color ?? primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? activeColor.withOpacity(0.09)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),

              // خط بسيط على العنصر المحدد
              border: Border.all(
                color: selected
                    ? activeColor.withOpacity(0.10)
                    : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // الأيقونة
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? activeColor.withOpacity(0.14)
                        : mainColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    size: 21,
                    color: selected ? activeColor : mainColor,
                  ),
                ),

                const SizedBox(width: 12),

                // النص
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: selected ? activeColor : const Color(0xFF334155),
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // السهم
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: selected
                      ? Icon(
                          Icons.arrow_back_ios_new_rounded,
                          key: const ValueKey('selected'),
                          size: 13,
                          color: activeColor,
                        )
                      : const Icon(
                          Icons.arrow_forward_ios_rounded,
                          key: ValueKey('normal'),
                          size: 12,
                          color: Color(0xFF94A3B8),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
