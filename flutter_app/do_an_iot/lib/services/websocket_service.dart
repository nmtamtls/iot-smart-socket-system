// import 'dart:async';
// import 'dart:convert';
// import 'package:web_socket_channel/web_socket_channel.dart';
// import 'package:web_socket_channel/status.dart' as status;

// class WebSocketService {
//   // Singleton: Đảm bảo toàn app chỉ dùng 1 kết nối duy nhất
//   static final WebSocketService _instance = WebSocketService._internal();
//   factory WebSocketService() => _instance;
//   WebSocketService._internal();

//   WebSocketChannel? _channel;
//   bool _isConnected = false;

//   // StreamController để các màn hình UI (như RelayPage) có thể lắng nghe dữ liệu
//   // Dùng .broadcast() để nhiều màn hình có thể cùng nghe một lúc
//   final StreamController<Map<String, dynamic>> _messageController =
//       StreamController<Map<String, dynamic>>.broadcast();

//   Stream<Map<String, dynamic>> get stream => _messageController.stream;
//   bool get isConnected => _isConnected;

//   /// Khởi tạo kết nối đến Server Spring Boot
//   void connect(String url) {
//     if (_isConnected) return;

//     try {
//       _channel = WebSocketChannel.connect(Uri.parse(url));
//       _isConnected = true;
//       print("Đang kết nối WebSocket tại: $url");

//       _channel!.stream.listen(
//         (data) {
//           // Khi nhận dữ liệu từ Server/Web, giải mã JSON và đẩy vào Stream
//           try {
//             final decodedData = jsonDecode(data);
//             _messageController.add(Map<String, dynamic>.from(decodedData));
//             print("App nhận dữ liệu: $decodedData");
//           } catch (e) {
//             print("Lỗi giải mã JSON: $e");
//           }
//         },
//         onDone: () {
//           _isConnected = false;
//           print("Mất kết nối WebSocket. Đang thử lại sau 5 giây...");
//           _reconnect(url);
//         },
//         onError: (error) {
//           _isConnected = false;
//           print("Lỗi kết nối WebSocket: $error");
//           _reconnect(url);
//         },
//       );
//     } catch (e) {
//       _isConnected = false;
//       print("Không thể khởi tạo WebSocket: $e");
//     }
//   }

//   /// Gửi dữ liệu lên Server (Ví dụ điều khiển thiết bị)
//   void sendMessage(Map<String, dynamic> message) {
//     if (_channel != null && _isConnected) {
//       _channel!.sink.add(jsonEncode(message));
//       print("App gửi lệnh: $message");
//     } else {
//       print("Không thể gửi: WebSocket chưa kết nối!");
//     }
//   }

//   /// Tự động kết nối lại
//   void _reconnect(String url) {
//     Timer(const Duration(seconds: 5), () {
//       if (!_isConnected) connect(url);
//     });
//   }

//   // Trong hàm dispose() của bạn
//   void dispose() {
//     _channel?.sink.close(1001); // 1001 tương đương với "going away"
//     _messageController.close();
//   }
// }


// import 'dart:async';
// import 'dart:convert';
// import 'package:web_socket_channel/web_socket_channel.dart';

// class WebSocketService {
//   static final WebSocketService _instance = WebSocketService._internal();
//   factory WebSocketService() => _instance;
//   WebSocketService._internal();

//   WebSocketChannel? _channel;
//   bool _isConnected = false;

//   final StreamController<Map<String, dynamic>> _messageController =
//       StreamController<Map<String, dynamic>>.broadcast();

//   Stream<Map<String, dynamic>> get stream => _messageController.stream;
//   bool get isConnected => _isConnected;

//   void connect(String url) {
//     if (_isConnected) return;

//     try {
//       _channel = WebSocketChannel.connect(Uri.parse(url));
//       _isConnected = true;
//       print("Đang kết nối WebSocket tại: $url");

//       _channel!.stream.listen(
//         (data) {
//           _handleIncomingData(data);
//         },
//         onDone: () {
//           _isConnected = false;
//           print("Mất kết nối WebSocket. Đang thử lại sau 2 giây...");
//           _reconnect(url);
//         },
//         onError: (error) {
//           _isConnected = false;
//           print("Lỗi kết nối WebSocket: $error");
//           _reconnect(url);
//         },
//       );
//     } catch (e) {
//       _isConnected = false;
//       print("Không thể khởi tạo WebSocket: $e");
//       _reconnect(url);
//     }
//   }

//   /// Hàm xử lý dữ liệu thông minh để nhận diện cả JSON lẫn chuỗi thô (1/0)
//   void _handleIncomingData(dynamic data) {
//     String rawMsg = data.toString().trim();
    
//     try {
//       // TH 1: Nếu dữ liệu là "1" hoặc "0" (từ MQTTX/Web gửi lệnh đơn giản)
//       if (rawMsg == "1" || rawMsg == "0") {
//         final manualMap = {"relay": rawMsg == "1" ? 1 : 0};
//         _messageController.add(manualMap);
//         print("App nhận lệnh thô: $manualMap");
//         return;
//       }

//       // TH 2: Thử giải mã nếu là chuỗi JSON (từ ESP32 status hoặc Web gửi JSON)
//       final decodedData = jsonDecode(rawMsg);
//       if (decodedData is Map) {
//         _messageController.add(Map<String, dynamic>.from(decodedData));
//         print("App nhận dữ liệu JSON: $decodedData");
//       } else {
//         // Nếu parse ra được nhưng không phải Map (ví dụ parse ra số 1)
//         _messageController.add({"relay": decodedData == 1 ? 1 : 0});
//       }
//     } catch (e) {
//       // TH 3: Nếu parse JSON lỗi, kiểm tra từ khóa trong chuỗi để đoán trạng thái
//       print("Lỗi giải mã JSON, xử lý dự phòng: $rawMsg");
//       if (rawMsg.contains('true') || rawMsg.contains('"relay":1')) {
//         _messageController.add({"relay": 1});
//       } else if (rawMsg.contains('false') || rawMsg.contains('"relay":0')) {
//         _messageController.add({"relay": 0});
//       }
//     }
//   }

//   void sendMessage(Map<String, dynamic> message) {
//     if (_channel != null && _isConnected) {
//       // Gửi dưới dạng JSON chuỗi để Backend dễ xử lý
//       _channel!.sink.add(jsonEncode(message));
//       print("App gửi lệnh: $message");
//     } else {
//       print("Không thể gửi: WebSocket chưa kết nối!");
//     }
//   }

//   void _reconnect(String url) {
//     // Giảm thời gian chờ xuống 2s để kết nối lại nhanh hơn
//     Timer(const Duration(seconds: 2), () {
//       if (!_isConnected) connect(url);
//     });
//   }

//   void dispose() {
//     _channel?.sink.close();
//     _messageController.close();
//   }
// }


import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  // Singleton: Đảm bảo toàn bộ ứng dụng chỉ sử dụng một thực thể kết nối duy nhất
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  WebSocketChannel? _channel;
  bool _isConnected = false;

  // StreamController .broadcast() cho phép nhiều màn hình (UI) cùng lắng nghe một lúc
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get stream => _messageController.stream;
  bool get isConnected => _isConnected;

  /// Khởi tạo kết nối đến Server Spring Boot
  void connect(String url) {
    if (_isConnected) return;

    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _isConnected = true;
      print("🚀 Đang kết nối WebSocket tại: $url");

      _channel!.stream.listen(
        (data) {
          _handleIncomingData(data);
        },
        onDone: () {
          _isConnected = false;
          print("⚠️ Mất kết nối WebSocket. Đang thử lại sau 2 giây...");
          _reconnect(url);
        },
        onError: (error) {
          _isConnected = false;
          print("❌ Lỗi kết nối WebSocket: $error");
          _reconnect(url);
        },
      );
    } catch (e) {
      _isConnected = false;
      print("❌ Không thể khởi tạo WebSocket: $e");
      _reconnect(url);
    }
  }

  /// Xử lý dữ liệu nhận được: Tự động nhận diện chuỗi thô (1/0) hoặc JSON
  void _handleIncomingData(dynamic data) {
    String rawMsg = data.toString().trim();
    
    try {
      // TH 1: Xử lý lệnh thô nhanh (Từ Web hoặc MQTTX gửi trực tiếp "1" hoặc "0")
      if (rawMsg == "1" || rawMsg == "0") {
        final manualMap = {"relay": rawMsg == "1" ? 1 : 0};
        _messageController.add(manualMap);
        print("📥 Flutter nhận lệnh thô: $manualMap");
        return;
      }

      // TH 2: Giải mã chuỗi JSON (Từ trạng thái thiết bị ESP32)
      final decodedData = jsonDecode(rawMsg);
      if (decodedData is Map) {
        _messageController.add(Map<String, dynamic>.from(decodedData));
        print("📥 Flutter nhận dữ liệu JSON: $decodedData");
      } else {
        // Trường hợp parse ra giá trị đơn lẻ (số hoặc bool)
        _messageController.add({"relay": (decodedData == 1 || decodedData == true) ? 1 : 0});
      }
    } catch (e) {
      // TH 3: Xử lý dự phòng (Fallback) nếu dữ liệu không đúng định dạng
      print("🧩 Dữ liệu không phải JSON chuẩn, đang phân tích chuỗi: $rawMsg");
      if (rawMsg.contains('true') || rawMsg.contains('"relay":1') || rawMsg.contains('1')) {
        _messageController.add({"relay": 1});
      } else {
        _messageController.add({"relay": 0});
      }
    }
  }

  /// Gửi lệnh điều khiển lên Server
  void sendMessage(Map<String, dynamic> message) {
    if (_channel != null && _isConnected) {
      _channel!.sink.add(jsonEncode(message));
      print("📤 App gửi lệnh: $message");
    } else {
      print("🔌 Lỗi: WebSocket chưa kết nối!");
    }
  }

  /// Tự động kết nối lại sau một khoảng thời gian
  void _reconnect(String url) {
    Timer(const Duration(seconds: 2), () {
      if (!_isConnected) connect(url);
    });
  }

  /// Đóng kết nối và giải phóng tài nguyên
  void dispose() {
    _channel?.sink.close();
    _messageController.close();
  }
}