 
import 'dart:async';

import 'package:chatApp/services/screen/Home/HomeScreen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Auth/login.dart';
 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Fade
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    // Scale
    _scaleAnimation = Tween<double>(
      begin: 0.72,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    // Slide
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    // تشغيل الأنيميشن
    _controller.forward();

    // بدء فحص تسجيل الدخول
    _checkAuthentication();
  }

  // =========================================================
  // AUTH CHECK
  // =========================================================

  Future<void> _checkAuthentication() async {
    // ننتظر حتى تظهر الـ Splash بشكل جميل
    await Future.delayed(
      const Duration(milliseconds: 3200),
    );

    if (!mounted) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      final String? token = prefs.getString('token');

      // =====================================================
      // USER LOGGED IN
      // =====================================================

      if (token != null && token.trim().isNotEmpty) {
        _goToHome();
        return;
      }

      // =====================================================
      // USER NOT LOGGED IN
      // =====================================================

      _goToLogin();
    } catch (e) {
      // في حالة حدوث مشكلة في SharedPreferences
      // نذهب إلى Login بدل توقف التطبيق

      if (!mounted) return;

      _goToLogin();
    }
  }

  // =========================================================
  // GO TO LOGIN
  // =========================================================

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        reverseTransitionDuration:
            const Duration(milliseconds: 500),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  // =========================================================
  // GO TO HOME
  // =========================================================

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const JobListingsScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        reverseTransitionDuration:
            const Duration(milliseconds: 500),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 41, 49, 167),

      body: Stack(
        children: [
          // ===================================================
          // DECORATIVE BACKGROUND
          // ===================================================

          Positioned(
            top: -100,
            right: -80,
            child: _glowCircle(
              size: 260,
              opacity: 0.08,
            ),
          ),

          Positioned(
            bottom: -120,
            left: -100,
            child: _glowCircle(
              size: 300,
              opacity: 0.06,
            ),
          ),

          // دائرة إضافية صغيرة
          Positioned(
            top: 120,
            left: -70,
            child: _glowCircle(
              size: 150,
              opacity: 0.035,
            ),
          ),

          // ===================================================
          // MAIN CONTENT
          // ===================================================

          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // =======================================
                      // LOGO
                      // =======================================

                      Container(
                        width: 145,
                        height: 145,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.10),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.18),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 35,
                              spreadRadius: 5,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'images/logo/logo3.jpg',
                            fit: BoxFit.contain,
                            errorBuilder:
                                (context, error, stackTrace) {
                              return const Icon(
                                Icons.handyman_rounded,
                                color: Colors.white,
                                size: 65,
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // =======================================
                      // APP NAME
                      // =======================================

                      const Text(
                        'Herafy',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // =======================================
                      // DESCRIPTION
                      // =======================================

                      Text(
                        'منصة تجمعك بأفضل الحرفيين',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.72),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 34),

                      // =======================================
                      // LOADING
                      // =======================================

                      SizedBox(
                        width: 25,
                        height: 25,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ===================================================
          // FOOTER
          // ===================================================

          Positioned(
            bottom: 28,
            left: 0,
            right: 0,
            child: Text(
              'Herafy • Your Trusted Craftsmen',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.45),
                fontSize: 10,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // GLOW CIRCLE
  // =========================================================

  Widget _glowCircle({
    required double size,
    required double opacity,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }
}
