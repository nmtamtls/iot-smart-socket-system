import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_view.dart';
import 'add_device_page.dart';
import 'relay_page.dart';
import 'qr_scan_page.dart';
import '../services/relay_service.dart';
import '../tabs/reports_tab.dart';
import '../tabs/smart_tab.dart';
import '../tabs/account_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  bool _hasDevices = false;
  bool lampStatus = true;
  bool _isMenuOpen = false; // Theo dõi trạng thái menu

  final List<Widget> _tabs = [
    // const HomeTab(),    // Từ home_tab.dart
    const SmartTab(), // Từ smart_tab.dart
    const ReportsTab(), // Từ reports_tab.dart
    const AccountTab(), // Từ account_tab.dart
  ];
  // Hàm hiển thị menu khi bấm nút dấu cộng
  // void _showAddMenu(BuildContext context) async {
  //   // 1. Tính toán vị trí để menu xuất hiện chính xác tại nút bấm
  //   final RenderBox button = context.findRenderObject() as RenderBox;
  //   final RenderBox overlay =
  //       Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;

  //   // Điều chỉnh vị trí hiển thị (thường là lệch xuống một chút để không che nút)
  //   final RelativeRect position = RelativeRect.fromRect(
  //     Rect.fromPoints(
  //       button.localToGlobal(Offset(0, button.size.height), ancestor: overlay),
  //       button.localToGlobal(
  //         button.size.bottomRight(Offset.zero),
  //         ancestor: overlay,
  //       ),
  //     ),
  //     Offset.zero & overlay.size,
  //   );

  //   // 2. Hiển thị menu và xử lý kết quả trả về
  //   await showMenu<String>(
  //     context: context,
  //     position: position,
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
  //     items: [
  //       PopupMenuItem(
  //         value: "add",
  //         child: Row(
  //           children: [
  //             const Icon(Icons.business_center_outlined, color: Colors.black87),
  //             const SizedBox(width: 10),
  //             Text("Add Device", style: GoogleFonts.poppins()),
  //           ],
  //         ),
  //       ),
  //       PopupMenuItem(
  //         value: "scan",
  //         child: Row(
  //           children: [
  //             Image.asset(
  //               'assets/scan.png',
  //               width: 24, // Bạn có thể chỉnh lại size cho phù hợp
  //               height: 24,
  //               fit: BoxFit.contain,
  //               // color: Colors.black87, // Chỉ dùng nếu ảnh của bạn là icon đơn sắc và muốn đổi màu sang đen
  //             ),
  //             const SizedBox(width: 10),
  //             Text("Scan", style: GoogleFonts.poppins()),
  //           ],
  //         ),
  //       ),
  //     ],
  //   ).then((value) {
  //     if (value == null) return; // Người dùng bấm ra ngoài menu

  //     // 3. Xử lý điều hướng dựa trên lựa chọn
  //     switch (value) {
  //       case "add":
  //         _goToAddManual(context);
  //         break;
  //       case "scan":
  //         Navigator.push(
  //           context,

  //           MaterialPageRoute(builder: (context) => const QRScanPage()),
  //         );
  //         break;
  //     }
  //   });
  // }

  void _showAddMenu(BuildContext context) async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;

    // Cập nhật trạng thái: Đang mở menu
    setState(() {
      _isMenuOpen = true;
    });

    // TÍNH TOÁN VỊ TRÍ PHÍA TRÊN NÚT BẤM
    // Thay vì button.size.height (dưới), ta dùng số âm hoặc Offset(0,0) để đẩy lên
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          Offset(0, -10),
          ancestor: overlay,
        ), // Đẩy lên trên nút 10px
        button.localToGlobal(Offset(button.size.width, 0), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    await showMenu<String>(
      context: context,
      position: position,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      items: [
        PopupMenuItem(
          value: "add",
          child: Row(
            children: [
              const Icon(Icons.business_center_outlined, color: Colors.black87),
              const SizedBox(width: 10),
              Text("Add Device", style: GoogleFonts.poppins()),
            ],
          ),
        ),
        PopupMenuItem(
          value: "scan",
          child: Row(
            children: [
              Image.asset(
                'assets/scan.png',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Text("Scan", style: GoogleFonts.poppins()),
            ],
          ),
        ),
      ],
    ).then((value) {
      // Khi menu đóng (dù có chọn hay bấm ra ngoài)
      setState(() {
        _isMenuOpen = false;
      });

      if (value == null) return;

      switch (value) {
        case "add":
          _goToAddManual(context);
          break;
        case "scan":
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QRScanPage()),
          );
          break;
      }
    });
  }

  // Điều hướng thẳng vào Tab Add Manual
  // 1. Hàm điều hướng vào Tab Add Manual (Dùng cho menu dấu cộng)
  Future<void> _goToAddManual(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddDevicePage(startWithManual: true),
      ),
    );

    if (result == true) {
      setState(() => _hasDevices = true);
    }
  }

  // 2. Hàm điều hướng vào Tab Nearby/Radar (Dùng cho nút Add Now)
  Future<void> _goToAddNearby(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        // TRUYỀN FALSE ĐỂ VÀO PHẦN QUÉT RADAR
        builder: (context) => const AddDevicePage(startWithManual: false),
      ),
    );

    if (result == true) {
      setState(() => _hasDevices = true);
    }
  }

  // Các hàm điều hướng khác giữ nguyên...
  void _goToControl() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RelayPage(deviceName: "Smart Lamp", initialIsOn: lampStatus),
      ),
    );
    if (result != null && result is bool) {
      setState(() => lampStatus = result);
    }
  }

  @override
  Widget build(BuildContext context) {
  // 1. Danh sách các Tab tương ứng với các file trong thư mục tabs/
  final List<Widget> _tabs = [
    // Tab 0: Nội dung gốc của trang Home (bọc lại trong SingleChildScrollView)
    SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          _buildWeatherCard(),
          const SizedBox(height: 25),
          if (_hasDevices) _buildQuickCategories(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "All Devices",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(Icons.more_vert, color: Colors.black54),
              ],
            ),
          ),
          const SizedBox(height: 15),
          _buildRoomTabs(),
          const SizedBox(height: 20),
          _hasDevices ? _buildDeviceGrid() : _buildEmptyState(context),
          const SizedBox(height: 100),
        ],
      ),
    ),
    // Tab 1, 2, 3: Các trang từ file mới của bạn
    const SmartTab(),
    const ReportsTab(),
    const AccountTab(),
  ];

  // Bọc Stack ngoài cùng để lớp phủ đè được lên cả AppBar và BottomNav
  return Stack(
    children: [
      Scaffold(
        backgroundColor: const Color.fromARGB(255, 245, 245, 245),
        appBar: _buildAppBar(),
        // 2. CẬP NHẬT TẠI ĐÂY: Dùng IndexedStack để chuyển tab dựa trên _selectedIndex
        body: IndexedStack(index: _selectedIndex, children: _tabs),
        bottomNavigationBar: _buildBottomNav(),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // NÚT MICRO BO TRÒN
              FloatingActionButton(
                heroTag: "btnMic",
                onPressed: () {
                  print("Đang nghe...");
                },
                shape: const CircleBorder(),
                backgroundColor: const Color(0xFFF0F2FF),
                elevation: 2,
                child: const Icon(
                  Icons.mic_none_rounded,
                  color: Color(0xFF3B5BDB),
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              // NÚT DẤU CỘNG BO TRÒN
              Builder(
                builder: (context) {
                  return FloatingActionButton(
                    heroTag: "btnAdd",
                    onPressed: () => _showAddMenu(context),
                    backgroundColor: const Color(0xFF3B5BDB),
                    shape: const CircleBorder(),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        _isMenuOpen ? Icons.close : Icons.add,
                        key: ValueKey(_isMenuOpen),
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // LỚP PHỦ MỜ (Chỉ xuất hiện khi _isMenuOpen = true)
      if (_isMenuOpen)
        IgnorePointer(
          ignoring: false, // Để nó chặn các thao tác chạm vào nội dung bên dưới
          child: Container(
            color: Colors.black.withOpacity(0.5), // Màu tối mờ toàn màn hình
          ),
        ),

      // VẼ LẠI NÚT DẤU X TRÊN LỚP MỜ (Để nút không bị mờ theo nền)
      if (_isMenuOpen)
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            heroTag: "btnAddOverlay",
            onPressed: () => _showAddMenu(context),
            backgroundColor: const Color(0xFF3B5BDB),
            shape: const CircleBorder(),
            child: const Icon(Icons.close, color: Colors.white, size: 30),
          ),
        ),
    ],
  );
}

  // --- Giữ nguyên các Widget UI bên dưới như bản gốc của bạn ---
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 20,
      title: Row(
        children: [
          Text(
            "My Home",
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: Colors.black),
        ],
      ),
      actions: [
        //Thêm ảnh vào đây
        // Thay thế đoạn code cũ bằng:
        _circleIconButton('assets/bot.png'),
        _circleIconButton2('assets/notifications_none_rounded.png'),
        const SizedBox(width: 15),
      ],
    );
  }

  Widget _circleIconButton(String imagePath) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(8), // Khoảng cách từ vòng tròn đến ảnh
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 245, 245, 245),
        shape: BoxShape.circle,
        boxShadow: [
          // BoxShadow(
          //   color: Colors.black.withOpacity(0.05),
          //   blurRadius: 10,
          //   offset: const Offset(0, 4),
          // ),
        ],
      ),
      child: Image.asset(
        imagePath,
        width: 40, // Bạn có thể điều chỉnh kích thước ảnh tại đây
        height: 40,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _circleIconButton2(String imagePath) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(8), // Khoảng cách từ vòng tròn đến ảnh
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 245, 245, 245),
        shape: BoxShape.circle,
        boxShadow: [
          // BoxShadow(
          //   color: Colors.black.withOpacity(0.05),
          //   blurRadius: 10,
          //   offset: const Offset(0, 4),
          // ),
        ],
      ),
      child: Image.asset(
        imagePath,
        width: 24, // Bạn có thể điều chỉnh kích thước ảnh tại đây
        height: 24,
        fit: BoxFit.contain,
      ),
    );
  }
  Widget _buildWeatherCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 160, // Khai báo chiều cao khớp với thiết kế của bạn
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: const DecorationImage(
          image: AssetImage('assets/card_today.png'),
          fit: BoxFit.fill, // Hoặc BoxFit.cover tùy vào kích thước ảnh
        ),
      ),
    );
  }

  Widget _buildDeviceGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        childAspectRatio: 0.85,
        children: [
          GestureDetector(
            onTap: _goToControl,
            child: _deviceCard(
              "Smart V1 CCTV",
              "Wi-Fi",
              Icons.lightbulb_outline,
              lampStatus,
              (val) {
                setState(() => lampStatus = val);
                RelayService.sendPayload(val ? "1" : "0");
              },
            ),
          ),
          _cameraCard("Smart V1 CCTV"),
          _deviceCard("Stereo Speaker","Bluetooth",Icons.speaker_group_outlined, true,(v) {},),
          _deviceCard("Router", "Wi-Fi", Icons.router_outlined, true, (v) {}),
        ],
      ),
    );
  }

  Widget _deviceCard(
    String name,
    String type,
    IconData icon,
    bool isOn,
    Function(bool) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 245, 245, 245),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                color: isOn ? Colors.orange : Colors.black26,
                size: 30,
              ),
              Switch(
                value: isOn,
                activeColor: const Color(0xFF3B5BDB),
                onChanged: onChanged,
              ),
            ],
          ),
          const Spacer(),
          Text(
            name,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            type,
            style: const TextStyle(color: Colors.black38, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _cameraCard(String name) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: NetworkImage(
            "https://images.unsplash.com/photo-1554995207-c18c203602cb?q=80&w=300",
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black26, Colors.black87],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "LIVE",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
            const Spacer(),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20, bottom: 25),
      child: Row(
        children: [
          _categoryCard(
            "Lightning",
            "12 lights",
            Icons.wb_incandescent_outlined,
            const Color(0xFFFFF9DB),
            Colors.orange,
          ),
          _categoryCard(
            "Cameras",
            "8 cameras",
            Icons.videocam_outlined,
            const Color(0xFFF3F0FF),
            Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _categoryCard(
    String title,
    String sub,
    IconData icon,
    Color bg,
    Color iconCol,
  ) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconCol, size: 28),
          const SizedBox(height: 12),
          Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          Text(
            sub,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
  Widget _buildRoomTabs() {
    final rooms = ["All Rooms", "Living Room", "Bedroom"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: rooms.map((r) {
          // Kiểm tra xem phòng này có đang được chọn không (Living Room)
          bool isSelected = r == "Living Room";

          return Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF3B5BDB) // Màu xanh khi chọn
                  : const Color.fromARGB(
                      255,
                      245,
                      245,
                      245,
                    ), // Màu nền khi không chọn
              borderRadius: BorderRadius.circular(20),
              // THÊM VIỀN TẠI ĐÂY
              border: Border.all(
                color: isSelected
                    ? const Color(
                        0xFF3B5BDB,
                      ) // Viền xanh trùng màu nền khi chọn
                    : Colors.black12, // Viền xám nhẹ cho All Rooms và Bedroom
                width: 1.5,
              ),
            ),
            child: Text(
              r,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                // TĂNG ĐỘ ĐẬM TẠI ĐÂY
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        // Thêm padding 2 bên để các dòng chữ dài không chạm mép
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center, // Căn giữa theo chiều dọc
          children: [
            const SizedBox(height: 30),

            // 1. Icon hoặc Hình ảnh minh họa
            Icon(Icons.assignment_outlined, size: 100, color: Colors.grey[200]),

            const SizedBox(height: 20),

            // 2. Tiêu đề chính (Căn giữa tuyệt đối)
            Text(
              "No Devices",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22, // Tăng nhẹ kích thước để nổi bật
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 10),

            // 3. Dòng chú thích phụ
            Text(
              "You haven't added any devices yet.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color.fromARGB(255, 165, 165, 165),
                height: 1.5, // Tăng khoảng cách dòng cho dễ đọc
              ),
            ),

            const SizedBox(height: 30),

            // 4. Nút bấm Add Now
            SizedBox(
              width: 160, // Đặt độ rộng cố định cho nút để nhìn cân đối hơn
              height: 50,
              child: ElevatedButton(
                onPressed: () => _goToAddNearby(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B5BDB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  "+ Add Now",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF3B5BDB),
      unselectedItemColor: Colors.grey, // Màu cho các item không được chọn
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: [
        BottomNavigationBarItem(
          icon: Image.asset('assets/Home2.png', width: 24, height: 24),
          activeIcon: Image.asset(
            'assets/Home2.png',
            width: 24,
            height: 24,
            color: const Color(
              0xFF3B5BDB,
            ), // Đổi màu ảnh khi được chọn (nếu là ảnh đơn sắc)
          ),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: Image.asset('assets/Smart1.png', width: 24, height: 24),
          activeIcon: Image.asset(
            'assets/Smart1.png',
            width: 24,
            height: 24,
            color: const Color(0xFF3B5BDB),
          ),
          label: "Smart",
        ),
        BottomNavigationBarItem(
          icon: Image.asset('assets/Report1.png', width: 24, height: 24),
          activeIcon: Image.asset(
            'assets/Report1.png',
            width: 24,
            height: 24,
            color: const Color(0xFF3B5BDB),
          ),
          label: "Reports",
        ),
        BottomNavigationBarItem(
          icon: Image.asset('assets/Acc1.png', width: 24, height: 24),
          activeIcon: Image.asset(
            'assets/Acc1.png',
            width: 24,
            height: 24,
            color: const Color(0xFF3B5BDB),
          ),
          label: "Account",
        ),
      ],
    );
  }
}
