import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

const String SPRING_BASE_URL = "http://10.74.96.136:8080";
// const String SPRING_BASE_URL = "http://192.168.1.83:8080";

class RelayService {
  static Future<void> sendPayload(String payload) async {
    final uri = Uri.parse('$SPRING_BASE_URL/devices/home/relay');

    try {
      await http.post(
        uri,
        headers: {'Content-Type': 'text/plain; charset=utf-8'},
        body: payload,
      );
    } catch (e) {
      debugPrint("RelayService error: $e");
    }
  }
}
