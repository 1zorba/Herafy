import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AvaterImage extends StatelessWidget {
  final dynamic image;
  final double size;

  const AvaterImage({super.key, required this.image, required this.size});

  @override
  Widget build(BuildContext context) {
    final imageUrl = image?.toString().trim() ?? '';

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF38BDF8).withOpacity(0.8),
            const Color(0xFF818CF8).withOpacity(0.6),
          ],
        ),
      ),
      child: ClipOval(
        child: imageUrl.isEmpty
            ? _placeholder()
            : Image.network(
                imageUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Avatar image failed: $error');
                  return _placeholder();
                },
              ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: Icon(
        Iconsax.user,
        color: const Color(0xFF38BDF8),
        size: size * 0.48,
      ),
    );
  }
}
