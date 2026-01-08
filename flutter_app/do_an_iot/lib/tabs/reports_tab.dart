import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});
  

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  final String _apiUrl = "http://10.74.96.136:8080/telemetry";
  // Thay URL bằng link Render thật của bạn
  final String _renderApiUrl =
      "https://my-iot-server-demo.onrender.com/sensor-data";

  bool _isLoading = true;
  double _totalKwh = 0.0;
  Map<String, dynamic> _latestPayload = {};

  List<double> _chartDataHeights = List.filled(6, 0.1);
  List<double> _chartDataValues = List.filled(6, 0.0);

  Timer? _timer;
  String _selectedRange = "Today";

  @override
  void initState() {
    super.initState();
    _fetchData(isSilent: false);
    _timer = Timer.periodic(
      const Duration(seconds: 2),
      (timer) => _fetchData(isSilent: true),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchData({bool isSilent = true}) async {
    if (!isSilent && mounted) setState(() => _isLoading = true);

    try {
      String rangeParam = _selectedRange.toLowerCase().replaceAll(" ", "_");
      final response = await http
          .get(Uri.parse("$_apiUrl?range=$rangeParam"))
          .timeout(const Duration(seconds: 2));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isEmpty) {
          if (mounted)
            setState(() {
              _isLoading = false;
              _totalKwh = 0.0;
            });
          return;
        }

        double totalWattSeconds = 0.0;
        const int espSendInterval = 2;

        // 1. Khởi tạo 6 giỏ thời gian cố định dựa trên thời điểm hiện tại
        DateTime now = DateTime.now();
        List<double> columnKwhValues = List.filled(6, 0.0);
        List<double> columnWattsSum = List.filled(6, 0.0);
        List<int> columnCounts = List.filled(6, 0);

        // Xác định các mốc thời gian cho 6 cột
        List<DateTime> bucketStartTimes = [];
        for (int i = 5; i >= 0; i--) {
          if (_selectedRange == "Today") {
            // Mỗi cột là 2 giờ, bắt đầu từ giờ chẵn (ví dụ: 12h, 10h, 8h...)
            int hour = (now.hour ~/ 2) * 2 - (i * 2);
            bucketStartTimes.add(DateTime(now.year, now.month, now.day, hour));
          } else {
            // Các range khác giữ nguyên logic ngày
            bucketStartTimes.add(
              DateTime(
                now.year,
                now.month,
                now.day,
              ).subtract(Duration(days: i)),
            );
          }
        }

        // 2. Phân loại dữ liệu từ Server vào đúng giỏ
        for (var item in data) {
          try {
            Map<String, dynamic> sensorData = json.decode(item['payload']);
            double watt = (sensorData['watt'] ?? 0).toDouble();

            // Giả sử server trả về trường 'createdAt' hoặc 'timestamp'.
            // Nếu server không có, ta dùng tạm thời gian hiện tại (nhưng nên có từ server để chính xác)
            DateTime itemTime = item['createdAt'] != null
                ? DateTime.parse(item['createdAt']).toLocal()
                : now;

            totalWattSeconds += watt * espSendInterval;

            // Tìm xem dữ liệu này thuộc về cột nào
            for (int i = 0; i < 6; i++) {
              DateTime start = bucketStartTimes[i];
              DateTime end = (_selectedRange == "Today")
                  ? start.add(const Duration(hours: 2))
                  : start.add(const Duration(days: 1));

              if (itemTime.isAfter(start) && itemTime.isBefore(end)) {
                columnKwhValues[i] += (watt * espSendInterval) / 3600000;
                columnWattsSum[i] += watt;
                columnCounts[i]++;
                break;
              }
            }
          } catch (e) {
            continue;
          }
        }

        // 3. Tính toán độ cao biểu đồ dựa trên trung bình Watt trong khoảng đó
        List<double> columnHeights = List.generate(6, (i) {
          if (columnCounts[i] == 0) return 0.0;
          return columnWattsSum[i] / columnCounts[i];
        });

        double maxW = columnHeights.reduce((a, b) => a > b ? a : b);
        if (maxW == 0) maxW = 1.0;
        List<double> normalized = columnHeights
            .map((h) => (h / maxW).clamp(0.1, 1.0))
            .toList();

        final Map<String, dynamic> latest = json.decode(data.first['payload']);

        if (mounted) {
          setState(() {
            _totalKwh = totalWattSeconds / 3600000;
            _latestPayload = latest;
            _chartDataHeights = normalized;
            _chartDataValues = columnKwhValues;
            _isLoading = false;
          });
          // --- THÊM ĐOẠN NÀY ĐỂ ĐẨY LÊN RENDER ---
          _syncToCloud();
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _syncToCloud() async {
    // Kiểm tra nếu chưa có dữ liệu từ ESP32 thì không gửi
    if (_latestPayload.isEmpty) return;

    try {
      await http
          .post(
            Uri.parse(_renderApiUrl),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "device": _latestPayload['device'] ?? "ESP32_01",
              "amp": (_latestPayload['amp'] ?? 0.0).toDouble(),
              "watt": (_latestPayload['watt'] ?? 0.0).toDouble(),
              "relay": _latestPayload['relay'] ?? false,
            }),
          )
          .timeout(const Duration(seconds: 2));

      print("✅ Đã đồng bộ JSON lên Server Render thành công");
    } catch (e) {
      print("❌ Lỗi đồng bộ Cloud: $e");
    }
  }

  // Cập nhật nhãn thời gian hiển thị dưới biểu đồ cho khớp
  List<String> _getChartLabels() {
    DateTime now = DateTime.now();
    List<String> labels = [];
    for (int i = 5; i >= 0; i--) {
      if (_selectedRange == "Today") {
        int hour = (now.hour ~/ 2) * 2 - (i * 2);
        // Hiển thị dạng "12-14h"
        labels.add("${hour}h-${hour + 2}h");
      } else if (_selectedRange == "This Week") {
        DateTime date = now.subtract(Duration(days: i));
        List<String> weekdays = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"];
        labels.add(weekdays[date.weekday - 1]);
      } else {
        DateTime date = now.subtract(Duration(days: i * 5));
        labels.add("${date.day}/${date.month}");
      }
    }
    return labels;
  }

  // Lấy nhãn tiêu đề Header dựa trên bộ lọc
  String _getHeaderTitle() {
    switch (_selectedRange) {
      case "Today":
        return "Today";
      case "This Week":
        return "This Week";
      case "Last month":
        return "Last month";
      default:
        return "Total consumption";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: const Color.fromARGB(255, 245, 245, 245),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF3B5BDB)),
            )
          : RefreshIndicator(
              onRefresh: () => _fetchData(isSilent: false),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildEnergyHeader(),
                    const SizedBox(height: 25),
                    _buildStatisticsSection(),
                    const SizedBox(height: 25),
                    Text(
                      "Devices",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildDeviceUsageCard(
                      "Smart V1 CCTV",
                      _totalKwh.toStringAsFixed(5),
                      _latestPayload,
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEnergyHeader() {
    return Row(
      children: [
        Expanded(
          child: _buildEnergySummaryCard(
            title: _getHeaderTitle(), // Tiêu đề thay đổi động
            value: _totalKwh.toStringAsFixed(4),
            unit: "kWh",
            icon: Icons.bolt,
            iconColor: Colors.orange,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buildEnergySummaryCard(
            title: "Provisional costs",
            value: _formatCurrency(_totalKwh * 3000),
            unit: "VNĐ",
            icon: Icons.payments,
            iconColor: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildEnergySummaryCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12), // Giảm nhẹ padding
      // Bỏ height: 120 ở đây để tránh overflow
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Để card ôm sát nội dung
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withOpacity(0.1),
            radius: 16, // Giảm nhẹ kích thước icon
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1, // Đảm bảo không bị xuống dòng làm tăng chiều cao
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Sử dụng Wrap hoặc LayoutBuilder để đảm bảo text co giãn theo chiều ngang
          FittedBox(
            fit: BoxFit
                .scaleDown, // Tự động thu nhỏ chữ nếu quá dài thay vì tràn xuống dưới
            alignment: Alignment.centerLeft,
            child: Text(
              "$value $unit",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Thay thế hàm _buildStatisticsSection và _buildBar bằng code dưới đây để hết lỗi tràn

  Widget _buildStatisticsSection() {
    List<String> labels = _getChartLabels();
    return Container(
      padding: const EdgeInsets.all(
        15,
      ), // Giảm padding một chút để lấy thêm không gian
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Statistics",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              _buildDropdown(),
            ],
          ),
          const SizedBox(
            height: 50,
          ), // Khoảng trống rộng hơn để hiện số kWh trên đầu cột
          // Bao bọc bởi SizedBox cố định chiều cao để tránh tràn khi biểu đồ co giãn
          SizedBox(
            height: 160,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(6, (index) {
                return Expanded(
                  // Sử dụng Expanded để các cột chia đều chiều ngang, tránh lỗi tràn ngang
                  child: _buildBar(
                    labels[index],
                    _chartDataHeights[index],
                    _chartDataValues[index],
                    isSelected: index == 5,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    String label,
    double heightPercent,
    double kwhValue, {
    bool isSelected = false,
  }) {
    return Column(
      mainAxisSize:
          MainAxisSize.min, // Quan trọng: Chỉ chiếm không gian tối thiểu
      children: [
        // Hiển thị số kWh
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF3B5BDB)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FittedBox(
            // Tự co chữ nếu số quá dài
            child: Text(
              kwhValue.toStringAsFixed(4),
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        // Cột biểu đồ
        Flexible(
          // Sử dụng Flexible để cột có thể co giãn theo không gian còn lại
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: 100 * heightPercent,
            width: 25, // Giảm độ rộng một chút để cân đối 6 cột
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF3B5BDB)
                  : const Color(0xFF3B5BDB).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown() {
    return PopupMenuButton<String>(
      onSelected: (String value) {
        if (_selectedRange != value) {
          setState(() => _selectedRange = value);
          _fetchData(isSilent: false);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: "Today", child: Text("Today")),
        const PopupMenuItem(value: "This Week", child: Text("This Week")),
        const PopupMenuItem(value: "Last month", child: Text("Last month")),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(
              _selectedRange == "Today"
                  ? "Today"
                  : _selectedRange == "This Week"
                  ? "This Week"
                  : "Last month",
              style: const TextStyle(fontSize: 12, color: Colors.blue),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceUsageCard(
    String name,
    String kwh,
    Map<String, dynamic> data,
  ) {
    double currentWatt = (data['watt'] ?? 0).toDouble();
    bool isRelayOn = data['relay'] == true;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isRelayOn
                      ? Colors.amber.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lightbulb,
                  color: isRelayOn ? Colors.amber : Colors.grey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      isRelayOn ? "Online" : "Device is turned off",
                      style: TextStyle(
                        color: isRelayOn ? Colors.green : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${currentWatt.toStringAsFixed(1)} W",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: isRelayOn ? Colors.orange : Colors.grey,
                    ),
                  ),
                  const Text(
                    "Current",
                    style: TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSmallStat(
                "Electricity",
                "${_totalKwh.toStringAsFixed(4)} kWh",
              ),
              _buildSmallStat(
                "Cost",
                "${_formatCurrency(_totalKwh * 3000)} VNĐ",
              ),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    String str = amount.round().toString();
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }
}
