import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:do_an_iot/pages/splash_view.dart';
import 'pages/onboarding_page.dart';
// Bổ sung import service bạn đã tạo
import 'package:do_an_iot/services/websocket_service.dart';

void main() {
  // Đảm bảo các ràng buộc của Flutter đã được khởi tạo
  WidgetsFlutterBinding.ensureInitialized();

  // KHỞI TẠO KẾT NỐI WEBSOCKET
  // Thay thế bằng địa chỉ IP máy tính chạy Spring Boot của bạn
  // Ví dụ: "ws://192.168.1.10:8080/iot-ws"
  WebSocketService().connect("ws://10.74.96.136:8080/iot-ws");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IoT Smart Home',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        primaryColor: const Color(0xFF4C6EF5),

        // Đồng bộ font Poppins cho toàn bộ App
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
      ),

      // OnboardingPage là màn hình khởi đầu
      home: const SplashScreen(),
    );
  }
}
