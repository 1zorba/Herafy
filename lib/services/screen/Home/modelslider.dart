import 'package:flutter/material.dart';

class ModernCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final VoidCallback? onTap;

  const ModernCard(
    String s, {
    Key? key,
    required this.imagePath,
    required this.title,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        // ظلال ناعمة ومتدرجة لتعطي عمقاً فخماً للكارت
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.25),
            blurRadius: 18,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            splashColor: Colors.white.withOpacity(0.2),
            child: Stack(
              children: [
                // 1. الصورة الخلفية مع ضبط الأبعاد بذكاء
                Positioned.fill(
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover, // تغطية المساحة بدون تشويه الصورة
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.deepPurple.shade100,
                        child: const Icon(
                          Icons.image_not_supported_rounded,
                          color: Colors.deepPurple,
                        ),
                      );
                    },
                  ),
                ),

                // 2. طبقة تدرج ظلي (Scrim Gradient) لإبراز النص بقوة
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.2),
                          Colors.black.withOpacity(0.85),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.3, 0.6, 1.0],
                      ),
                    ),
                  ),
                ),

                // 3. النص والأيقونة بأسلوب أنيق
                Positioned(
                  bottom: 12,
                  right: 12,
                  left: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                            shadows: [
                              Shadow(
                                color: Colors.black38,
                                offset: Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // أيقونة سهم ناعمة تعطي انطباعاً بالتفاعلية
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 10,
                        ),
                      ),
                    ],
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
