import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AdminAvatar extends StatelessWidget {
  final double size;
  final String? imageUrl;

  const AdminAvatar({super.key, required this.size, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF38BDF8),
            const Color(0xFFA855F7).withOpacity(0.7),
          ],
        ),
      ),
      child: ClipOval(
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return _avatarFallback();
                },
              )
            : _avatarFallback(),
      ),
    );
  }

  Widget _avatarFallback() {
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
