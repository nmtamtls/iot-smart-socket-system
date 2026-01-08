import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'onboarding_page.dart'; // Đảm bảo import đúng file Onboarding của bạn

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Đợi 3 giây sau đó chuyển sang trang Onboarding
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingPage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4C6EF5), // Màu xanh chủ đạo từ ảnh
      body: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 3),

            // Logo Smartify
            // Logo Smartify hiển thị trực tiếp từ file ảnh
            Image.asset(
              'assets/wifi2.png',
              height:
                  120, // Tăng kích thước lên vì không còn padding của Container
              width: 120,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 24),

            // Tên ứng dụng
            Text(
              "Smartify",
              style: GoogleFonts.poppins(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const Spacer(flex: 2),

            // Vòng xoay loading ở dưới cùng
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 4,
            ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
