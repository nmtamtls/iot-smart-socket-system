import 'package:do_an_iot/pages/man_hinh_chinh.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_view.dart';
import 'signup_view.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      "image": "assets/intro1.png",
      "title": "Empower Your Home,\nSimplify Your Life",
      "desc":
          "Transform your living space into a smarter, more connected home with Smartify. All at your fingertips.",
    },
    {
      "image": "assets/intro2.png",
      "title": "Effortless Control,\nAutomate, & Secure",
      "desc":
          "Smartify empowers you to control your devices, & automate your routines. Embrace a world where your home adapts to your needs.",
    },
    {
      "image": "assets/intro3.png",
      "title": "Efficiency that Saves,\nComfort that Lasts.",
      "desc":
          "Take control of your home's energy usage, set preferences, and enjoy a space that adapts to your needs while saving power.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (value) => setState(() => _currentPage = value),
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              return Image.asset(
                _onboardingData[index]["image"]!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              );
            },
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: BottomCurveClipper(),
              child: Container(
                height:
                    screenHeight * 0.52, // Tăng nhẹ để chứa chữ thoải mái hơn
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 25,
            right: 25,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _onboardingData[_currentPage]["title"]!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F1F1F),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 15),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    _onboardingData[_currentPage]["desc"]!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                _buildPageIndicator(),
                const SizedBox(height: 30),
                _currentPage == _onboardingData.length - 1
                    ? _buildGetStartedButton()
                    : _buildNavigationButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_onboardingData.length, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: _currentPage == index ? 24 : 8,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? const Color(0xFF4C6EF5)
                : Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        Expanded(
          child: _buttonTemplate(
            "Skip",
            const Color(0xFFF1F4FF),
            const Color(0xFF4C6EF5),
            () {
              _showLoginOptions(context);
            },
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buttonTemplate(
            "Continue",
            const Color(0xFF4C6EF5),
            Colors.white,
            () {
              _pageController.nextPage(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGetStartedButton() {
    return _buttonTemplate(
      "Let's Get Started",
      const Color(0xFF4C6EF5),
      Colors.white,
      () {
        _showLoginOptions(context);
      },
    );
  }

  // Hàm tạo nút bấm chung để code gọn hơn
  Widget _buttonTemplate(
    String text,
    Color bg,
    Color textColor,
    VoidCallback onTap,
  ) {
    return SizedBox(
      height: 55,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  // --- PHẦN BỔ SUNG: LET'S GET STARTED BOTTOM SHEET ---
  // void _showLoginOptions(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.white,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
  //     ),
  //     builder: (context) {
  //       return Container(
  //         padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
  //         width: double.infinity,
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             // Logo icon
  //             Container(
  //               height: 60,
  //               width: 60,
  //               decoration: BoxDecoration(
  //                 color: const Color(0xFF4C6EF5),
  //                 borderRadius: BorderRadius.circular(15),
  //               ),
  //               child: const Icon(Icons.wifi_tethering, color: Colors.white, size: 35),
  //             ),
  //             const SizedBox(height: 20),
  //             Text(
  //               "Let's Get Started!",
  //               style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold),
  //             ),
  //             const SizedBox(height: 10),
  //             Text(
  //               "Let's dive in into your account",
  //               style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
  //             ),
  //             const SizedBox(height: 30),
  //             // Các nút mạng xã hội
  //             _socialButton("Continue with Google", Icons.g_mobiledata),
  //             _socialButton("Continue with Apple", Icons.apple),
  //             _socialButton("Continue with Facebook", Icons.facebook),
  //             _socialButton("Continue with Twitter", Icons.flutter_dash),
  //             const SizedBox(height: 30),
  //             // Hai nút chính
  //             _buttonTemplate("Sign up", const Color(0xFF4C6EF5), Colors.white, () {}),
  //             const SizedBox(height: 10),
  //             _buttonTemplate("Sign in", const Color(0xFFF1F4FF), const Color(0xFF4C6EF5), () {}),
  //             const SizedBox(height: 20),
  //             Text(
  //               "Privacy Policy  •  Terms of Service",
  //               style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
  void _showLoginOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Cho phép chiếm toàn bộ màn hình
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
      ),
      builder: (context) {
        double fullHeight = MediaQuery.of(context).size.height;

        return Container(
          height: fullHeight,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),

                // Logo icon
                Container(
                  height: 70,
                  width: 70,
                  // decoration: BoxDecoration(
                  //   color: const Color(0xFF4C6EF5),
                  //   borderRadius: BorderRadius.circular(20),
                  // ),
                  child: Center(
                    // Thêm Center để ảnh nằm giữa Container
                    child: Image.asset(
                      'assets/wifi.png',
                      height: 100, // Thay thế cho size của Icon
                      width: 100,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                Text(
                  "Let's Get Started!",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Let's dive in into your account",
                  style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey),
                ),

                const SizedBox(height: 40),

                _socialButton("Continue with Google", "assets/google.png"),
                const SizedBox(height: 12),
                _socialButton("Continue with Apple", "assets/apple.png"),
                const SizedBox(height: 12),
                _socialButton("Continue with Facebook", "assets/facebook.png"),
                const SizedBox(height: 12),
                _socialButton("Continue with Twitter", "assets/twitter.png"),

                // Giả định bạn có file twitter.png
                const SizedBox(height: 40),

                // Tại nút Sign up
                _buttonTemplate(
                  "Sign up",
                  const Color(0xFF4C6EF5),
                  Colors.white,
                  () {
                    // CHỈ DÙNG Navigator.push (Không xóa stack)
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignUpView(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                _buttonTemplate(
                  "Sign in",
                  const Color(0xFFF1F4FF),
                  const Color(0xFF4C6EF5),
                  () {
                    // SỬA Ở ĐÂY: Dùng push để giữ lại cái bảng BottomSheet bên dưới
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginView(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),
                Text(
                  "Privacy Policy  •  Terms of Service",
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _socialButton(String text, String assetPath) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OutlinedButton(
        onPressed: () {
          // Xử lý sự kiện nhấn nút
        },
        style: OutlinedButton.styleFrom(
          // Giảm chiều cao từ 65 xuống 50 để tránh lỗi Overflow 16px
          minimumSize: const Size(double.infinity, 50),
          side: BorderSide(color: Colors.grey.shade200),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              25,
            ), // Bo tròn cân đối với chiều cao 50
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Thay thế Icon bằng Image.asset
            Image.asset(
              assetPath,
              height: 24, // Kích thước icon vừa vặn
              width: 24,
              fit: BoxFit.contain,
              // errorBuilder giúp app không bị treo nếu bạn quên chưa thêm ảnh vào assets
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.login, color: Colors.black, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              text,
              style: GoogleFonts.poppins(
                color: Colors.black,
                fontWeight: FontWeight.w500,
                fontSize:
                    14, // Giảm nhẹ size chữ để tiết kiệm diện tích chiều ngang
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, 0);
    var controlPoint = Offset(size.width / 2, 70);
    var endPoint = Offset(size.width, 0);
    path.quadraticBezierTo(
      controlPoint.dx,
      controlPoint.dy,
      endPoint.dx,
      endPoint.dy,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
