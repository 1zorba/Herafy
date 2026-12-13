import 'dart:ui';
import 'package:flutter/material.dart';

class DashboardBackground extends StatelessWidget {
  const DashboardBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -50,
            child: _glow(
              size: 280,
              color: const Color(0xFF38BDF8),
              opacity: 0.12,
            ),
          ),
          Positioned(
            top: 260,
            left: -70,
            child: _glow(
              size: 300,
              color: const Color(0xFFA855F7),
              opacity: 0.09,
            ),
          ),
          Positioned(
            bottom: 40,
            right: 10,
            child: _glow(
              size: 240,
              color: const Color(0xFF34D399),
              opacity: 0.08,
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow({
    required double size,
    required Color color,
    required double opacity,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(opacity),
      ),
    );
  }
}
