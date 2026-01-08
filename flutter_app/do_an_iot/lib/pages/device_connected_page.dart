import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'relay_page.dart';
import 'qr_scan_page.dart';
import 'man_hinh_chinh.dart';

class DeviceConnectedPage extends StatefulWidget {
  const DeviceConnectedPage({super.key});

  @override
  State<DeviceConnectedPage> createState() => _DeviceConnectedPageState();
}

class _DeviceConnectedPageState extends State<DeviceConnectedPage> {
  String status = 'found';
  double progress = 0.0;
  Timer? _timer;
  int _dotCount = 0;

  void startConnectionProcess() {
    setState(() {
      status = 'connecting';
      progress = 0.0;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      setState(() {
        if (progress < 1.0) {
          progress += 0.01;
          if (timer.tick % 15 == 0) {
            _dotCount = (_dotCount + 1) % 4;
          }
        } else {
          _timer?.cancel();
          status = 'connected';
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isConnected = status == 'connected';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: isConnected
            ? const SizedBox.shrink()
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
        title: Text(
          isConnected ? "" : "Add Device",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Chỉ hiển thị nút QR nếu CHƯA kết nối
          if (!isConnected)
            IconButton(
              onPressed: () {},
              icon: Image.asset(
                'assets/scan.png',
                width: 26,
                height: 26,
                fit: BoxFit.contain,
                // color: Colors.black, // Mở comment nếu bạn muốn phủ màu đen lên ảnh (chỉ dùng cho ảnh icon đơn sắc)
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      // Bố cục Column cố định, không cuộn
      body: Column(
        children: [
          const SizedBox(height: 20),
          if (!isConnected) _buildTopTabs(),

          // Chỉ hiển thị text "Devices found" khi chưa kết nối xong
          if (!isConnected) ...[
            const SizedBox(height: 40),
            Text(
              "Devices found",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Sử dụng Expanded để bao bọc phần nội dung chính
          Expanded(child: _buildCurrentView()),

          _buildFooter(),
        ],
      ),
    );
  }
  // Widget build(BuildContext context) {
  //   bool isConnected = status == 'connected';

  //   return Scaffold(
  //     backgroundColor: Colors.white,
  //     appBar: AppBar(
  //       leading: isConnected
  //           ? const SizedBox.shrink()
  //           : IconButton(
  //               icon: const Icon(Icons.arrow_back, color: Colors.black),
  //               onPressed: () => Navigator.pop(context),
  //             ),
  //       title: Text(
  //         isConnected ? "" : "Add Device",
  //         style: GoogleFonts.poppins(
  //           color: Colors.black,
  //           // fontWeight: FontWeight.w600,
  //         ),
  //       ),
  //       centerTitle: true,
  //       backgroundColor: Colors.white,
  //       elevation: 0,
  //       actions: [
  //         IconButton(
  //           onPressed: () {},
  //           icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.black, size: 26),
  //         ),
  //         const SizedBox(width: 8),
  //       ],
  //     ),
  //     // Bố cục Column cố định, không cuộn
  //     body: Column(
  //       children: [
  //         const SizedBox(height: 20),
  //         if (!isConnected)
  //         _buildTopTabs(),
  //         const SizedBox(height: 40),
  //         Text("Devices found",
  //           style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
  //         ),
  //         const SizedBox(height: 15),
  //         // Sử dụng Expanded để bao bọc phần nội dung thay đổi giữa các trạng thái
  //         Expanded(child: _buildCurrentView()),
  //         _buildFooter(),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildCurrentView() {
    switch (status) {
      case 'connecting':
        return _buildConnectingView();
      case 'connected':
        return _buildConnectedView();
      default:
        return _buildFoundView();
    }
  }

  // --- VIEW ĐANG KẾT NỐI (Đã tối ưu để không bị tràn) ---
  // Widget _buildConnectingView() {
  //   String dots = "." * _dotCount;

  //   return Column(
  //     children: [
  //       const SizedBox(height: 10),
  //       _wifiWarning(),
  //       const SizedBox(height: 20),
  //       _deviceCheckTile(),

  //       // Dùng Flexible hoặc Spacer hợp lý để co giãn thay vì SizedBox cố định
  //       const Spacer(flex: 1),

  //       Stack(
  //         alignment: Alignment.center,
  //         children: [
  //           SizedBox(
  //             width: 220, // Giảm nhẹ từ 250 xuống 220 để tránh tràn
  //             height: 220,
  //             child: CircularProgressIndicator(
  //               value: progress,
  //               strokeWidth: 6,
  //               backgroundColor: Colors.grey.shade100,
  //               valueColor: const AlwaysStoppedAnimation<Color>(
  //                 Color(0xFF5C7CFA),
  //               ),
  //             ),
  //           ),
  //           const Icon(Icons.videocam_rounded, size: 80, color: Colors.black87),
  //         ],
  //       ),

  //       const SizedBox(height: 25),
  //       Text(
  //         "Connecting$dots",
  //         style: GoogleFonts.poppins(
  //           fontSize: 18,
  //           fontWeight: FontWeight.w500,
  //           color: Colors.grey.shade600,
  //         ),
  //       ),
  //       const SizedBox(height: 5),
  //       Text(
  //         "${(progress * 100).toInt()}%",
  //         style: GoogleFonts.poppins(
  //           fontSize: 48,
  //           fontWeight: FontWeight.bold,
  //           color: const Color(0xFF5C7CFA),
  //         ),
  //       ),
  //       const Spacer(flex: 2),
  //     ],
  //   );
  // }
  Widget _buildConnectingView() {
    String dots = "." * _dotCount;

    return Column(
      children: [
        const SizedBox(height: 10),
        _wifiWarning(),
        const SizedBox(height: 20),
        _deviceCheckTile(),

        const Spacer(flex: 1),

        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 220,
              height: 220,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                backgroundColor: Colors.grey.shade100,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF5C7CFA),
                ),
              ),
            ),
            // THAY ĐỔI Ở ĐÂY: Sử dụng Image.asset thay cho Icon
            Image.asset(
              'assets/camera.png',
              width: 160, // Điều chỉnh kích thước ảnh cho vừa vòng tròn
              height: 160,
              fit: BoxFit.contain,
              // errorBuilder: (context, error, stackTrace) => const Icon(
              //   Icons.videocam_rounded,
              //   size: 80,
              // ), // Hiện icon nếu lỗi đường dẫn ảnh
            ),
          ],
        ),

        const SizedBox(height: 25),
        Text(
          "Connecting$dots",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          "${(progress * 100).toInt()}%",
          style: GoogleFonts.poppins(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF5C7CFA),
          ),
        ),
        const Spacer(flex: 2),
      ],
    );
  }

  // --- CÁC VIEW KHÁC GIỮ NGUYÊN ---
  Widget _buildFoundView() {
    return Column(
      children: [
        const SizedBox(height: 10),
        _wifiWarning(),
        const SizedBox(height: 20),
        _deviceCheckTile(),
        const Spacer(),
        Image.asset('assets/camera.png', width: 220, height: 220),
        const Spacer(),
      ],
    );
  }

  Widget _buildConnectedView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircleAvatar(
          radius: 35,
          backgroundColor: Color(0xFF5C7CFA),
          child: Icon(Icons.check, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 20),
        Text(
          "Connected!",
          style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "You have connected to Smart V1 CCTV.",
          style: GoogleFonts.poppins(color: Colors.grey),
        ),
        const Spacer(),
        // const Icon(Icons.videocam_rounded, size: 150, color: Colors.black87),
        // Thay đoạn const Icon(Icons.videocam_rounded, size: 150...) bằng:
        Image.asset('assets/camera.png', width: 220, height: 220),
        const Spacer(),
      ],
    );
  }

  // --- HELPER WIDGETS ---
  Widget _buildTopTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 45,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTabItem("Nearby Devices", true),
          _buildTabItem("Add Manual", false),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, bool active) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF5C7CFA) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.black54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Tìm đến widget _buildFooter trong file DeviceConnectedPage của bạn và sửa như sau:
  Widget _buildFooter() {
    return Padding(
      // Tăng padding bottom từ 20 lên 40 hoặc 50 để đẩy footer lên cao
      padding: const EdgeInsets.fromLTRB(25, 0, 25, 50),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status != 'connected') ...[
            if (status == 'found')
              _largeButton("Connect", startConnectionProcess),
            const SizedBox(height: 15), // Tăng nhẹ khoảng cách
            const Text(
              "Can't find your devices?",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                "Learn more",
                style: TextStyle(
                  color: Color(0xFF5C7CFA),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: _outLineButton("Go to Homepage", () async {
                    final nav = Navigator.of(context);

                    // Kiểm tra an toàn trước khi thực hiện chuỗi pop
                    if (nav.canPop()) {
                      // Thực hiện pop liên tiếp một cách dứt khoát
                      // Pop trang hiện tại (DeviceConnectedPage)
                      nav.pop();

                      // Thêm một microtask để đảm bảo context vẫn ổn định
                      Future.microtask(() {
                        if (nav.canPop()) {
                          // Pop trang trung gian (AddDevicePage hoặc QRScanPage)
                          // Trả về true để ManHinhChinh có thể nhận kết quả nếu cần
                          nav.pop(true);
                        }
                      });
                    }
                  }),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _largeButton(
                    "Control Device",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RelayPage()),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Widget _buildFooter() {
  //   return Padding(
  //     padding: const EdgeInsets.fromLTRB(25, 0, 25, 20),
  //     child: Column(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         if (status != 'connected') ...[
  //           if (status == 'found')
  //             _largeButton("Connect", startConnectionProcess),
  //           const SizedBox(height: 10),
  //           const Text(
  //             "Can't find your devices?",
  //             style: TextStyle(color: Colors.grey, fontSize: 13),
  //           ),
  //           TextButton(
  //             onPressed: () {},
  //             child: const Text(
  //               "Learn more",
  //               style: TextStyle(
  //                 color: Color(0xFF5C7CFA),
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //         ] else
  //           Row(
  //             children: [
  //               // Expanded(
  //               //   child: _outLineButton("Go to Homepage", () {
  //               //     // Dùng pop 2 lần để thoát khỏi DeviceConnectedPage và AddDevicePage
  //               //     // Trả về true để báo cho HomePage biết là đã kết nối thành công
  //               //     Navigator.of(context)
  //               //       ..pop()
  //               //       ..pop(true);
  //               //   }),
  //               // ),
  //               Expanded(
  //                 child: _outLineButton("Go to Homepage", () async {
  //                   final nav = Navigator.of(context);

  //                   // Kiểm tra trang hiện tại có hợp lệ không
  //                   if (nav.canPop()) {
  //                     nav.pop(); // Đóng DeviceConnectedPage

  //                     // Đợi một nhịp ngắn để hệ thống cập nhật stack
  //                     await Future.delayed(Duration.zero);

  //                     if (nav.canPop()) {
  //                       nav.pop(
  //                         true,
  //                       ); // Đóng trang trung gian và trả về dữ liệu thành công
  //                     }
  //                   }
  //                 }),
  //               ),
  //               const SizedBox(width: 15),
  //               Expanded(
  //                 child: _largeButton(
  //                   "Control Device",
  //                   () => Navigator.push(
  //                     context,
  //                     MaterialPageRoute(builder: (_) => const RelayPage()),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //       ],
  //     ),
  //   );
  // }

  Widget _largeButton(String text, VoidCallback onPress) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B5BDB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        onPressed: onPress,
        child: Text(
          text,
          textAlign: TextAlign.center, // Căn giữa nếu chữ dài
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12, // <--- Chỉnh nhỏ lại ở đây (mặc định thường là 16)
          ),
        ),
      ),
    );
  }

  Widget _outLineButton(String text, VoidCallback onPress) {
    return SizedBox(
      height: 55,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFF1F3F5),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: onPress,
        child: Text(
          text,
          textAlign: TextAlign.center, // Căn giữa nếu chữ dài
          style: GoogleFonts.poppins(
            color: const Color(0xFF3B5BDB),
            fontWeight: FontWeight.bold,
            fontSize: 12, // <--- Chỉnh nhỏ lại ở đây
          ),
        ),
      ),
    );
  }

  Widget _deviceCheckTile() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle, color: Color(0xFF5C7CFA), size: 22),
        const SizedBox(width: 8),
        Text(
          "Smart V1 CCTV",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 17),
        ),
      ],
    );
  }

  Widget _wifiWarning() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.wifi, size: 14, color: Color(0xFF5C7CFA)),
          SizedBox(width: 5),
          Icon(Icons.bluetooth, size: 14, color: Color(0xFF5C7CFA)),
          SizedBox(width: 8),
          Text(
            "Turn on Wifi & Bluetooth",
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// //
