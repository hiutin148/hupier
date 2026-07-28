import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/core/theme/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Navigate to home after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141326), // Dark purple background
      body: Stack(
        children: [
          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo/image from Figma design
                Container(
                  width: 354,
                  height: 404,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 354,
                      height: 404,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // App name or tagline can go here
                const Text(
                  'Hupier',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'DM Sans',
                  ),
                ),
              ],
            ),
          ),

          // Status bar overlay (iOS style)
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '08:48',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.24,
                      height: 1.3,
                    ),
                  ),
                  Row(
                    children: [
                      // Signal icon
                      Container(
                        width: 15,
                        height: 10,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(4, (index) =>
                            Container(
                              width: 2,
                              height: index == 0 ? 4 : (index == 1 ? 6 : (index == 2 ? 8 : 10)),
                              margin: EdgeInsets.only(right: index < 3 ? 1 : 0),
                              color: Colors.white,
                            )
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // WiFi icon
                      const Icon(Icons.wifi, size: 16, color: Colors.white),
                      const SizedBox(width: 8),
                      // Battery icon
                      Container(
                        width: 23,
                        height: 11,
                        padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 18,
                              height: 7,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                            const SizedBox(width: 1),
                            Container(
                              width: 2,
                              height: 3,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom ellipse decoration
          Positioned(
            bottom: -100, // Position it partially off-screen
            left: -100,
            right: -100,
            child: Container(
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE84040).withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
