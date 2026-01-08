import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:do_an_iot/pages/man_hinh_chinh.dart';
import 'package:do_an_iot/pages/login_view.dart';
import 'package:do_an_iot/pages/success_view.dart';
import 'package:do_an_iot/pages/setup_profile_view.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  // bool _isSuccess = false;
  bool _obscurePassword = true;
  bool _agreeToTerms = true;

  // --- CÁC THÔNG SỐ KHOẢNG CÁCH DỄ ĐIỀU CHỈNH ---
  // final double _paddingHorizontal = 24.0;
  // final double _spaceTitleToContent = 30.0;
  // final double _spaceLabelToField = 8.0;
  // final double _spaceBetweenFields = 16.0;
  // final double _spaceSocialToButton = 32.0;

  // // --- KHOẢNG CÁCH BẠN CẦN LƯU Ý ---
  // final double _spaceBeforeSignIn = 24.0;

  // // [KHÔNG SỬA] Khoảng cách đổ lên (Từ Sign in xuống thanh "or")
  // final double _spaceAfterSignIn = 40.0;

  // // [ĐƯỢC SỬA] Khoảng cách đổ xuống (Từ thanh "or" xuống các nút Social)
  // final double _spaceOrToSocial = 20.0;
  final double _paddingHorizontal = 24.0;
  final double _spaceTitleToContent = 15.0; // Giảm từ 30 xuống 15
  final double _spaceLabelToField = 6.0;   // Giảm từ 8 xuống 6
  final double _spaceBetweenFields = 12.0; // Giảm từ 16 xuống 12
  final double _spaceBeforeSignIn = 15.0;  // Giảm từ 24 xuống 15
  final double _spaceAfterSignIn = 20.0;   // Giảm từ 40 xuống 20
  final double _spaceOrToSocial = 10.0;    // Giảm từ 20 xuống 10

  void _handleSignInLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        // Giả lập chờ 3 giây rồi chuyển trang
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            Navigator.pop(context); // Đóng hộp thoại loading

            // CHUYỂN SANG FILE SUCCESS_VIEW.DART
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SetupProfileView()),
            );
          }
        });

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  color: Color(0xFF3D5AFE),
                  strokeWidth: 5,
                ),
                const SizedBox(height: 20),
                Text(
                  "Sign up...",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          false, // Giữ nguyên để bàn phím không làm hỏng layout
      backgroundColor: Colors.white,
      body: SafeArea(
        // Không dùng AnimatedSwitcher nữa vì sẽ chuyển sang file khác
        child: _buildSignUpMainUI(),
      ),
    );
  }

  Widget _buildSignUpMainUI() {
    return Padding(
      // Đã bỏ SingleChildScrollView để không cho cuộn
      padding: EdgeInsets.symmetric(horizontal: _paddingHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),

          // --- TRONG signup_view.dart ---
          IconButton(
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              // Kiểm tra nếu có thể quay lại (tức là trang Onboarding vẫn đang chờ bên dưới)
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
          ),
          const SizedBox(height: 10),
          Text(
            "Join Smartify Today 👤",
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Join Smartify, Your Gateway to Smart Living.",
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
          ),

          SizedBox(height: _spaceTitleToContent),

          // EMAIL
          Text(
            "Email",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: _spaceLabelToField),
          _buildTextField(
            hint: "andrew.ainsley@yourdomain.com",
            icon: Icons.email_outlined,
          ),

          SizedBox(height: _spaceBetweenFields),

          // PASSWORD
          Text(
            "Password",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: _spaceLabelToField),
          _buildTextField(
            hint: "••••••••••••••",
            icon: Icons.lock_outline,
            isPassword: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),

          const SizedBox(height: 12),

          // CHECKBOX
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _agreeToTerms,
                  onChanged: (value) => setState(() => _agreeToTerms = value!),
                  activeColor: const Color(0xFF3D5AFE),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "I agree to Smartify Terms & Conditions.",
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
              ),
            ],
          ),

          SizedBox(height: _spaceBeforeSignIn),

          Center(
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginView()),
              ),
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.poppins(color: Colors.black, fontSize: 14),
                  children: [
                    const TextSpan(text: "Already have an account? "),
                    TextSpan(
                      text: "Sign in",
                      style: const TextStyle(
                        color: Color(0xFF3D5AFE),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(height: _spaceAfterSignIn), // Đổ lên: Giữ nguyên

          _buildDivider(),

          SizedBox(
            height: _spaceOrToSocial,
          ), // Đổ xuống: Bạn có thể sửa biến này

          _buildSocialButton(
            "Continue with Google",
            "assets/google.png", // Thay đổi ở đây
          ),

                    _buildSocialButton(
            "Continue with Apple",
            "assets/apple.png", // Thay đổi ở đây
          ),

                    _buildSocialButton(
            "Continue with Facebook",
            "assets/facebook.png", // Thay đổi ở đây
          ),

          const Spacer(), // Tự động đẩy nút Sign Up xuống cuối màn hình hợp lý hơn

          _buildPrimaryButton("Sign up", _handleSignInLoading),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    required IconData icon,
    bool isPassword = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.black87),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF8F9FB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
      ),
    );
  }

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

  // Widget _buildSocialButton(String label, IconData icon, Color iconColor) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 12),
  //     child: OutlinedButton(
  //       onPressed: () {},
  //       style: OutlinedButton.styleFrom(
  //         minimumSize: const Size(double.infinity, 54),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(16),
  //         ),
  //         side: BorderSide(color: Colors.grey.shade200),
  //       ),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Icon(icon, color: iconColor, size: 24),
  //           const SizedBox(width: 10),
  //           Text(
  //             label,
  //             style: GoogleFonts.poppins(
  //               color: Colors.black,
  //               fontSize: 15,
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  Widget _buildSocialButton(String title, String assetPath) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    width: double.infinity,
    child: OutlinedButton(
      onPressed: () {
        // Xử lý đăng nhập Google
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: BorderSide(color: Colors.grey.shade200),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Hiển thị ảnh logo từ Assets
          Image.asset(
            assetPath,
            height: 24, // Kích thước vừa vặn với dòng chữ
            width: 24,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildDivider() => Row(
    children: [
      Expanded(child: Divider(color: Colors.grey[300])),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text("or", style: TextStyle(color: Colors.grey[500])),
      ),
      Expanded(child: Divider(color: Colors.grey[300])),
    ],
  );
}
