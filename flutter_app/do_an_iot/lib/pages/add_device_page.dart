import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'device_connected_page.dart';
import 'qr_scan_page.dart';
import '../services/relay_service.dart';

const String SPRING_BASE_URL = "http://10.74.96.136:8080";
// const String SPRING_BASE_URL = "http://192.168.1.83:8080";

class AddDevicePage extends StatefulWidget {
  final bool startWithManual;
  const AddDevicePage({super.key, this.startWithManual = false});

  @override
  State<AddDevicePage> createState() => _AddDevicePageState();
}

class _AddDevicePageState extends State<AddDevicePage>
    with TickerProviderStateMixin {
  late AnimationController _radarController;
  late AnimationController _foundDeviceController;
  bool _foundDevices = false;
  bool _scanning = true;

  late bool _isNearbyMode;
  String _activeCategory = "Popular";

  @override
  void initState() {
    super.initState();
    _isNearbyMode = !widget.startWithManual;

    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();

    _foundDeviceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    if (_isNearbyMode) {
      _scanDevice();
    } else {
      _scanning = false;
    }
  }

  // --- DATA LIST MANUAL ---
  final List<Map<String, String>> _manualDevices = [
    {"name": "Smart V1 CCTV", "icon": "camera", "cat": "Camera"},
    {"name": "Smart Webcam", "icon": "videocam", "cat": "Camera"},
    {"name": "Smart V2 CCTV", "icon": "security", "cat": "Camera"},
    {"name": "Smart Lamp", "icon": "lightbulb", "cat": "Lightning"},
    {"name": "Stereo Speaker", "icon": "speaker", "cat": "Electrical"},
    {"name": "Router", "icon": "router", "cat": "Electrical"},
  ];

  Future<bool> checkEspOnline() async {
    try {
      final res = await http
          .get(Uri.parse('$SPRING_BASE_URL/devices/ping'))
          .timeout(const Duration(seconds: 2));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void _scanDevice() async {
    setState(() {
      _scanning = true;
      _foundDevices = false;
      _foundDeviceController.reset();
    });
    await Future.delayed(const Duration(seconds: 3));
    final found = await checkEspOnline();
    if (!mounted) return;
    setState(() {
      _foundDevices = found;
      _scanning = false;
    });
    if (found) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _foundDeviceController.forward();
      });
    }
  }

  @override
  void dispose() {
    _radarController.dispose();
    _foundDeviceController.dispose();
    super.dispose();
  }

  Future<void> _goToQRScan(BuildContext context) async {
    final String? scannedCode = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScanPage()),
    );

    if (scannedCode != null && mounted) {
      _processScannedDevice(scannedCode);
    }
  }

  void _processScannedDevice(String code) {
    RelayService.sendPayload("QR_SUCCESS:$code");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Đã nhận diện thiết bị: $code"),
        backgroundColor: Colors.green,
      ),
    );

    // Trả về true để HomePage biết đã thêm thiết bị thành công và cập nhật UI
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Add Device",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        // actions: [
        //   IconButton(
        //     onPressed: () => _goToQRScan(context),
        //     icon: const Icon(
        //       Icons.qr_code_scanner_rounded,
        //       color: Colors.black,
        //       size: 26,
        //     ),
        //   ),
        //   const SizedBox(width: 8),
        // ],
        actions: [
          IconButton(
            onPressed: () => _goToQRScan(context),
            // Thay thế icon hệ thống bằng file ảnh assets/scan.png
            icon: Image.asset(
              'assets/scan.png',
              width: 26,
              height: 26,
              fit: BoxFit.contain,
              // Nếu ảnh của bạn là dạng icon đơn sắc và muốn đổi màu sang đen:
              // color: Colors.black,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          _buildTopTabs(),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(
                milliseconds: 250,
              ), // Tốc độ chuyển cực nhanh
              switchInCurve: Curves.easeOutQuad,
              switchOutCurve: Curves.easeInQuad,
              transitionBuilder: (Widget child, Animation<double> animation) {
                // Hiệu ứng trượt nhẹ kết hợp Fade
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0.0), // Trượt vào nhẹ từ phải
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _isNearbyMode
                  ? Container(
                      key: const ValueKey(1),
                      child: _buildNearbyContent(),
                    )
                  : Container(
                      key: const ValueKey(2),
                      child: _buildManualContent(),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // --- GIỮ NGUYÊN THANH TAB CỦA BẠN ---
  Widget _buildTopTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 50,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          _buildTab("Nearby Devices", _isNearbyMode, () {
            if (!_isNearbyMode) {
              setState(() => _isNearbyMode = true);
              _scanDevice();
            }
          }),
          _buildTab("Add Manual", !_isNearbyMode, () {
            if (_isNearbyMode) {
              setState(() => _isNearbyMode = false);
            }
          }),
        ],
      ),
    );
  }

  Widget _buildTab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 200,
          ), // Hiệu ứng đổi màu tab nhanh
          height: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF5C7CFA) : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // --- CÁC PHẦN CONTENT DƯỚI GIỮ NGUYÊN ---
  Widget _buildNearbyContent() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Text(
          _scanning
              ? "Looking for nearby devices..."
              : (_foundDevices ? "Devices found" : "Not found devices"),
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 15),
        _buildWifiTip(),
        const Spacer(),
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              _buildRadarCircle(0),
              _buildRadarCircle(0.33),
              _buildRadarCircle(0.66),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                  image: const DecorationImage(
                    image: AssetImage(
                      "assets/TxQlITR2_400x400.png",
                    ), // Thay bằng đường dẫn file của bạn
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (!_scanning && _foundDevices)
                ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _foundDeviceController,
                    curve: Curves.elasticOut,
                  ),
                  child: _buildFoundItem(),
                ),
            ],
          ),
        ),
        const Spacer(),
        _buildFooterButtons(),
      ],
    );
  }

  Widget _buildManualContent() {
    return Column(
      children: [
        const SizedBox(height: 20),
        _buildCategoryList(),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(25),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 0.85,
            ),
            itemCount: _manualDevices.length,
            itemBuilder: (context, index) {
              final device = _manualDevices[index];
              return _buildManualItem(device['name']!, device['icon']!);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryList() {
    final cats = ["Popular", "Lightning", "Camera", "Electrical"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: cats.map((c) {
          bool isSelected = _activeCategory == c;
          return GestureDetector(
            onTap: () => setState(() => _activeCategory = c),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF5C7CFA) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.grey.shade200,
                ),
              ),
              child: Text(
                c,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Widget _buildManualItem(String name, String icon) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: const Color(0xFFF8F9FA),
  //       borderRadius: BorderRadius.circular(20),
  //     ),
  //     child: Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       // children: [
  //       //   Icon(_getIconData(icon), size: 50, color: const Color(0xFF5C7CFA)),
  //       //   const SizedBox(height: 15),
  //       //   Text(
  //       //     name,
  //       //     style: GoogleFonts.poppins(
  //       //       fontSize: 14,
  //       //       fontWeight: FontWeight.w500,
  //       //     ),
  //       //   ),
  //       // ],
  //       children: [
  //         // Thay thế Icon cũ bằng Image.asset
  //         Image.asset(
  //           _getIconPath(icon), // Gọi hàm lấy đường dẫn file ảnh
  //           width: 140,
  //           height: 140,
  //           fit: BoxFit.contain,
  //           // color: const Color(0xFF5C7CFA), // Mở ra nếu bạn muốn phủ màu xanh lên icon ảnh
  //         ),
  //         const SizedBox(height: 15),
  //         Text(
  //           name,
  //           style: GoogleFonts.poppins(
  //             fontSize: 14,
  //             fontWeight: FontWeight.w500,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _buildManualItem(String name, String icon) {
    return Column(
      children: [
        // KHUNG TRẮNG (Container) chỉ chứa ảnh
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Image.asset(
                _getIconPath(icon),
                width: 130, // Chỉnh lại size phù hợp với khung
                height: 130,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),

        // TÁCH CHỮ RA NGOÀI KHUNG
        const SizedBox(height: 10), // Khoảng cách giữa khung và chữ
        Text(
          name,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // IconData _getIconData(String name) {
  //   switch (name) {
  //     case 'camera':
  //       return Icons.camera_alt_rounded;
  //     case 'videocam':
  //       return Icons.videocam_rounded;
  //     case 'security':
  //       return Icons.security_rounded;
  //     case 'lightbulb':
  //       return Icons.lightbulb_outline_rounded;
  //     case 'speaker':
  //       return Icons.speaker_group_rounded;
  //     case 'router':
  //       return Icons.router_rounded;
  //     default:
  //       return Icons.device_unknown_rounded;
  //   }
  // }

  String _getIconPath(String name) {
    switch (name) {
      case 'camera':
        return 'assets/camera.png';
      case 'videocam':
        return 'assets/webcam.png'; // Đảm bảo bạn có file này
      case 'security':
        return 'assets/SmartV2.png';
      case 'lightbulb':
        return 'assets/stamplamp.png';
      case 'speaker':
        return 'assets/speaker.png';
      case 'router':
        return 'assets/router.png';
      default:
        return 'assets/camera.png'; // Ảnh mặc định nếu không khớp
    }
  }

  Widget _buildWifiTip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(25),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi, size: 16, color: Color(0xFF5C7CFA)),
          SizedBox(width: 4),
          Icon(Icons.bluetooth, size: 16, color: Color(0xFF5C7CFA)),
          SizedBox(width: 8),
          Text(
            "Turn on your Wifi & Bluetooth to connect",
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildRadarCircle(double delay) {
    return AnimatedBuilder(
      animation: _radarController,
      builder: (context, child) {
        double progress = (_radarController.value + delay) % 1.0;
        double opacity = (1.0 - progress).clamp(0.0, 0.3);
        double size = 100 + (progress * 250);
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF5C7CFA).withOpacity(opacity),
              width: 1.5,
            ),
          ),
        );
      },
    );
  }

  Widget _buildFoundItem() {
    return Transform.translate(
      offset: const Offset(100, -80),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: const Icon(
              Icons.videocam_rounded,
              color: Color(0xFF5C7CFA),
              size: 25,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF3B5BDB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "Smart V1",
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterButtons() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: (_scanning || !_foundDevices)
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DeviceConnectedPage(),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B5BDB),
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
              child: const Text(
                "Connect to All Devices",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Can't find your devices?",
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          TextButton(
            onPressed: _scanning ? null : _scanDevice,
            child: const Text(
              "Learn more",
              style: TextStyle(
                color: Color(0xFF5C7CFA),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
