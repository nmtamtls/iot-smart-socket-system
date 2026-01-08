import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  // Đường dẫn server Render của bạn
  static const String _baseUrl = "https://my-iot-server-demo.onrender.com/sensor-data";

  static Future<void> sendIotData(double kwh, double cost) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "deviceId": "ESP32_LAB_207",
          "kwh": kwh,
          "cost": cost,
          "timestamp": DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        print("✅ Cloud: Gửi dữ liệu thành công!");
      }
    } catch (e) {
      print("❌ Cloud Error: $e");
    }
  }
}