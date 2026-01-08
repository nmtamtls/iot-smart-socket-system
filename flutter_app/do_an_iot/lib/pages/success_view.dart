import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:do_an_iot/pages/man_hinh_chinh.dart'; // Đảm bảo HomePage nằm trong này

class SuccessView extends StatelessWidget {
  const SuccessView({super.key});

  @override
  Widget build(BuildContext context) { // Đổi tên từ _buildWellDoneUI thành build
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 28,
                      color: Colors.black87,
                    ),
                    onPressed: () => Navigator.pop(context), // Quay lại trang trước đó
                  ),
                ),
              ),
              const Spacer(flex: 2),
              Center(
                child: SizedBox(
                  height: 200,
                  width: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 100,
                        width: 100,
                        decoration: const BoxDecoration(
                          color: Color(0xFF3D5AFE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      Positioned(
                        top: 20,
                        left: 40,
                        child: _buildDot(12, const Color(0xFF3D5AFE)),
                      ),
                      Positioned(
                        top: 10,
                        right: 80,
                        child: _buildDot(
                          4,
                          const Color(0xFF3D5AFE).withOpacity(0.5),
                        ),
                      ),
                      Positioned(
                        top: 80,
                        right: 10,
                        child: _buildDot(10, const Color(0xFF3D5AFE)),
                      ),
                      Positioned(
                        bottom: 40,
                        right: 40,
                        child: _buildDot(
                          5,
                          const Color(0xFF3D5AFE).withOpacity(0.4),
                        ),
                      ),
                      Positioned(
                        bottom: 70,
                        left: 15,
                        child: _buildDot(7, const Color(0xFF3D5AFE)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                "Well Done!",
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Congratulations! Your home is now a Smartify haven. Start exploring with ease.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const Spacer(flex: 3),
              
              // NÚT BẤM VÀO MÀN HÌNH CHÍNH
              _buildPrimaryButton("Get Started", () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()), // HomePage từ man_hinh_chinh.dart
                  (route) => false, // Xóa hết các trang trước đó trong stack
                );
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _buildPrimaryButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3D5AFE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}