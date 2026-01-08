import 'dart:async';
import 'package:do_an_iot/pages/man_hinh_chinh.dart';
import 'package:do_an_iot/pages/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:do_an_iot/pages/success_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // --- Các biến quản lý trạng thái ---
  final List<String> _otpCode = ["", "", "", ""];
  bool _rememberMe = false;
  bool _isSuccess = false;
  bool _isResetPassSuccess = false;
  bool _isAllSet = false; // Thêm biến này vào trong _LoginViewState

  bool _obscurePassword = true;
  bool _obscureNewPass = true;
  bool _obscureConfirmPass = true;

  bool _showForgotPassword = false;
  bool _showOTP = false;
  bool _showResetPassword = false;

  int _resendCodeTimer = 56;
  Timer? _timer;

  // --- Logic xử lý Sign In ---
  // void _handleSignInLoading() {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       Future.delayed(const Duration(seconds: 3), () {
  //         if (mounted) {
  //           Navigator.pop(context);
  //           setState(() {
  //             _isSuccess = true;
  //           });
  //         }
  //       });

  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(24),
  //         ),
  //         child: Padding(
  //           padding: const EdgeInsets.all(32),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               const CircularProgressIndicator(
  //                 color: Color(0xFF3D5AFE),
  //                 strokeWidth: 5,
  //               ),
  //               const SizedBox(height: 24),
  //               Text(
  //                 "Sign in...",
  //                 style: GoogleFonts.poppins(
  //                   fontSize: 18,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  void _handleSignInLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            // 1. Đóng vòng tròn loading (Dialog)
            Navigator.pop(context);

            // 2. CHUYỂN SANG FILE SuccessView
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SuccessView()),
            );
          }
        });

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  color: Color(0xFF3D5AFE),
                  strokeWidth: 5,
                ),
                const SizedBox(height: 24),
                Text(
                  "Sign in...",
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

  // --- Logic OTP & Timer ---
  void _startTimer() {
    _timer?.cancel(); // Hủy timer cũ nếu đang chạy
    _resendCodeTimer = 59;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCodeTimer == 0 || !_showOTP) {
        timer.cancel();
      } else {
        if (mounted) setState(() => _resendCodeTimer--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onKeyTap(String key) {
    setState(() {
      if (key == "⌫") {
        for (int i = _otpCode.length - 1; i >= 0; i--) {
          if (_otpCode[i].isNotEmpty) {
            _otpCode[i] = "";
            break;
          }
        }
      } else if (key != "*" && key != "⌫") {
        for (int i = 0; i < _otpCode.length; i++) {
          if (_otpCode[i].isEmpty) {
            _otpCode[i] = key;
            if (i == 3) {
              Future.delayed(const Duration(milliseconds: 250), () {
                setState(() => _showResetPassword = true);
              });
            }
            break;
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 100),
        child: _buildCurrentUI(),
      ),
    );
  }

  Widget _buildCurrentUI() {
    if (_isAllSet) return _buildAllSetUI();
    // if (_isSuccess) return _buildWellDoneUI();
    if (_showResetPassword) return _buildResetPasswordUI();
    if (_showOTP) return _buildOTPUI();
    if (_showForgotPassword) return _buildForgotPasswordUI();
    return _buildLoginMainUI();
  }

  // --- 1. GIAO DIỆN ĐĂNG NHẬP CHÍNH ---
  Widget _buildLoginMainUI() {
    return Scaffold(
      key: const ValueKey("login"),
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            // Dùng pop để gỡ bỏ lớp LoginView,
            // lớp BottomSheet bên dưới sẽ tự động hiện lại.
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text(
              "Welcome Back! 👋",
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Your Smart Home, Your Rules.",
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            _buildLabel("Email"),
            _buildTextField(hint: "Email", icon: Icons.email_outlined),
            const SizedBox(height: 20),
            _buildLabel("Password"),
            _buildTextField(
              hint: "Password",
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
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: _rememberMe,
                        onChanged: (value) =>
                            setState(() => _rememberMe = value!),
                        activeColor: const Color(0xFF3D5AFE),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Remember me",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => setState(() => _showForgotPassword = true),
                  child: const Text(
                    "Forgot Password?",
                    style: TextStyle(
                      color: Color(0xFF3D5AFE),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDivider(),
            const SizedBox(height: 24),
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
            const SizedBox(height: 10),
            _buildPrimaryButton("Sign in", _handleSignInLoading),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- 2. GIAO DIỆN QUÊN MẬT KHẨU ---
  Widget _buildForgotPasswordUI() {
    return Scaffold(
      key: const ValueKey("forgot"),
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => setState(() => _showForgotPassword = false),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Forgot Your Password? 🔑",
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "We've got you covered. Enter your registered email to reset your password.",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            _buildLabel("Your Registered Email"),
            _buildTextField(
              hint: "Email",
              icon: Icons.email_outlined,
              controller: TextEditingController(
                text: "andrew.ainsley@yourdomain.com",
              ),
            ),
            const Spacer(),
            _buildPrimaryButton("Send OTP Code", () {
              setState(() => _showOTP = true);
              _startTimer();
            }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- 3. GIAO DIỆN NHẬP OTP (ĐÃ SỬA) ---
  Widget _buildOTPUI() {
    return Scaffold(
      key: const ValueKey("otp"),
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => setState(() => _showOTP = false),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Enter OTP Code 🔐",
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Please check your email inbox for a message from Smartify. Enter the one-time verification code below.",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          // Hiển thị các ô OTP
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              String char = _otpCode[index];
              // Ô đang được chờ nhập sẽ có viền xanh
              int firstEmptyIndex = _otpCode.indexOf("");
              bool isFocused = index == firstEmptyIndex;
              // Trường hợp đã nhập đủ 4 số
              if (firstEmptyIndex == -1 && index == 3) isFocused = true;

              return _buildOTPBox(char, isFocused);
            }),
          ),

          const SizedBox(height: 40),

          // Bộ đếm ngược
          RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(color: Colors.grey[700], fontSize: 14),
              children: [
                const TextSpan(text: "You can resend the code in "),
                TextSpan(
                  text: _resendCodeTimer.toString(),
                  style: const TextStyle(
                    color: Color(0xFF3D5AFE),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const TextSpan(text: " seconds"),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _resendCodeTimer == 0 ? () => _startTimer() : null,
            child: Text(
              "Resend code",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: _resendCodeTimer == 0
                    ? const Color(0xFF3D5AFE)
                    : Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const Spacer(),
          _buildNumericKeyboard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // --- 4. GIAO DIỆN ĐỔI MẬT KHẨU MỚI ---
  Widget _buildResetPasswordUI() {
    return Scaffold(
      key: const ValueKey("reset"),
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => setState(() => _showResetPassword = false),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tiêu đề khớp với ảnh thiết kế
            Text(
              "Secure Your Account 🔒",
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Đoạn mô tả bổ sung theo thiết kế
            Text(
              "Almost there! Create a new password for your Smartify account to keep it secure. Remember to choose a strong and unique password.",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // Trường nhập mật khẩu mới
            _buildLabel("New Password"),
            _buildTextField(
              hint: "New Password",
              icon: Icons.lock_outline,
              isPassword: _obscureNewPass,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNewPass
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscureNewPass = !_obscureNewPass),
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),

            // Trường xác nhận mật khẩu
            _buildLabel("Confirm New Password"),
            _buildTextField(
              hint: "Confirm New Password",
              icon: Icons.lock_outline,
              isPassword: _obscureConfirmPass,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPass
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirmPass = !_obscureConfirmPass),
                color: Colors.grey,
              ),
            ),

            const Spacer(),
            // Nút lưu mật khẩu
            // _buildPrimaryButton("Save New Password", () {
            //   setState(() {
            //     _isSuccess = true;
            //     _isResetPassSuccess = true; // Đánh dấu là đổi pass thành công
            //   });
            // }),
            // Tìm đến đoạn này trong _buildResetPasswordUI và sửa lại:
            _buildPrimaryButton("Save New Password", () {
              setState(() {
                _isAllSet = true; // Chuyển sang màn hình "You're All Set!"
              });
            }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- 6. GIAO DIỆN HOÀN TẤT ĐỔI MẬT KHẨU (ALL SET) ---
  Widget _buildAllSetUI() {
    return Scaffold(
      key: const ValueKey("all_set"),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Icon minh họa (Điện thoại với icon người dùng)
              Center(
                child: Container(
                  width: 180,
                  height: 180,
                  // decoration: BoxDecoration(
                  //   color: const Color(0xFF3D5AFE).withOpacity(0.1),
                  //   shape: BoxShape.circle,
                  // ),
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Thay thế toàn bộ Container và Icon cũ bằng Image.asset
                        Image.asset(
                          'assets/allset.png',
                          width: 160, // Bạn có thể điều chỉnh kích thước tùy ý
                          height: 160,
                          fit: BoxFit
                              .contain, // Đảm bảo hình ảnh không bị bóp méo
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Tiêu đề
              Text(
                "You're All Set!",
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              // Nội dung mô tả
              Text(
                "Your password has been successfully changed.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const Spacer(flex: 3),
              // Nút quay về trang chủ
              _buildPrimaryButton("Go to Homepage", () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                  (route) => false,
                );
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --- 5. GIAO DIỆN THÀNH CÔNG (WELL DONE) ---
  // Widget _buildWellDoneUI() {
  //   return Scaffold(
  //     key: const ValueKey("well_done"),
  //     backgroundColor: Colors.white,
  //     body: SafeArea(
  //       child: Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 24),
  //         child: Column(
  //           children: [
  //             Align(
  //               alignment: Alignment.topLeft,
  //               child: Padding(
  //                 padding: const EdgeInsets.only(top: 10),
  //                 child: IconButton(
  //                   icon: const Icon(
  //                     Icons.close,
  //                     size: 28,
  //                     color: Colors.black87,
  //                   ),
  //                   onPressed: () => setState(() => _isSuccess = false),
  //                 ),
  //               ),
  //             ),
  //             const Spacer(flex: 2),
  //             Center(
  //               child: SizedBox(
  //                 height: 200,
  //                 width: 200,
  //                 child: Stack(
  //                   alignment: Alignment.center,
  //                   children: [
  //                     Container(
  //                       height: 100,
  //                       width: 100,
  //                       decoration: const BoxDecoration(
  //                         color: Color(0xFF3D5AFE),
  //                         shape: BoxShape.circle,
  //                       ),
  //                       child: const Icon(
  //                         Icons.check,
  //                         size: 50,
  //                         color: Colors.white,
  //                       ),
  //                     ),
  //                     Positioned(
  //                       top: 20,
  //                       left: 40,
  //                       child: _buildDot(12, const Color(0xFF3D5AFE)),
  //                     ),
  //                     Positioned(
  //                       top: 10,
  //                       right: 80,
  //                       child: _buildDot(
  //                         4,
  //                         const Color(0xFF3D5AFE).withOpacity(0.5),
  //                       ),
  //                     ),
  //                     Positioned(
  //                       top: 80,
  //                       right: 10,
  //                       child: _buildDot(10, const Color(0xFF3D5AFE)),
  //                     ),
  //                     Positioned(
  //                       bottom: 40,
  //                       right: 40,
  //                       child: _buildDot(
  //                         5,
  //                         const Color(0xFF3D5AFE).withOpacity(0.4),
  //                       ),
  //                     ),
  //                     Positioned(
  //                       bottom: 70,
  //                       left: 15,
  //                       child: _buildDot(7, const Color(0xFF3D5AFE)),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //             const SizedBox(height: 40),
  //             Text(
  //               "Well Done!",
  //               style: GoogleFonts.poppins(
  //                 fontSize: 32,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             const SizedBox(height: 16),
  //             Text(
  //               "Congratulations! Your home is now a Smartify haven. Start exploring with ease.",
  //               textAlign: TextAlign.center,
  //               style: GoogleFonts.poppins(
  //                 fontSize: 16,
  //                 color: Colors.grey[600],
  //                 height: 1.5,
  //               ),
  //             ),
  //             const Spacer(flex: 3),
  //             _buildPrimaryButton("Get Started", () {
  //               Navigator.pushAndRemoveUntil(
  //                 context,
  //                 MaterialPageRoute(builder: (context) => const HomePage()),
  //                 (route) => false,
  //               );
  //             }),
  //             const SizedBox(height: 20),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // // --- HELPER WIDGETS ---
  // Widget _buildDot(double size, Color color) => Container(
  //   width: size,
  //   height: size,
  //   decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  // );

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );

  Widget _buildTextField({
    required String hint,
    required IconData icon,
    bool isPassword = false,
    Widget? suffixIcon,
    TextEditingController? controller,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.black87),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF5F6FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3D5AFE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() => Row(
    children: [
      Expanded(child: Divider(color: Colors.grey[300])),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Text("or", style: TextStyle(color: Colors.grey)),
      ),
      Expanded(child: Divider(color: Colors.grey[300])),
    ],
  );

  // Widget _buildSocialButton(String label, IconData icon, Color iconColor) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 12),
  //     child: OutlinedButton.icon(
  //       onPressed: () {},
  //       icon: Icon(icon, color: iconColor, size: 28),
  //       label: Text(
  //         label,
  //         style: const TextStyle(
  //           color: Colors.black,
  //           fontWeight: FontWeight.w600,
  //         ),
  //       ),
  //       style: OutlinedButton.styleFrom(
  //         minimumSize: const Size(double.infinity, 56),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(16),
  //         ),
  //         side: BorderSide(color: Colors.grey.shade200),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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

  // Cập nhật Box OTP: Bỏ viền, chỉ hiện khi isFocused
  Widget _buildOTPBox(String value, bool isFocused) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFocused ? const Color(0xFF3D5AFE) : Colors.transparent,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildNumericKeyboard() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          _buildKeyboardRow(["1", "2", "3"]),
          _buildKeyboardRow(["4", "5", "6"]),
          _buildKeyboardRow(["7", "8", "9"]),
          _buildKeyboardRow(["*", "0", "⌫"]),
        ],
      ),
    );
  }

  Widget _buildKeyboardRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys
          .map(
            (key) => Expanded(
              child: InkWell(
                onTap: () => _onKeyTap(key),
                child: SizedBox(
                  height: 60,
                  child: Center(
                    child: Text(
                      key,
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
