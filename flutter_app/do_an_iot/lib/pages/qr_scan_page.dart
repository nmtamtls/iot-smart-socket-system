// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// // Import trang đích của bạn
// import 'device_connected_page.dart'; 

// class QRScanPage extends StatelessWidget {
//   const QRScanPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Quét mã kết nối'),
//         backgroundColor: const Color.fromARGB(255, 38, 54, 44),
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: MobileScanner(
//         controller: MobileScannerController(
//           detectionSpeed: DetectionSpeed.noDuplicates,
//           facing: CameraFacing.back,
//         ),
//         onDetect: (capture) {
//           final List<Barcode> barcodes = capture.barcodes;
//           if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
//             final String code = barcodes.first.rawValue!;

//             try {
//               // 1. Giải mã JSON
//               final Map<String, dynamic> data = jsonDecode(code);

//               // 2. Kiểm tra tính hợp lệ của mã QR (đúng ID và Secret)
//               if (data['device_id'] == "ESP32_01" && 
//                   data['secret'] == "MINH_TAM_HUU_PHAT") {
                
//                 // --- THÀNH CÔNG: CHUYỂN TRANG ---
//                 // Xóa tham số deviceId ở đây vì class DeviceConnectedPage của bạn 
//                 // đang để Constructor mặc định: const DeviceConnectedPage({super.key});
//                 Navigator.pushReplacement(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => const DeviceConnectedPage(),
//                   ),
//                 );
//               } else {
//                 _showError(context, "❌ Thiết bị không hợp lệ!");
//               }
//             } catch (e) {
//               _showError(context, "❌ Định dạng mã QR không đúng!");
//             }
//           }
//         },
//       ),
//     );
//   }

//   // Hàm hiển thị thông báo lỗi
//   void _showError(BuildContext context, String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.redAccent,
//         duration: const Duration(seconds: 2),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'device_connected_page.dart';

class QRScanPage extends StatefulWidget {
  const QRScanPage({super.key});

  @override
  State<QRScanPage> createState() => _QRScanPageState();
}

class _QRScanPageState extends State<QRScanPage> {
  // 1. Khởi tạo controller để quản lý camera
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  bool _isNavigating = false; // Biến cờ ngăn chặn quét trùng lặp gây crash

  @override
  void dispose() {
    _controller.dispose(); // QUAN TRỌNG: Giải phóng camera khi thoát trang
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét mã kết nối'),
        backgroundColor: const Color.fromARGB(255, 38, 54, 44),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              if (_isNavigating) return; // Nếu đang chuyển trang thì bỏ qua

              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                final String code = barcodes.first.rawValue!;

                try {
                  final Map<String, dynamic> data = jsonDecode(code);

                  if (data['device_id'] == "ESP32_01" &&
                      data['secret'] == "MINH_TAM_HUU_PHAT") {
                    
                    setState(() => _isNavigating = true); // Khóa quét
                    _controller.stop(); // Dừng camera ngay lập tức

                    // --- THÀNH CÔNG: CHUYỂN TRANG ---
                    // Dùng pushReplacement để xóa trang quét QR khỏi lịch sử
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DeviceConnectedPage(),
                      ),
                    );
                  } else {
                    _showError(context, "❌ Thiết bị không hợp lệ!");
                  }
                } catch (e) {
                  _showError(context, "❌ Định dạng mã QR không đúng!");
                }
              }
            },
          ),
          // Thêm một khung ngắm (Overlay) để người dùng dễ căn chỉnh
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            // Hiệu ứng 4 góc cho khung quét
            _buildCorner(0, 0, top: 0, left: 0),
            _buildCorner(1, 0, top: 0, right: 0),
            _buildCorner(0, 1, bottom: 0, left: 0),
            _buildCorner(1, 1, bottom: 0, right: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildCorner(int qX, int qY, {double? top, double? left, double? right, double? bottom}) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          border: Border(
            top: top != null ? const BorderSide(color: Color(0xFF5C7CFA), width: 4) : BorderSide.none,
            left: left != null ? const BorderSide(color: Color(0xFF5C7CFA), width: 4) : BorderSide.none,
            right: right != null ? const BorderSide(color: Color(0xFF5C7CFA), width: 4) : BorderSide.none,
            bottom: bottom != null ? const BorderSide(color: Color(0xFF5C7CFA), width: 4) : BorderSide.none,
          ),
        ),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars(); // Xóa các thông báo cũ
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 50, left: 20, right: 20),
      ),
    );
  }
}