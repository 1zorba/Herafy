import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class DashboardHeader extends StatelessWidget {
  final String adminName;
  final String adminEmail;
  final VoidCallback onEditProfile;
  final VoidCallback onRefresh;

  const DashboardHeader({
    super.key,
    required this.adminName,
    required this.adminEmail,
    required this.onEditProfile,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Builder(
              builder: (ctx) => _iconGlassButton(
                icon: Iconsax.menu_1,
                onTap: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),

            InkWell(
              onTap: onEditProfile,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          adminName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Iconsax.edit_2,
                          size: 14,
                          color: Color(0xFF38BDF8),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      adminEmail,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            _iconGlassButton(icon: Iconsax.refresh_2, onTap: onRefresh),
          ],
        ),
      ),
    );
  }

  Widget _iconGlassButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}
