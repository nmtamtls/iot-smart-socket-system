import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 245, 245),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Phần thông tin người dùng đầu trang
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundImage: const AssetImage(
                      'assets/TxQlITR2_400x400.png', // Thay tên này bằng tên file ảnh của bạn trong thư mục assets
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Nguyễn Minh Tâm Lê Hữu Phát",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "nmtlhp@gmail.com",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Danh sách các tùy chọn cài đặt
            _buildSectionHeader("General"),
            _buildAccountItem(Icons.home_outlined, "Home Management"),
            _buildAccountItem(Icons.mic_none_outlined, "Voice Assistants"),
            _buildAccountItem(
              Icons.notifications_none_outlined,
              "Notifications",
            ),
            _buildAccountItem(Icons.shield_outlined, "Account & Security"),
            _buildAccountItem(Icons.swap_horiz_outlined, "Linked Accounts"),
            _buildAccountItem(Icons.remove_red_eye_outlined, "App Appearance"),
            _buildAccountItem(Icons.settings_outlined, "Additional Settings"),

            const SizedBox(height: 20),
            _buildSectionHeader("Support"),
            _buildAccountItem(Icons.insert_chart_outlined, "Data & Analytics"),
            _buildAccountItem(Icons.help_outline, "Help & Support"),

            const SizedBox(height: 10),
            // Nút Logout
            _buildAccountItem(Icons.logout, "Logout", isLogout: true),

            const SizedBox(height: 100), // Khoảng trống cho BottomNav
          ],
        ),
      ),
    );
  }

  // Widget hiển thị tiêu đề phân mục (General, Support)
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.grey,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(child: Divider(thickness: 1)),
        ],
      ),
    );
  }

  // Widget hiển thị từng dòng tùy chọn
  Widget _buildAccountItem(
    IconData icon,
    String title, {
    bool isLogout = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Icon(icon, color: isLogout ? Colors.red : Colors.black87),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isLogout ? Colors.red : Colors.black87,
        ),
      ),
      trailing: isLogout
          ? null
          : const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.black54,
            ),
      onTap: () {
        // Xử lý sự kiện bấm vào đây
      },
    );
  }
}
